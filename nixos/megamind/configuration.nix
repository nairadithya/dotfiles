# megamind (ThinkPad T14s Gen 2, Intel). User-level config lives in ../../home.nix.
{ config, lib, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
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

  # Dark mode: dconf stores the color-scheme preference, and the GTK
  # portal exposes it (org.freedesktop.appearance) to Chromium, Firefox,
  # Electron and libadwaita apps.
  programs.dconf.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  programs.firefox.enable = true;
  environment.systemPackages = with pkgs; [
    git
    vim
    curl
    ghostty
  ];

  # Needed for hyprlock to verify your password.
  security.pam.services.hyprlock = { };

  # Logseq still runs from flatpak (see .config/hypr/apps.lua).
  services.flatpak.enable = true;
  systemd.services.flatpak-update = {
    description = "Update flatpaks";
    path = [ pkgs.flatpak ];
    script = "flatpak update --noninteractive --assumeyes";
    startAt = "daily";
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Allow all unfree packages. This also covers home.nix: with
  # useGlobalPkgs, home-manager uses this nixpkgs and ignores its own
  # nixpkgs.config.
  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.11";
}
