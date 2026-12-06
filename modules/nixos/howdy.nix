# Gesichtserkennung per Howdy (IR-Kamera) als Alternative zum Passwort.
# control = "sufficient": Erkennt Howdy das Gesicht, ist man angemeldet;
# schlägt es fehl oder läuft das Timeout ab, wird ganz normal nach dem Passwort gefragt.
#
# Einrichtung nach dem Rebuild (einmalig):
#   sudo howdy add    # Gesicht anlernen
#   sudo howdy test   # Kamerabild prüfen
# Der IR-Strahler der HP-Kamera funktioniert ohne linux-enable-ir-emitter.
{
  flake.modules.nixos.howdy =
    { lib, ... }:
    let
      # Stabiler Pfad zur "HP IR Camera" (wird zu /dev/video2), unabhängig von der Enumerationsreihenfolge.
      irCamera = "/dev/v4l/by-path/pci-0000:04:00.4-usb-0:2:1.2-video-index0";
    in
    {
      services.howdy = {
        enable = true;
        control = "sufficient";
        settings = {
          core = {
            detection_notice = true;
            no_confirmation = true;
          };
          video = {
            device_path = irCamera;
            dark_threshold = 90; # IR-Bilder sind dunkler als normale Kamerabilder
          };
        };
      };

      # Beim Login-Screen weiter Passwort verwenden: KWallet braucht das Passwort
      # zum Entsperren. Lockscreen (kde), sudo, polkit usw. nutzen Howdy.
      security.pam.services.plasmalogin.howdy.enable = lib.mkForce false;
    };
}
