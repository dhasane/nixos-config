{ config, pkgs, ... }:

{
  # Keyboard layout is configured in ~/.config/niri/config.kdl (xkb block).
  # niri owns xkb for the Wayland session and propagates it to xwayland apps.
  # The block below is kept commented for the case of moving back to an X11
  # session (GNOME-on-Xorg, i3, etc.) — re-enable and keep in sync with niri.
  # services.xserver.xkb = {
  #   layout = "us,latam";
  #   variant = "";
  #   options = "grp:alt_shift_toggle,lv3:ralt_switch";
  # };

  services.keyd.enable = true;
  services.keyd.keyboards.default = {
    ids = [ "*" ];
    settings = {
      main = {
        # Dual-role Caps Lock: tap = Esc, hold = Ctrl
        capslock = "overload(control, esc)";
        leftcontrol = "overload(control, esc)";
      };
    };
  };

  # Configure console keymap
  console.keyMap = "es";

  # Touchpad + pointer input.
  services.libinput.enable = true;

  environment.sessionVariables = {
    MOZ_USE_XINPUT2 = "1";
  };

  # Configure keymap in X11
  # services.xserver.xkb = {
  #  layout = "us";
  #  variant = "";
  # };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;
}
