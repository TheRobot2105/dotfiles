# Hyprland als Desktop (Lua-Config, Hyprland aus nixpkgs). Auf dem Laptop ist
# Plasma deaktiviert; dieses Modul bringt deshalb auch mit, was sonst Plasma
# liefert (Portal-Dateidialog, KWallet, Dolphin, KDE Connect, Bluetooth).
# Der NixOS-Teil hängt den home-manager-Teil automatisch für alle Benutzer ein.
# Farben und Fonts kommen über Stylix (Targets hyprland, waybar, fuzzel, mako, hyprlock).
{ config, inputs, ... }:
let
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.hyprland = { pkgs, ... }: {
    home-manager.sharedModules = [ hm.hyprland ];

    # Session-Eintrag im Login-Manager + xdg-desktop-portal-hyprland.
    programs.hyprland.enable = true;
    # PAM-Eintrag für hyprlock.
    programs.hyprlock.enable = true;

    # Electron/Chromium-Apps nativ unter Wayland.
    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    # --- Ersatz für Dinge, die sonst Plasma mitbringt ---

    # Dateiauswahl-Dialog über das Portal (das Hyprland-Portal hat keinen).
    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

    # KWallet wie unter Plasma weiterverwenden: PAM entsperrt die Wallet
    # "kdewallet" beim Login mit dem Passwort (greetd nutzt die Regeln von
    # "login", siehe regreet.nix), pam_kwallet_init startet beim Hyprland-
    # Start (siehe extraConfig). Helium/VS Code erkennen KWallet ohne KDE-
    # Session nicht selbst, daher --password-store=kwallet6 dort.
    security.pam.services.login.kwallet.enable = true;

    # KDE Connect (öffnet die Ports in der Firewall).
    programs.kdeconnect.enable = true;

    # Bluetooth-Verwaltung (blueman-manager, ohne Tray-Icon).
    services.blueman.enable = true;

    environment.systemPackages = with pkgs; [
      kdePackages.dolphin
      kdePackages.kio-extras # Netzwerk-/Archiv-Protokolle in Dolphin
      kdePackages.ark # Archive (zip, 7z, tar, rar, …), auch im Dolphin-Kontextmenü
      p7zip # 7z-Backend für Ark
      zip
      unzip
      kdePackages.kdegraphics-thumbnailers
      kdePackages.qtsvg # Icons in Dolphin
      kdePackages.partitionmanager
      kdePackages.kwallet # kwalletd6/ksecretd + D-Bus-Aktivierung
      kdePackages.kwalletmanager
      syncthingtray
    ];
  };

  flake.modules.homeManager.hyprland =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # Theming-Variablen aus home.sessionVariables (von Stylix gesetzt). Die
      # landen sonst nur in Shells; Hyprland startet über greetd ohne Shell,
      # daher würden per Keybind gestartete Qt-Apps (z. B. Dolphin) hell.
      sessionEnv = lib.filterAttrs (
        name: _: lib.hasPrefix "QT_" name || lib.hasPrefix "XCURSOR_" name || name == "GTK2_RC_FILES"
      ) config.home.sessionVariables;
      luaSessionEnv = lib.concatStrings (
        lib.mapAttrsToList (
          name: value: "hl.env(${builtins.toJSON name}, ${builtins.toJSON (toString value)})\n"
        ) sessionEnv
      );

      # Power-Menü über fuzzel im dmenu-Modus.
      powermenu = pkgs.writeShellScript "powermenu" ''
        choice=$(printf '%s\n' \
          "󰌾  Sperren" \
          "󰍃  Abmelden" \
          "󰒲  Standby" \
          "󰜉  Neustart" \
          "󰐥  Herunterfahren" \
          | fuzzel --dmenu --prompt "Power: " --lines 5)

        case "$choice" in
          *Sperren) loginctl lock-session ;;
          *Abmelden) hyprctl dispatch 'hl.dsp.exit()' ;;
          *Standby) systemctl suspend ;;
          *Neustart) systemctl reboot ;;
          *Herunterfahren) systemctl poweroff ;;
        esac
      '';
    in
    {
      wayland.windowManager.hyprland = {
        enable = true;
        # Paket und Portal kommen aus dem NixOS-Modul.
        package = null;
        portalPackage = null;
        # Explizit, da home.stateVersion < 26.05 sonst hyprlang wählt.
        configType = "lua";

        # Wird zu hl.config({ ... }) und mit den Stylix-Farben zusammengeführt.
        settings.config = {
          general = {
            gaps_in = 5;
            gaps_out = 5;
            border_size = 1;
            resize_on_border = true;
            layout = "dwindle";
          };
          decoration = {
            rounding = 5;
            blur = {
              enabled = true;
              size = 3;
              passes = 1;
            };
          };
          input = {
            kb_layout = "de";
            numlock_by_default = true;
            follow_mouse = 1;
            touchpad = {
              natural_scroll = true;
              disable_while_typing = false;
            };
          };
          dwindle.preserve_split = true;
          misc = {
            disable_hyprland_logo = true;
            force_default_wallpaper = 0;
          };
        };

        extraConfig = ''
          ----------------------
          ---- UMGEBUNG/QT  ----
          ----------------------
          ${luaSessionEnv}
          ------------------
          ---- MONITORE ----
          ------------------
          -- Skalierung 1 wie in Plasma ("auto" wählt auf dem Laptop-Display zu groß)
          hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

          -------------------
          ---- PROGRAMME ----
          -------------------
          local mainMod     = "SUPER"
          local terminal    = "kitty"
          local fileManager = "dolphin"
          local browser     = "firefox"
          local menu        = "fuzzel"

          ---------------
          ---- GESTEN ----
          ---------------
          hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

          -----------------
          ---- KWALLET ----
          -----------------
          -- Übergibt das Login-Passwort aus PAM an kwalletd (entsperrt die Wallet).
          hl.on("hyprland.start", function()
              hl.exec_cmd("${pkgs.kdePackages.kwallet-pam}/libexec/pam_kwallet_init")
          end)

          ------------------
          ---- KEYBINDS ----
          ------------------
          hl.bind(mainMod .. " + Return",    hl.dsp.exec_cmd(terminal))
          hl.bind(mainMod .. " + Q",         hl.dsp.window.close())
          hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd(fileManager))
          hl.bind(mainMod .. " + B",         hl.dsp.exec_cmd(browser))
          hl.bind(mainMod .. " + space",     hl.dsp.exec_cmd(menu))
          hl.bind(mainMod .. " + V",         hl.dsp.window.float({ action = "toggle" }))
          hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen())
          hl.bind(mainMod .. " + J",         hl.dsp.layout("togglesplit"))
          hl.bind(mainMod .. " + L",         hl.dsp.exec_cmd("loginctl lock-session"))
          hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("hyprctl dispatch 'hl.dsp.exit()'"))
          hl.bind(mainMod .. " + Escape",    hl.dsp.exec_cmd("${powermenu}"))

          -- Fokus mit Pfeiltasten
          hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
          hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
          hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
          hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

          -- Workspaces 1–10 wechseln / Fenster verschieben
          for i = 1, 10 do
              local key = i % 10
              hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
              hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
          end

          -- Scratchpad
          hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
          hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

          -- Durch Workspaces scrollen
          hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
          hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

          -- Fenster mit Maus verschieben / Größe ändern
          hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
          hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

          -- Screenshots: Bereich bzw. ganzer Bildschirm in die Zwischenablage
          hl.bind("Print",         hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | wl-copy"))
          hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grim - | wl-copy"))

          -- Multimedia- und Helligkeitstasten
          hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
          hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
          hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
          hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
          hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
          hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })
          hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
          hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
          hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
          hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

          ----------------------
          ---- WINDOW-RULES ----
          ----------------------
          hl.window_rule({
              name  = "suppress-maximize-events",
              match = { class = ".*" },
              suppress_event = "maximize",
          })

          hl.window_rule({
              name  = "fix-xwayland-drags",
              match = {
                  class      = "^$",
                  title      = "^$",
                  xwayland   = true,
                  float      = true,
                  fullscreen = false,
                  pin        = false,
              },
              no_focus = true,
          })
        '';
      };

      # Statusleiste (startet über hyprland-session.target).
      programs.waybar = {
        enable = true;
        systemd.enable = true;
        settings.main = {
          layer = "top";
          position = "top";
          height = 30;
          modules-left = [ "hyprland/workspaces" ];
          modules-center = [ "clock" ];
          modules-right = [
            "pulseaudio"
            "network"
            "battery"
            "tray"
          ];
          clock = {
            format = "{:%a %d.%m. %H:%M}";
            tooltip-format = "<tt>{calendar}</tt>";
          };
          pulseaudio = {
            format = "{icon} {volume}%";
            format-muted = "󰝟";
            format-icons.default = [
              "󰕿"
              "󰖀"
              "󰕾"
            ];
            on-click = "pavucontrol";
          };
          network = {
            format-wifi = "󰖩 {essid}";
            format-ethernet = "󰈀";
            format-disconnected = "󰖪";
            tooltip-format = "{ifname}: {ipaddr}";
          };
          battery = {
            format = "{icon} {capacity}%";
            format-charging = "󰂄 {capacity}%";
            format-icons = [
              "󰁺"
              "󰁼"
              "󰁾"
              "󰂀"
              "󰁹"
            ];
            states = {
              warning = 25;
              critical = 10;
            };
          };
          tray.spacing = 8;
        };
      };

      # App-Launcher
      programs.fuzzel.enable = true;

      # Benachrichtigungen
      services.mako = {
        enable = true;
        settings.default-timeout = 5000;
      };

      # Sperrbildschirm + Idle-Verhalten
      programs.hyprlock.enable = true;
      services.hypridle = {
        enable = true;
        settings = {
          general = {
            lock_cmd = "pidof hyprlock || hyprlock";
            before_sleep_cmd = "loginctl lock-session";
            after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
          };
          listener = [
            {
              timeout = 300;
              on-timeout = "loginctl lock-session";
            }
            {
              timeout = 600;
              on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
              on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
            }
          ];
        };
      };

      # Wallpaper-Diashow wie in Plasma (alle 10 Minuten, zufällige Reihenfolge).
      services.hyprpaper = {
        enable = true;
        settings = {
          splash = false;
          wallpaper = [
            {
              monitor = "";
              path = "${inputs.wallpaper}/wallpaper";
              timeout = 600;
              order = "random";
            }
          ];
        };
      };

      # Wayland-Dienste (waybar, hypridle, hyprpaper, …) nur in der
      # Hyprland-Session starten, nicht in Plasma (Default wäre
      # graphical-session.target, das auch Plasma erreicht).
      wayland.systemd.target = "hyprland-session.target";

      # Tray-Icon für NetworkManager in waybar. Das Modul hängt fest an
      # graphical-session.target; ohne Override doppeltes Icon in Plasma.
      # waybar hängt zusätzlich an tray.target; das könnte auch in Plasma
      # gestartet werden, daher nur an die Hyprland-Session binden.
      systemd.user.services.waybar = {
        Unit.PartOf = lib.mkForce [ "hyprland-session.target" ];
        Install.WantedBy = lib.mkForce [ "hyprland-session.target" ];
      };

      services.network-manager-applet.enable = true;
      systemd.user.services.network-manager-applet = {
        Unit.PartOf = lib.mkForce [ "hyprland-session.target" ];
        Install.WantedBy = lib.mkForce [ "hyprland-session.target" ];
      };

      # Polkit-Agent (Passwortabfrage für GUI-Programme), sonst von Plasma.
      services.hyprpolkitagent.enable = true;

      # KDE Connect im Hintergrund + Tray-Icon.
      services.kdeconnect = {
        enable = true;
        indicator = true;
      };

      # Icon-Theme wie unter Plasma (Breeze). Ohne Theme fehlen z. B. die
      # Netzwerk-Symbole von nm-applet im Tray (nur Adwaita vorhanden).
      stylix.icons = {
        enable = true;
        package = pkgs.kdePackages.breeze-icons;
        dark = "breeze-dark";
        light = "breeze";
      };

      home.packages = with pkgs; [
        grim
        slurp
        wl-clipboard
        brightnessctl
        playerctl
        pavucontrol
      ];
    };
}
