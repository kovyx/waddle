pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Screenshots (grim), recording (wf-recorder) and the colour picker (hyprpicker)
Singleton {
    id: root
    readonly property var o: Config.o.screenshot
    property bool recording: false
    property bool frozen: false         // the overlay already shows a still picture, pointer included
    property double startedAt: 0
    property string recordFile: ""
    function stamp(): string { return Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss"); }
    // geometry "x,y WxH", or an output name
    function take(geometry: string, output: string, edit: bool): void {
        const dir = Config.expand(o.folder), file = `${o.save ? dir : (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp")}/waddle_${stamp()}.png`;
        const args = [];
        if (o.cursor && !frozen) args.push("-c");
        if (output) args.push("-o", output); else if (geometry) args.push("-g", geometry);
        const script = `f=$1; editor=$2; copy=$3; save=$4; tell=$5; shift 5
mkdir -p "$(dirname "$f")"; grim "$@" "$f" || { notify-send -a Waddle -u critical "Screenshot failed"; exit 1; }
[ "$copy" = true ] && wl-copy --type image/png < "$f"
if [ -n "$editor" ]; then $editor "$f"; elif [ "$tell" = true ]; then
  [ "$save" = true ] && where="$f" || where="Copied to the clipboard"
  a=$(notify-send -a Screenshot -i "$f" -h "string:image-path:$f" -A open=Open -A edit=Edit "Got it" "$where")
  case "$a" in open) xdg-open "$f";; edit) ${o.editor} "$f";; esac
fi
[ "$save" = true ] || { sleep 1; rm -f -- "$f"; }`;
        Quickshell.execDetached(["sh", "-c", script, "waddle", file, edit ? o.editor : "", "" + o.copy, "" + o.save, "" + o.notify, ...args]);
    }
    function record(geometry: string, output: string): void {
        if (recording) return stopRecording();
        const dir = Config.expand(o.folder);
        recordFile = `${dir}/waddle_${stamp()}.mp4`;
        const args = output ? ["-o", output] : geometry ? ["-g", geometry] : [];
        rec.command = ["sh", "-c", 'mkdir -p "$1"; f=$2; shift 2; exec wf-recorder -y -f "$f" "$@"', "waddle", dir, recordFile, ...args];
        rec.running = true;
    }
    function stopRecording(): void { if (rec.running) rec.signal(2); }
    // reads text in an area of the screen with tesseract, in every language you have data for
    function ocr(): void { Quickshell.execDetached(["sh", "-c", 'sleep 0.25; command -v tesseract >/dev/null || { notify-send -a Waddle "tesseract is not installed"; exit; }; g=$(slurp) || exit; l=$(tesseract --list-langs 2>/dev/null | tail -n +2 | grep -vx osd | paste -sd+); t=$(grim -s 3 -g "$g" - | tesseract - - -l "${l:-eng}" 2>/dev/null | sed "/^[[:space:]]*$/d"); if [ -n "$t" ]; then printf %s "$t" | wl-copy; notify-send -a Waddle -- "Text copied" "$t"; else notify-send -a Waddle "No text found there"; fi']); }
    function pick(): void { Quickshell.execDetached(["sh", "-c", 'c=$(hyprpicker -a) && [ -n "$c" ] && notify-send -a "Colour picker" "$c" "Copied to the clipboard"']); }
    Process {
        id: rec
        onStarted: { root.recording = true; root.startedAt = Date.now(); }
        onExited: code => { root.recording = false; Quickshell.execDetached(["notify-send", "-a", "Recorder", code === 0 ? "Recording saved" : "Recording stopped", root.recordFile]); }
    }
}
