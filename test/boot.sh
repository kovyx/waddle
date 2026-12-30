#!/usr/bin/env bash
# In a privileged Arch container: makes an Arch disk, puts the whole setup on it with the installer, and starts it in a virtual machine.
# Then logs in on the login screen, removes everything again and starts it once more. Pictures end up in /out.
set -e; M=/mnt/arch; D=/tmp/disk.img; mkdir -p $M /out
fail() { echo "FAILED: $*"; tail -30 $M/var/lib/waddle-login/build.log 2>/dev/null; exit 1; }
pacman -Syu --noconfirm --needed arch-install-scripts dosfstools e2fsprogs gptfdisk qemu-system-x86 qemu-hw-display-virtio-vga qemu-hw-display-virtio-gpu edk2-ovmf python python-pillow >/tmp/p 2>&1 || { tail /tmp/p; exit 1; }
truncate -s 14G $D; sgdisk -n1:1M:+1500M -t1:ef00 -n2:0:0 $D >/dev/null
L=$(losetup -fP --show $D); E=${L}p1 R=${L}p2; for _ in $(seq 20); do [ -b "$R" ] && break; sleep .5; done
mkfs.fat -F32 "$E" >/dev/null; mkfs.ext4 -q "$R"
up() { mount "$R" $M; mkdir -p $M/boot; mount "$E" $M/boot; }; down() { sync; umount -R $M; sync; }
in_() { arch-chroot $M bash -c "$1"; }; tux() { arch-chroot -u tux $M env HOME=/home/tux WADDLE_REPO="$WADDLE_REPO" WADDLE_BRANCH="$WADDLE_BRANCH" bash -c "cd; $1"; }
up; echo "== an ordinary Arch with GRUB and one bundled kernel file"
cp -n /etc/pacman.d/mirrorlist /tmp/mirrors; pacstrap -c -P $M base pacman linux mkinitcpio systemd-ukify grub sudo kitty >/tmp/p 2>&1 || { tail /tmp/p; exit 1; }
echo "UUID=$(blkid -s UUID -o value "$R") / ext4 rw 0 1" > $M/etc/fstab; echo "UUID=$(blkid -s UUID -o value "$E") /boot vfat rw 0 2" >> $M/etc/fstab
echo "root=UUID=$(blkid -s UUID -o value "$R") rw" > $M/etc/kernel/cmdline; echo "KEYMAP=us" > $M/etc/vconsole.conf
sed -i 's/^HOOKS=.*/HOOKS=(base udev microcode modconf kms keyboard keymap consolefont block filesystems fsck)/' $M/etc/mkinitcpio.conf
printf 'ALL_kver="/boot/vmlinuz-linux"\nPRESETS=(default)\ndefault_uki="/boot/EFI/Linux/arch-linux.efi"\n' > $M/etc/mkinitcpio.d/linux.preset
mkdir -p $M/boot/EFI/Linux; rm -f $M/boot/initramfs*; in_ "mkinitcpio -P" >/tmp/p 2>&1 || { tail -20 /tmp/p; exit 1; }
cat > $M/etc/grub.d/09_test <<X
#!/bin/sh
echo "menuentry 'plain' { search --no-floppy --fs-uuid --set=root $(blkid -s UUID -o value "$E"); chainloader /EFI/Linux/arch-linux.efi; }"
X
chmod 755 $M/etc/grub.d/09_test; in_ "grub-install --target=x86_64-efi --efi-directory=/boot --removable && grub-mkconfig -o /boot/grub/grub.cfg" >/tmp/p 2>&1 || { tail /tmp/p; exit 1; }
in_ "useradd -m tux; echo tux:rightone | chpasswd; echo 'tux ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/tux"; cp -r /w $M/w
cat > $M/usr/local/bin/report <<'X'
#!/bin/bash
say() { echo "$*" > /dev/ttyS0; }
if systemctl is-enabled -q greetd; then for _ in $(seq 120); do [ -e /var/lib/waddle-login/home/run/ready ] && { say READY; break; }; sleep 1; done; sleep 45; else sleep 12; fi
say "REPORT greetd=$(systemctl is-active greetd) session=$(pgrep -u tux -x Hyprland >/dev/null && echo yes || echo no) shell=$(pgrep -u tux -f 'qs -p' >/dev/null && echo yes || echo no) drop=$(pgrep -u tux -x kitty >/dev/null && echo yes || echo no) splash=$(grep -c splash /proc/cmdline) plymouth=$(systemctl show -P ExecMainStatus plymouth-start 2>/dev/null)"
tail -n 25 /var/lib/waddle-login/home/hyprland.log > /dev/ttyS0 2>/dev/null; systemctl poweroff
X
chmod 755 $M/usr/local/bin/report; printf '[Service]\nExecStart=/usr/local/bin/report\n[Install]\nWantedBy=multi-user.target\n' > $M/etc/systemd/system/report.service; in_ "systemctl enable -q report"
sum() { (cd $M && find boot -type f ! -name grubenv | sort | xargs sha256sum; cd $M/etc && sha256sum kernel/cmdline mkinitcpio.d/* grub.d/* default/grub); }
changed() { comm -3 <(sort <<<"$1") <(sort <<<"$2") | grep .; }        # says which files; comm, because a small Arch has no diff
same() { ! changed "$1" "$(sum)" || fail "$2"; }

tux "pacman -Si jq" 2>&1 | sed -n 1,2p
echo "== the installer, whole setup"; before=$(sum)
tux "bash -s -- --full -y --lite < /w/get.sh" > /tmp/log 2>&1 || { tail -40 /tmp/log; fail installer; }
grep -vE "^\(|%|^ |^$" /tmp/log | tail -12; sed -n '/Boot logo and login/,$p' /tmp/log
[ -e $M/etc/grub.d/06_waddle ] || fail "the boot part is not there"; [ "$(readlink $M/etc/systemd/system/display-manager.service)" ] || fail "greetd is not on"
echo "== start"; cat > /tmp/vm.py <<'P'
import socket,subprocess,sys,time,glob,os
from PIL import Image,ImageDraw
name,typed=sys.argv[1],sys.argv[2]; drop=0; ser=f'/out/{name}.txt'; open(ser,'w').close()
subprocess.run(['cp','/usr/share/edk2/x64/OVMF_VARS.4m.fd','/tmp/vars.fd'],check=True)
q=subprocess.Popen(['qemu-system-x86_64','-machine','q35','-accel','kvm','-cpu','host','-smp','4','-m','4096','-vga',os.environ.get('VGA','std'),'-display','none','-net','none','-serial',f'file:{ser}','-drive','if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd','-drive','if=pflash,format=raw,file=/tmp/vars.fd','-drive','file=/tmp/disk.img,format=raw,if=virtio','-monitor','unix:/tmp/mon,server,nowait','-no-reboot'],stdout=open(f'/out/{name}-qemu.txt','w'),stderr=subprocess.STDOUT)
for _ in range(50):
    try: s=socket.socket(socket.AF_UNIX); s.connect('/tmp/mon'); break
    except OSError: time.sleep(.2)
s.settimeout(.2); t0=time.time(); ready=None; shots=[]; said=[]
def cmd(c):
    try:
        s.sendall((c+'\n').encode()); time.sleep(.1); r=s.recv(65536).decode(errors='replace')
        if 'rror' in r and len(said)<4: said.append(r)
    except OSError: pass
while q.poll() is None and time.time()-t0<240:
    t=time.time()-t0; f=f'/tmp/{name}-{int(t*10):05d}.ppm'; cmd(f'screendump {f}'); shots.append((t,f)); time.sleep(.8)
    if 'grub rescue' in open(ser,errors='replace').read(): break
    if ready is None and 'READY' in open(ser,errors='replace').read(): ready=time.time()
    if typed and ready and time.time()-ready>8:
        for ch in typed: cmd('sendkey '+ch); time.sleep(.15)
        cmd('sendkey ret'); typed=''; drop=time.time()+20
    if drop and time.time()>drop: cmd('sendkey meta_l-grave_accent'); drop=0
print(f'{name}: ran {time.time()-t0:.0f}s, qemu said {q.poll()}, pictures {sum(1 for _,f in shots if glob.glob(f))} of {len(shots)}, serial {len(open(ser,errors="replace").read())} bytes', said)
if q.poll() is None: q.kill(); print('it did not switch itself off')
keep=[]; last=None
for t,f in shots:
    try: im=Image.open(f).convert('RGB').resize((640,360))
    except Exception as e: print(f,e) if len(keep)<1 else 0; continue
    k=im.resize((32,18)).convert('L').tobytes()
    if last is None or max(abs(a-b) for a,b in zip(k,last))>14: keep.append((t,im)); last=k
keep=keep if len(keep)<=20 else [keep[i*len(keep)//20] for i in range(20)]
if not keep: sys.exit()
W=Image.new('RGB',(4*640,((len(keep)+3)//4)*360)); d=ImageDraw.Draw(W)
for i,(t,im) in enumerate(keep): W.paste(im,(640*(i%4),360*(i//4))); d.text((640*(i%4)+8,360*(i//4)+6),f'{t:.1f}s',fill='#f0f')
W.save(f'/out/{name}.png')
P
down; python3 /tmp/vm.py on rightone; grep -a REPORT /out/on.txt || { cat /out/on-qemu.txt; tail -20 /out/on.txt; fail "it did not start"; }
grep -aq "REPORT greetd=active session=yes shell=yes drop=yes splash=1" /out/on.txt || { tail -30 /out/on.txt; fail "not what it should be"; }

echo "== remove"; up; tux "~/.local/bin/waddle login remove" | tail -5; ! changed "$(grep -v "  boot/" <<<"$before")" "$(sum | grep -v "  boot/")" || fail "remove left the boot settings changed"
[ ! -e $M/etc/greetd/config.toml.orig ]; down; python3 /tmp/vm.py off ""; grep -a REPORT /out/off.txt || fail "it did not start after removing"; grep -aq "REPORT greetd=inactive .*splash=0" /out/off.txt || fail "not back to how it was"

echo "== computers that start another way keep their boot files"; up
S=/home/tux/.config/quickshell/waddle/login/setup.sh; can() { local r=0; tux "sudo bash $S can" || r=$?; [ $r = 2 ] || fail "$1: expected 'only the login screen', got $r"; }
mv $M/etc/kernel/cmdline /tmp/c; can "no saved boot settings"; mv /tmp/c $M/etc/kernel/cmdline
cp $M/etc/mkinitcpio.d/linux.preset /tmp/c; printf 'ALL_kver="/boot/vmlinuz-linux"\nPRESETS=(default)\ndefault_image="/boot/initramfs-linux.img"\n' > $M/etc/mkinitcpio.d/linux.preset; can "ordinary kernel files"
a=$(sum); tux "sudo bash $S install" | tail -6; same "$a" "it touched the boot files"; [ -L $M/etc/systemd/system/display-manager.service ] || fail "no login screen"
down; python3 /tmp/vm.py only rightone; grep -a REPORT /out/only.txt || fail "it did not start with only the login screen"; grep -aq "REPORT greetd=active session=yes shell=yes drop=yes splash=0" /out/only.txt || fail "not what it should be"; up; ! changed "$a" "$(sum)" || echo "(changed by starting the computer, not by Waddle)"; a=$(sum)
tux "~/.local/bin/waddle login remove" | tail -2; same "$a" "it touched the boot files while removing"; down; echo "ALL GOOD"
