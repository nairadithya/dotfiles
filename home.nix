{ config, pkgs, inputs, ... }:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";

  # Symlink straight into the git checkout (not the Nix store), so edits
  # to configs take effect without a rebuild.
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";

  configs = [
    "hypr"
    "waybar"
    "fuzzel"
    "fnott"
    "ghostty"
    "fastfetch"
    "zathura"
    "presenterm"
    "wallpaper"
    "starship.toml"
    "electron-flags.conf"
    # fish: link pieces individually; fish rewrites fish_variables itself
    "fish/config.fish"
    "fish/conf.d"
    "fish/functions"
  ];
in
{
  home.stateVersion = "26.11";

  # ── Config files ───────────────────────────────────────────────
  xdg.configFile = builtins.listToAttrs (map (p: {
    name = p;
    value.source = link ".config/${p}";
  }) configs);

  home.file.".gitconfig".source = link ".gitconfig";

  # ── Packages ───────────────────────────────────────────────────
  home.packages = with pkgs; [
    # Hyprland ecosystem
    waybar
    fuzzel
    fnott
    hyprpaper
    hypridle
    hyprlock
    hyprpolkitagent
    hyprshutdown # power menu: close apps cleanly, then exit
    inputs.hyprscreenshot.packages.${pkgs.stdenv.hostPlatform.system}.hyprscreenshot

    wl-clipboard
    jq
    libnotify # notify-send

    # Clipboard
    clipse

    # Hardware / media keys, waybar click actions
    brightnessctl
    playerctl
    pavucontrol
    bluetuith

    # Script interpreters (power-menu is lua, connections-menu is python)
    lua
    python3

    # Apps
    sioyek
    mpv
    hunspellDicts.en_GB-ise # jinx-languages "en_GB" (via enchant)
    slack
    vesktop
    cider-2 # Apple Music client
    claude-code
    (callPackage ./pkgs/claude-desktop/package.nix { }) # not in nixpkgs yet
    opencode
    opencode-desktop
    antigravity-cli

    fastfetch
    starship # config.fish runs `starship init fish`
    broot # fish `br` function
    typst

    # Dev tooling
    github-cli
    difftastic # difft, used by the git difftool and dft/dshow/dlog aliases
    gcc
    gnumake
    uv
    bun

    # Fonts (ghostty, waybar, fnott all use CaskaydiaCove)
    nerd-fonts.caskaydia-cove
    ibm-plex # Sans, Serif, Mono, Condensed, Math and CJK variants
  ];

  fonts.fontconfig.enable = true;

  # ── Cursor ─────────────────────────────────────────────────────
  # Bibata (Modern Classic shape) recoloured to the atlas palette. The
  # package builds both formats: SVG hyprcursors for Hyprland (sharp at
  # any scale, so the 4K@2x and 1440p@1x monitors match) and xcursors for
  # GTK/Qt/XWayland. Hyprland reads the theme from hypr/env.lua.
  home.pointerCursor = {
    name = "Bibata-Caelestia";
    size = 24;
    package = pkgs.bibata-caelestia.overrideAttrs {
      env.SCHEME_COLOURS = builtins.toJSON {
        surface = "121212"; # fill
        primary = "ffffff"; # outline ("ff6507" for an orange outline)
        secondary = "ff6507";
        outline = "737373";
        surfaceContainerHigh = "404040";
        # busy/progress spinner segments
        blue = "ff6507";
        red = "ff6507";
        yellow = "ff9a57";
        green = "ffffff";
      };
    };
    gtk.enable = true;
    hyprcursor.enable = true;
    enable = true;
  };

  # ── Dark mode ──────────────────────────────────────────────────
  # color-scheme is what the portal reports to browsers / libadwaita;
  # the gtk + qt themes cover GTK3 and Qt apps that ignore it.
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = "Adwaita-dark";
  };

  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
  };

  qt = {
    enable = true;
    platformTheme.name = "adwaita";
    style.name = "adwaita-dark";
  };

  # ── Services ───────────────────────────────────────────────────
  services.syncthing.enable = true;

  programs.chromium = {
    enable = true;
    package = pkgs.chromium;
    commandLineArgs = [
      "--ozone-platform-hint=auto" # native Wayland
      # one --enable-features only: Chromium ignores all but the last.
      # AcceleratedVideoDecodeLinuxGL turns on VA-API decode under Wayland.
      "--enable-features=WaylandWindowDecorations,AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL"
    ];
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "chromium-browser.desktop";
      "x-scheme-handler/http" = "chromium-browser.desktop";
      "x-scheme-handler/https" = "chromium-browser.desktop";
    };
  };

  programs.emacs = {
    enable = true;
    package = pkgs.emacs-pgtk; # native Wayland
    # Packages with native modules come from Nix, prebuilt against their
    # C libraries (jinx needs enchant headers that aren't on the system).
    # Tree-sitter grammars also come from Nix, built against the same
    # tree-sitter as this Emacs (no runtime compiling or ABI mismatches).
    extraPackages = epkgs: [
      epkgs.jinx
      epkgs.treesit-grammars.with-all-grammars
    ];
  };

  # Replaces emacs.service.d/override.conf. Hyprland autostart already
  # imports the session env and restarts this unit.
  services.emacs = {
    enable = true;
    extraOptions = [ "--init-directory" "${config.home.homeDirectory}/.emacs.d" ];
  };
}
