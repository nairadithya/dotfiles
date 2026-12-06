hl.on("hyprland.start", function ()  
 hl.exec_cmd("fnott")
 hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
 hl.exec_cmd("hex start")
 hl.exec_cmd("clipse -listen")
 hl.exec_cmd(
  "systemctl --user import-environment DISPLAY WAYLAND_DISPLAY XAUTHORITY " ..
  "XDG_RUNTIME_DIR XDG_CURRENT_DESKTOP XDG_SESSION_TYPE DBUS_SESSION_BUS_ADDRESS " ..
  "&& systemctl --user restart emacs.service"
 )
 hl.exec_cmd("hypridle")
 hl.exec_cmd("hyprpaper")
 hl.exec_cmd("waybar")
 hl.exec_cmd("systemctl --user start hyprpolkitagent")
 hl.exec_cmd("dbus-update-activation-environment --systemd --all")
end)
