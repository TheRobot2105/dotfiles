# zsh als Standard-Shell: NixOS-Teil (Login-Shell-Voraussetzungen) und
# home-manager-Teil (Konfiguration, Prompt, Tools). Ersetzt die frühere fish-Konfiguration.
{
  flake.modules.nixos.zsh = { ... }: {
    # Pflicht, damit zsh als Login-Shell eingetragen werden darf.
    programs.zsh.enable = true;
    # Completions systemweit installierter Pakete.
    environment.pathsToLink = [ "/share/zsh" ];
  };

  flake.modules.homeManager.zsh = { ... }: {
    # zsh-Integration für direnv, starship, fzf, zoxide, eza, ssh-agent, kitty, …
    home.shell.enableZshIntegration = true;

    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      history = {
        size = 10000;
        save = 10000;
        ignoreDups = true;
        expireDuplicatesFirst = true;
        share = true;
      };
      initContent = ''
        ssh-add -l >/dev/null 2>&1 || ssh-add ~/.ssh/id_ed25519 2>/dev/null
        eval "$(devenv hook zsh)"
        fastfetch
      '';
    };

    home.sessionVariables.DIRENV_LOG_FORMAT = "";

    services.ssh-agent.enable = true;

    programs.starship.enable = true;
    programs.fzf.enable = true;
    programs.zoxide.enable = true;
    programs.eza = {
      enable = true;
      icons = "auto";
      git = true;
    };
  };
}
