-- XDG_DATA_DIRS is set by NixOS; overriding it hides every app/icon from fuzzel.

-- Cursor theme (installed by home.pointerCursor in home.nix). Set here
-- because tuigreet starts Hyprland without the home-manager session vars.
hl.env("HYPRCURSOR_THEME", "Bibata-Caelestia")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Caelestia")
hl.env("XCURSOR_SIZE", "24")
