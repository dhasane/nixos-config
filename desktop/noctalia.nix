{ lib, config, pkgs, vars, ... }:

{
  # Noctalia is a Wayland desktop shell, typically paired with the niri
  # scrollable-tiling compositor.  Noctalia provides the bar, launcher,
  # lock screen, notifications, and control center; niri provides window
  # management.
  #
  # Prerequisites already satisfied by other modules:
  #   networking.networkmanager.enable  — system/network.nix
  #   hardware.bluetooth.enable         — hardware/bluetooth.nix
  #   services.power-profiles-daemon or services.tuned — hardware/power.nix
  #
  # The noctalia NixOS module (injected via flake.nix) makes
  # programs.noctalia available system-wide.

  # -- Compositor ----------------------------------------------------------------

  programs.niri = {
    enable = true;
  };

  # Autostart xwayland-satellite when a niri session begins.
  # niri merges /etc/niri/config.kdl with the user config (~/.config/niri/config.kdl).
  # noctalia is started as a systemd user service (see below) so it restarts on
  # failure and doesn't race with spawn-at-startup across merged configs.
  environment.etc."niri/config.kdl".text = ''
    spawn-at-startup "xwayland-satellite"
  '';

  # XWayland for X11 apps (Steam, Wine, etc.) under niri.
  # niri doesn't start XWayland itself; xwayland-satellite is the daemon that
  # runs it and bridges X11 clients to the Wayland compositor. DISPLAY=:0
  # points X11 apps at the socket xwayland-satellite opens.
  programs.xwayland.enable = true;

  # -- Display manager -----------------------------------------------------------

  # greetd + tuigreet is a minimal, session-agnostic greeter that works well
  # with Wayland-only setups.  Swap for GDM/SDDM if preferred.
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${lib.getExe pkgs.greetd.tuigreet} --time --remember --cmd niri-session";
      user = "greeter";
    };
  };

  # -- Shell ---------------------------------------------------------------------

  programs.noctalia = {
    enable = true;
    # Enables NetworkManager, bluetooth, upower, and power-profiles-daemon
    # (or tuned) via the upstream module — avoids duplicating those options here.
    recommendedServices.enable = true;
    # Per-user settings belong in the home-manager module (programs.noctalia.settings).
    # Config lives at ~/.config/noctalia/config.toml.
  };

  # -- Recommended packages ------------------------------------------------------

  environment.systemPackages = with pkgs; [
    # XWayland daemon for niri — brings X11 apps (Steam, Wine, etc.) online.
    xwayland-satellite

    # Terminal emulator (niri's default keybind spawns a terminal).
    kitty

    # Polkit agent — needed for privilege escalation dialogs in Wayland sessions.
    polkit_gnome

    # Wallpaper / image viewer used by Noctalia's wallpaper picker.
    swww

    # Screenshot tooling.
    grim
    slurp

    # Volume control (media keys via wpctl).
    wireplumber

    # Media player control (media keys via playerctl).
    playerctl

    # Brightness control (brightness keys).
    brightnessctl
  ];

  # -- Polkit agent autostart ----------------------------------------------------

  security.polkit.enable = true;

  systemd.user.services.noctalia = {
    description = "Noctalia desktop shell";
    wantedBy = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "/run/current-system/sw/bin/noctalia";
      Restart = "always";
      RestartSec = "2s";
    };
  };

  systemd.user.services.polkit-gnome-authentication-agent = {
    description = "Polkit GNOME authentication agent";
    wantedBy = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = "2s";
      StartLimitBurst = 3;
    };
  };

  # -- Cursor --------------------------------------------------------------------

  environment.variables = {
    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE = "24";
    # GDK_BACKEND intentionally not set globally — forcing wayland breaks X11
    # apps (Steam, etc.) that run via XWayland.
  };

  environment.sessionVariables = {
    # Point X11 apps at the socket opened by xwayland-satellite.
    DISPLAY = ":0";
    # Hint Electron/Chromium apps (Spotify, VSCode, Discord…) to use Wayland.
    NIXOS_OZONE_WL = "1";
  };
}
