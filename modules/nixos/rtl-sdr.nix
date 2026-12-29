# RTL-SDR-Stick: Treiber/udev-Regeln und Empfangsprogramme.
# Immer nur ein Programm kann den Stick gleichzeitig nutzen.
{
  flake.modules.nixos.rtl-sdr =
    { pkgs, ... }:
    {
      # Installiert rtl_test/rtl_fm, setzt die USB-Rechte (Gruppe plugdev)
      # und sperrt die störenden DVB-T-Kernelmodule.
      hardware.rtl-sdr.enable = true;
      users.users.felix.extraGroups = [ "plugdev" ];

      environment.systemPackages = with pkgs; [
        sdrpp # Wasserfall, Reinhören
        rtl_433 # Funksensoren, MQTT
        multimon-ng # APRS schnell testen
        direwolf # APRS dauerhaft, später auch Senden
      ];
    };
}
