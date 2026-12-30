{
  description = "Waddle, a Quickshell desktop for Hyprland";
  inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";

  outputs = { self, nixpkgs }:
    let
      each = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
      fonts = pkgs: with pkgs; [ material-symbols inter nerd-fonts.jetbrains-mono ];
      # The tools, the fonts, and waddle-setup, which puts the shell in ~/.config where you can edit it
      waddle = pkgs: pkgs.buildEnv {
        name = "waddle";
        ignoreCollisions = true;
        paths = fonts pkgs ++ (with pkgs; [
          quickshell
          # Quickshell as nixpkgs builds it, plus video wallpapers and WebP pictures
          (lib.hiPrio (writeShellScriptBin "qs" ''
            export NIXPKGS_QT6_QML_IMPORT_PATH=${kdePackages.qtmultimedia}/lib/qt-6/qml''${NIXPKGS_QT6_QML_IMPORT_PATH:+:$NIXPKGS_QT6_QML_IMPORT_PATH}
            export QT_PLUGIN_PATH=${kdePackages.qtimageformats}/lib/qt-6/plugins:${kdePackages.qtmultimedia}/lib/qt-6/plugins''${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}
            exec ${quickshell}/bin/qs "$@"
          ''))
          jq fontconfig grim wl-clipboard cliphist brightnessctl hyprpicker hyprsunset wf-recorder swappy cava libnotify
          kitty papirus-icon-theme sound-theme-freedesktop
          (writeShellScriptBin "waddle-setup" ''exec ${bash}/bin/bash ${self}/waddle/install.sh "$@"'')
        ]);
        meta.mainProgram = "waddle-setup";
      };
    in {
      packages = each (system: { default = waddle nixpkgs.legacyPackages.${system}; });

      # programs.waddle.enable = true; then run waddle-setup --enable once as yourself, and again after an update
      nixosModules.default = { config, lib, pkgs, ... }: {
        options.programs.waddle.enable = lib.mkEnableOption "Waddle, a Quickshell desktop for Hyprland";
        config = lib.mkIf config.programs.waddle.enable {
          programs.hyprland.enable = lib.mkDefault true;
          environment.systemPackages = [ (waddle pkgs) ];
          fonts.packages = fonts pkgs;
          services.upower.enable = lib.mkDefault true;
          services.power-profiles-daemon.enable = lib.mkDefault (!config.services.tlp.enable);
        };
      };
    };
}
