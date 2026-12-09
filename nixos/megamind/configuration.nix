# megamind (ThinkPad T14s Gen 2, Intel). User-level config lives in ../../home.nix.
{ config, lib, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 10; # cap boot menu + /boot usage
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # btrfs subvolumes (subvol= options come from hardware-configuration.nix)
  fileSystems."/".options = [ "compress=zstd" "noatime" ];
  fileSystems."/home".options = [ "compress=zstd" "noatime" ];
  fileSystems."/nix".options = [ "compress=zstd" "noatime" ];
  fileSystems."/swap".options = [ "noatime" ];
  swapDevices = [ { device = "/swap/swapfile"; } ];

  networking.hostName = "megamind";
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.backend = "iwd";

  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;
  # VA-API driver for Iris Xe: hardware video decode in Chromium/mpv.
  hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

  # ── Power ──────────────────────────────────────────────────────
  # power-saver / balanced / performance profiles (powerprofilesctl).
  services.power-profiles-daemon.enable = true;
  # Intel thermal daemon: throttles before the firmware's hard limits.
  services.thermald.enable = true;
  # Battery state over D-Bus; powers off cleanly at 2% instead of dying.
  # (HybridSleep, the default, needs hibernate, which isn't set up.)
  services.upower = {
    enable = true;
    percentageLow = 10;
    percentageCritical = 5;
    percentageAction = 2;
    criticalPowerAction = "PowerOff";
  };

  hardware.bluetooth = {
    enable = true; # BlueZ daemon; bluetuith/waybar talk to it over D-Bus
    powerOnBoot = true;
  };

  services.fwupd.enable = true;
  services.tailscale.enable = true;

  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_US.UTF-8";

  users.users.adithya = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" ];
    shell = pkgs.fish;
  };

  programs.fish.enable = true;
  programs.hyprland.enable = true;

  # Login screen: greetd running tuigreet on tty1. It lists the session
  # files Hyprland installs and remembers the last user and session.
  services.greetd = {
    enable = true;
    useTextGreeter = true; # keep boot/kernel messages off the greeter
    settings.default_session = {
      user = "greeter";
      command = lib.concatStringsSep " " [
        "${pkgs.tuigreet}/bin/tuigreet"
        "--time --asterisks --remember --remember-session"
        "--sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions"
      ];
    };
  };

  # Dark mode: dconf stores the color-scheme preference, and the GTK
  # portal exposes it (org.freedesktop.appearance) to Chromium, Firefox,
  # Electron and libadwaita apps.
  programs.dconf.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  programs.firefox.enable = true;

  # Provides /lib64/ld-linux-x86-64.so.2 so prebuilt generic-Linux binaries
  # run, e.g. the self-updating Antigravity agent backend (~/.gemini/bin/agy).
  programs.nix-ld.enable = true;
  environment.systemPackages = with pkgs; [
    git
    vim
    curl
    ghostty
  ];

  # Needed for hyprlock to verify your password.
  security.pam.services.hyprlock = { };

  # Secret Service (org.freedesktop.secrets) for Electron/Chromium apps
  # (Antigravity, VS Code, Slack...). Unlocked with the login password via greetd.
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Delete old generations (and store paths only they use) weekly.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.11";
}
