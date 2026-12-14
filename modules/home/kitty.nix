{
  flake.modules.homeManager.kitty = { ... }: {
    programs.kitty = {
      enable = true;
      settings = {
        scrollback_lines = 10000;
        bold_font = "auto";
        italic_font = "auto";
        bold_italic_font = "auto";
      };
    };

    programs.konsole.enable = true;
  };
}
