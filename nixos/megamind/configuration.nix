# megamind (ThinkPad T14s Gen 2, Intel). User-level config lives in ../../home.nix.
{ config, lib, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 5; # cap boot menu + /boot usage
  # The TPM unlocks the disk unattended, so the boot menu must not allow
  # editing the kernel command line (init=/bin/sh would be a root shell).
  boot.loader.systemd-boot.editor = false;

  # Unlock LUKS from the TPM2 at boot, no passphrase (the initrd is
  # systemd-based, which handles this). Enrolled once with:
  #   systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 /dev/nvme0n1p2
  # PCR 7 is the Secure Boot state, so kernel updates don't break it. The
  # passphrase keyslot stays as the fallback (asked if the TPM refuses,
  # e.g. after a firmware settings change; re-enroll then).
  boot.initrd.luks.devices."cryptroot".crypttabExtraOpts = [ "tpm2-device=auto" ];
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # btrfs subvolumes (subvol= options come from hardware-configuration.nix)
  fileSystems."/".options = [ "compress=zstd" "noatime" ];
  fileSystems."/home".options = [ "compress=zstd" "noatime" ];
  fileSystems."/nix".options = [ "compress=zstd" "noatime" ];
  fileSystems."/swap".options = [ "noatime" ];
  swapDevices = [ { device = "/swap/swapfile"; } ];
  # Compressed swap in RAM, used before the swapfile (higher priority), so
  # memory pressure stays fast instead of hitting the disk.
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  networking.hostName = "megamind";
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.backend = "iwd";

  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;
  # VA-API driver for Iris Xe: hardware video decode in Chromium/mpv.
  hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";
  # Headless Chromium for scripts that look in /usr/bin (extract-taste skill).
  environment.sessionVariables.CHROME_PATH = "/etc/profiles/per-user/adithya/bin/chromium";
  # Electron/Chromium apps run natively on Wayland instead of via XWayland.
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # ── Power ──────────────────────────────────────────────────────
  # A short press of the power key suspends instead of powering off.
  # Something sent a stray KEY_POWER on 2026-12-09 and shut the machine down.
  services.logind.settings.Login.HandlePowerKey = "suspend";
  # The MCHOSE G3 V2 mouse (BT 2717:32b0) declares Power/Sleep keys on its
  # keyboard/consumer HID nodes; none of its buttons send them, so stop
  # logind treating it as a power switch.
  services.udev.extraRules = ''
    SUBSYSTEM=="input", KERNEL=="event*", ATTRS{id/vendor}=="2717", ATTRS{id/product}=="32b0", TAG-="power-switch"
  '';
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
  # Hard-link identical files in /nix/store as they're added; the disk is tight.
  nix.settings.auto-optimise-store = true;
  # Also deduplicate what's already in the store, weekly.
  nix.optimise.automatic = true;

  # Delete old generations (and store paths only they use) weekly.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.11";
}
