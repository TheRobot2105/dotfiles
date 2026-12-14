{
  flake.modules.homeManager.shell = { ... }: {
    home.sessionVariables = {
      TERMINAL = "kitty";
      TERM = "screen-256color";
    };

    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    programs.nh = {
      enable = true;
      flake = "/home/felix/.dotfiles"; # sets NH_OS_FLAKE variable for you
    };
  };
}
