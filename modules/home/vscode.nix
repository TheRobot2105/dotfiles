{
  flake.modules.homeManager.vscode =
    { pkgs, ... }:
    {

      programs.vscode = {
        enable = true;
        # KWallet explizit, sonst nutzt VS Code außerhalb von Plasma (Hyprland)
        # einen anderen Speicher und verlangt neue Logins (z. B. GitHub).
        package = pkgs.vscode.override { commandLineArgs = "--password-store=kwallet6"; };
        mutableExtensionsDir = false;
        profiles.default = {
          enableUpdateCheck = false;
          enableExtensionUpdateCheck = false;
          extensions = pkgs.nix4vscode.forVscode [
            # * https://raw.githubusercontent.com/nix-community/nix-vscode-extensions/master/data/cache/vscode-marketplace-latest.json
            "jnoortheen.nix-ide"
            "ltex-plus.vscode-ltex-plus"
            "james-yu.latex-workshop"
            #hirse.vscode-ungit
            "github.vscode-github-actions"
            #hiukky.flate
            #github.codespaces
            "johnpapa.winteriscoming"
            "myriad-dreamin.tinymist"
            #catppuccin.catppuccin-vsc-icons
            "pkief.material-icon-theme"
            #eamodio.gitlens
            "mads-hartmann.bash-ide-vscode"
            #"timonwong.shellcheck"
            "mkhl.shfmt"
            "editorconfig.editorconfig"
            "aaron-bond.better-comments"
            "natqe.reload"
            "julialang.language-julia"
            "ms-vscode-remote.remote-ssh"
            "coolbear.systemd-unit-file"
            "tamasfe.even-better-toml"
            #"tboby.cwtools-vscode"
            "platformio.platformio-ide"
            "ms-vscode.cpptools"
            "nefrob.vscode-just-syntax"
            "redhat.vscode-yaml"
            "jjk.jjk"
            "ms-azuretools.vscode-containers"
            "ms-python.python"
            "ms-python.vscode-pylance"
            "ms-python.debugpy"
            "ms-python.vscode-python-envs"
            "naumovs.color-highlight"
            "ms-toolsai.jupyter"
            "bernhard-42.ocp-cad-viewer"
          ];
          userSettings = {
            "explorer.confirmDragAndDrop" = false;
            "extensions.autoUpdate" = "off";
            "chat.commandCenter.enabled" = false;
            "git.confirmSync" = false;
            "git.enableSmartCommit" = true;
            "latex-workshop.formatting.latex" = "latexindent";
            "better-comments.tags" = [
              {
                "tag" = "*";
                "color" = "#00ff00";
                "strikethrough" = false;
                "underline" = false;
                "backgroundColor" = "transparent";
                "bold" = false;
                "italic" = false;
              }
            ];
            "ltex.language" = "de-DE";
            "ltex.ltex-ls.path" = "${pkgs.ltex-ls-plus}";
            "nix.enableLanguageServer" = true;
            "nix.serverPath" = "nixd";
            "nix.serverSettings" = {
              nixd = {
                formatting = {
                  # nixd übergibt den Inhalt per stdin – "nix fmt" kann das nicht.
                  command = [ "${pkgs.nixfmt}/bin/nixfmt" ];
                };
                options = {
                  # Optionen auf oberster Ebene der Dendritic-Dateien
                  # (flake.modules.*, perSystem, configurations, …); braucht `debug = true;`.
                  flake_parts = {
                    expr = "(builtins.getFlake \"/home/felix/.dotfiles/\").debug.options";
                  };
                  home_manager = {
                    expr = "(builtins.getFlake \"/home/felix/.dotfiles/\").nixosConfigurations.nixos-laptop.options.home-manager.users.type.getSubOptions []";
                  };
                  nixos = {
                    expr = "(builtins.getFlake \"/home/felix/.dotfiles/\").nixosConfigurations.nixos-laptop.options";
                  };
                };
              };
            };
            "security.workspace.trust.untrustedFiles" = "open";
            "ungit.showButton" = true;
            "ungit.showInActiveColumn" = true;
            "workbench.iconTheme" = "material-icon-theme";
            "workbench.startupEditor" = "none";
            "latex-workshop.latex.autoBuild.run" = "never";
            "terminal.integrated.defaultProfile.linux" = "zsh";
            "editor.fontLigatures" = true;

            "tinymist.exportPdf" = "onSave";
            "tinymist.lint.when" = "onType";
            "tinymist.preview.scrollSync" = "onSelectionChange";
            "[shellscript]" = {
              "editor.defaultFormatter" = "mkhl.shfmt";
            };
            "terminal.integrated.commandsToSkipShell" = [
              "language-julia.interrupt"
            ];
            "julia.symbolCacheDownload" = true;
            "julia.enableTelemetry" = false;
            "julia.environmentPath" = "\${workspaceFolder}";
            "chat.disableAIFeatures" = true;
            "workbench.secondarySideBar.defaultVisibility" = "hidden";
            "platformio-ide.useBuiltinPIOCore" = false;
            "yaml.disableSchemaDetection" = [
              "**/.github/workflows/*.yml"
              "**/.github/workflows/*.yaml"
              "**/.gitea/workflows/*.yml"
              "**/.gitea/workflows/*.yaml"
              "**/.forgejo/workflows/*.yml"
              "**/.forgejo/workflows/*.yaml"
            ];
            "python.analysis.typeCheckingMode" = "standard";
            "color-highlight.markerType" = "dot-after";
            "python-envs.terminal.autoActivationType" = "shellStartup";
          };
        };
      };
    };
}
