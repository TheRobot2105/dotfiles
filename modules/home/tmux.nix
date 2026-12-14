{
  flake.modules.homeManager.tmux =
    { pkgs, ... }:
    {
      programs.tmux = {
        enable = true;
        clock24 = true;
        extraConfig = "
        ";
        mouse = true;
        newSession = true;
        disableConfirmationPrompt = true;
        plugins = with pkgs; [
          {
            plugin = tmuxPlugins.catppuccin;
            extraConfig = ''
              set -g @catpuccin-flavour 'mocha'
            '';
          }
        ];
        shell = "${pkgs.zsh}/bin/zsh";
      };
    };
}
