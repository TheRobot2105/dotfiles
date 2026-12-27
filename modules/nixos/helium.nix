{ inputs, ... }: {
  flake.modules.nixos.helium = { ... }: {
    imports = [
      inputs.helium-flake.nixosModules.default
    ];
    programs.helium = {
      enable = true;

      # Optional: override the package
      # package = pkgs.helium;

      # 🚩 Flags - Command-line arguments always passed to Helium
      # KWallet explizit, sonst wählt Helium außerhalb von Plasma (Hyprland)
      # einen anderen Speicher und kann Cookies/Logins nicht entschlüsseln.
      flags = [
        "--password-store=kwallet6"
      ];

      # 🎯 Policies - Written to /etc/chromium/policies/managed/helium-nixos.json
      # Also written to /etc/helium/policies/managed/ for future compatibility
      policies = {
        "BrowserSignin" = 0;
        "PasswordManagerEnabled" = false;
        "SyncDisabled" = true;
        "SpellcheckEnabled" = true;
        "SpellcheckLanguage" = [ "de-DE" ];
      };
    };
  };
}
