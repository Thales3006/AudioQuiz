{
  description = "AudioQuiz - Godot 4 accessibility game dev shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          name = "audioquiz-dev";

          packages = with pkgs; [
            godot
            godot-export-templates-bin
            gdtoolkit_4
            espeak-ng
            speechd
          ];

          shellHook = ''
                        echo "AudioQuiz dev shell — Godot $(godot --version 2>/dev/null | head -1)"

                        # Link 4.7 export templates so Godot's Export dialog finds them
                        TMPL_DST="$HOME/.local/share/godot/export_templates/4.7.stable"
                        if [ ! -e "$TMPL_DST" ]; then
                          mkdir -p "$(dirname "$TMPL_DST")"
                          ln -s "${pkgs.godot-export-templates-bin}/share/godot/export_templates/4.7.stable" "$TMPL_DST"
                          echo "Linked Godot 4.7 export templates"
                        fi

                        # Point speech-dispatcher at espeak-ng so Godot TTS finds Portuguese voices
                        SPD_CONF="$HOME/.config/speech-dispatcher/speechd.conf"
                        if [ ! -f "$SPD_CONF" ] || ! grep -q "DefaultModule espeak-ng" "$SPD_CONF"; then
                          mkdir -p "$(dirname "$SPD_CONF")"
                          cat > "$SPD_CONF" <<'EOF'
LogLevel  3
LogDir    default
DefaultRate  0
DefaultPitch 0
DefaultVolume 100
DefaultLanguage "pt-BR"
DefaultModule espeak-ng
EOF
                          echo "Configured speech-dispatcher with espeak-ng backend."
                          systemctl --user restart speech-dispatcher 2>/dev/null && echo "Restarted speech-dispatcher."
                        fi
                        # Always ensure speech-dispatcher is running for Godot TTS
                        systemctl --user start speech-dispatcher 2>/dev/null || true
          '';
        };
      }
    );
}
