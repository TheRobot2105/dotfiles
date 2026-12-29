{
  flake.modules.homeManager.packages =
    { pkgs, ... }:
    {
      home.packages =
        with pkgs;
        [
          thunderbird
          ltex-ls-plus
          qalculate-qt
          spotify
          #libreoffice
          obsidian
          qbittorrent
          kdePackages.filelight
          inkscape
          libation
          fastfetch
          fira-code
          #drawio
          vlc
          bitwarden-desktop
          age
          shfmt
          heroic
          dbeaver-bin
          #prismlauncher
          #zoom-us
          #cryptomator
          #jabref
          #openscad-unstable # 2026-12-06: Tests segfaulten mit Mesa/llvmpipe, auf Fix in nixpkgs warten
          just
          just-lsp
          #teamspeak6-client
          #nodejs
          #rendercv
          #radiotray-ng
          #rapid-photo-downloader
          discord
          sonarr
          radarr
          parsec-bin
          claude-code
          intellij-idea
          xdg-utils
        ]
        ++ (with pkgs.stablepkgs; [
          devenv # 2026-12-28: Nix 2.35 in unstable baut nicht gegen das neue libgit2 (GIT_STATUS_OPT_*), zurück nach unstable sobald gefixt
          #jabref
          #openscad-unstable
        ])
        ++ (with pkgs.nur.repos; [
          #therobot2105.vivado-2020_1
        ]);
    };
}
