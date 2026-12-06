-- DMS Window Rules — managed by Dux Shell
-- Do not edit manually; changes may be overwritten

-- DMS-RULE: id=wr_1792571450655314724, name=warp-taskbar
hl.window_rule({ match = { class = "^warp-taskbar$" }, float = true })

-- DMS-RULE: id=wr_1793461331911207974, name=hyprland-share-picker
hl.window_rule({ match = { class = "^hyprland-share-picker$", float = true, fullscreen_state_client = 0 }, float = true })

-- DMS-RULE: id=wr_1793504476659136253, name=steam_app_3872626893
hl.window_rule({ match = { class = "^steam_app_3872626893$" }, float = true, maximize = true })

-- DMS-RULE: id=wr_1793504514812933749, name=steam
hl.window_rule({ match = { class = "^steam$", xwayland = true }, float = true })

-- DMS-RULE: id=wr_1793597045626512423, name=dev.duxlabs.shell
hl.window_rule({ match = { class = "^dev.duxlabs.shell$" }, float = true })

-- DMS-RULE: id=wr_1794537128948433904, name=xdg-desktop-portal-gtk
hl.window_rule({ match = { class = "^xdg-desktop-portal-gtk$", float = true }, float = true, size = { 500, 500 } })

-- DMS-RULE: id=dms-floating-windows, name=DMS Floating Windows
hl.window_rule({ match = { class = "^(dev\\.duxlabs\\.shell|com\\.danklinux\\.dms)$" }, float = true })

-- DMS-RULE: id=dms-window-opaque, name=DMS Window Opaque
hl.window_rule({ match = { class = "^(dev\\.duxlabs\\.shell|com\\.danklinux\\.dms)$" }, opaque = true })
