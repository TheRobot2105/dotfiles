# Grafischer Login-Bildschirm ReGreet (greetd + cage) als Ersatz für den
# plasma-login-manager. Farben, Schrift und Cursor setzt Stylix
# (Target regreet). Zeigt alle installierten Sessions, also z. B. Hyprland.
{
  flake.modules.nixos.regreet =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.services.displayManager.regreet;
    in
    {
      services.displayManager.regreet.enable = true;

      # Wie der Standard-Befehl des Moduls, aber mit deutschem Tastaturlayout:
      # cage fällt sonst auf "us" zurück und das Passwort wird falsch getippt.
      services.greetd.settings.default_session.command = lib.mkForce (
        "${pkgs.coreutils}/bin/env XKB_DEFAULT_LAYOUT=${config.services.xserver.xkb.layout} "
        + "${pkgs.dbus}/bin/dbus-run-session ${lib.getExe pkgs.cage} ${lib.escapeShellArgs cfg.cageArgs} -- ${lib.getExe cfg.package}"
      );

      # Beim Login weiter Passwort statt Howdy: Nur das Passwort entsperrt
      # KWallet (siehe hyprland.nix). greetd bindet die
      # PAM-Regeln von "login" ein, daher hier und nicht unter "greetd".
      # Sperrbildschirm (hyprlock), sudo, polkit usw. nutzen weiter Howdy.
      security.pam.services.login.howdy.enable = false;
    };
}
