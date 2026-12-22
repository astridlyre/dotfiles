------------------
---- HELPERS ----
------------------

local function each(xs, register)
	for _, x in ipairs(xs) do
		register(x)
	end
end

------------------
---- MONITORS ----
------------------

each({
	{ output = "eDP-2",                                    mode = "preferred", position = "auto", scale = 1 },
	{ output = "desc:Microstep MSI MAG161V AA1H039010001", mode = "preferred", position = "auto", scale = "auto" },
	{ output = "",                                         mode = "preferred", position = "auto", scale = 1 },
	{ output = "DP-3",                                     mode = "preferred", position = "auto", scale = 1,     transform = 1 },
}, hl.monitor)

---------------------
---- MY PROGRAMS ----
---------------------

local terminal     = "~/.config/hypr/scripts/term.sh" -- foot, through its server
local file_manager = terminal .. " --app-id=yazi yazi"
local menu         = "rofi-only -i -show run"
local browser      = "firefox-developer-edition"

-------------------
---- AUTOSTART ----
-------------------

local autostart    = {
	"dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP && systemctl --user start hyprland-session.target",
	"swaybg -c E6E4DF",
	"foot --server",
	"dunst",
	"/usr/lib/polkit-gnome-authentication-agent-1",
	"waybar",
	"hyprctl setcursor catppuccin-latte-dark-cursors 28",
	"hypridle",
}

hl.on("hyprland.start", function()
	each(autostart, hl.exec_cmd)
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

each({
	{ "HYPRCURSOR_THEME",    "catppuccin-latte-dark-cursors" },
	{ "HYPRCURSOR_SIZE",     "28" },
	{ "GTK_SCALE",           "1" },
	{ "GTK_BACKEND",         "wayland,x11,*" },
	{ "GTK_THEME",           "adw-gtk3" },
	{ "QT_QPA_PLATFORM",     "wayland;xcb" },
	{ "SDL_VIDEODRIVER",     "wayland" },
	{ "XDG_SESSION_DESKTOP", "Hyprland" },
	{ "XCURSOR_SIZE",        "28" },
	{ "XCURSOR_THEME",       "catppuccin-latte-dark-cursors" },
}, function(pair)
	hl.env(pair[1], pair[2])
end)

-----------------------------------
---- LOOK, FEEL, INPUT, MISC ----
-----------------------------------

hl.config({
	general = {
		gaps_in          = 2,
		gaps_out         = 4,
		border_size      = 2,

		col              = {
			active_border   = "rgb(1A1918)",
			inactive_border = "rgb(e6e4df)",
		},

		resize_on_border = false,
		allow_tearing    = false,
		layout           = "dwindle",
	},

	decoration = {
		rounding         = 15,
		active_opacity   = 1.0,
		inactive_opacity = 1.0,

		shadow           = { enabled = false },
		blur             = { enabled = false },
	},

	dwindle = {
		preserve_split = true,
	},

	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo   = true,
	},

	ecosystem = {
		no_update_news = true,
	},

	xwayland = {
		force_zero_scaling = true,
	},

	cursor = {
		inactive_timeout = 1,
	},

	input = {
		kb_layout    = "us",
		kb_variant   = "",
		kb_model     = "",
		kb_options   = "ctrl:nocaps",
		kb_rules     = "",

		repeat_rate  = 80,
		repeat_delay = 360,

		follow_mouse = 1,
		sensitivity  = 0.375,

		touchpad     = {
			natural_scroll       = true,
			disable_while_typing = true,
			clickfinger_behavior = true,
			-- tap_to_click = false,
		},
	},
})

hl.animation({ leaf = "global", enabled = false })

hl.gesture({
	fingers   = 3,
	direction = "horizontal",
	action    = "workspace",
})

hl.device({
	name        = "epic-mouse-v1",
	sensitivity = -0.5,
})

--------------------------
---- WORKSPACE RULES ----
--------------------------

hl.workspace_rule({ workspace = "name:external", monitor = "DP-3" })

each({ "1", "2", "3", "4", "5", "6" }, function(ws)
	hl.workspace_rule({ workspace = ws, monitor = "eDP-2" })
end)

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"
local osd     = "~/.config/hypr/scripts/osd.sh"

each({
	{ mainMod .. " + Return",            hl.dsp.exec_cmd(terminal) },
	{ mainMod .. " + Q",                 hl.dsp.window.close() },
	{ mainMod .. " + B",                 hl.dsp.exec_cmd(browser) },
	{ mainMod .. " + T",                 hl.dsp.window.float({ action = "toggle" }) },
	{ mainMod .. " + R",                 hl.dsp.exec_cmd(menu) },
	{ mainMod .. " + M",                 hl.dsp.exec_cmd("beekeeper-studio --enable-features=WaylandWindowDecorations --ozone-platform=wayland") },
	{ mainMod .. " + N",                 hl.dsp.exec_cmd("pkill -x rofi; while pgrep -x rofi >/dev/null; do sleep 0.02; done; networkmanager_dmenu") },
	{ mainMod .. " + E",                 hl.dsp.exec_cmd(file_manager) },
	{ mainMod .. " + Backspace",         hl.dsp.exec_cmd("loginctl lock-session") },

	{ mainMod .. " + Tab",               hl.dsp.exec_cmd("rofi-only -i -show window") },
	{ mainMod .. " + D",                 hl.dsp.exec_cmd("rofi-only -i -show drun -modi drun,filebrowser,run,window") },
	{ mainMod .. " + SHIFT + S",         hl.dsp.exec_cmd("systemctl suspend") },

	{ mainMod .. " + SHIFT + X",         hl.dsp.exec_cmd([[command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()']]) },

	-- Notifications: dismiss, dismiss all, recall, run the default action
	{ mainMod .. " + comma",             hl.dsp.exec_cmd("dunstctl close") },
	{ mainMod .. " + SHIFT + comma",     hl.dsp.exec_cmd("dunstctl close-all") },
	{ mainMod .. " + period",            hl.dsp.exec_cmd("dunstctl history-pop") },
	{ mainMod .. " + SHIFT + period",    hl.dsp.exec_cmd("dunstctl action") },

	{ "Print",                           hl.dsp.exec_cmd([[grim "$HOME/Pictures/Screenshots/$(date) Screenshot.png"]]) },
	{ mainMod .. " + P",                 hl.dsp.exec_cmd([[grim -g "$(slurp)" "$HOME/Pictures/Screenshots/$(date) Screenshot.png"]]) },
	{ mainMod .. " + SHIFT + P",         hl.dsp.exec_cmd([[grim -g "$(slurp)" - | wl-copy]]) },

	{ mainMod .. " + mouse_down",        hl.dsp.focus({ workspace = "e+1" }) },
	{ mainMod .. " + mouse_up",          hl.dsp.focus({ workspace = "e-1" }) },

	{ mainMod .. " + SHIFT + mouse:272", hl.dsp.window.drag(),                                                                                            { mouse = true } },
	{ mainMod .. " + SHIFT + mouse:273", hl.dsp.window.resize(),                                                                                          { mouse = true } },

	{ "XF86MonBrightnessUp",             hl.dsp.exec_cmd(osd .. " brightness up"),                                                                        { locked = true, repeating = true } },
	{ "XF86MonBrightnessDown",           hl.dsp.exec_cmd(osd .. " brightness down"),                                                                      { locked = true, repeating = true } },
	{ "XF86AudioRaiseVolume",            hl.dsp.exec_cmd(osd .. " volume up"),                                                                            { locked = true, repeating = true } },
	{ "XF86AudioLowerVolume",            hl.dsp.exec_cmd(osd .. " volume down"),                                                                          { locked = true, repeating = true } },
	{ "XF86AudioMute",                   hl.dsp.exec_cmd(osd .. " volume mute"),                                                                          { locked = true } },
	{ "XF86AudioNext",                   hl.dsp.exec_cmd("playerctl next"),                                                                               { locked = true } },
	{ "XF86AudioPause",                  hl.dsp.exec_cmd("playerctl play-pause"),                                                                         { locked = true } },
	{ "XF86AudioPlay",                   hl.dsp.exec_cmd("playerctl play-pause"),                                                                         { locked = true } },
	{ "XF86AudioPrev",                   hl.dsp.exec_cmd("playerctl previous"),                                                                           { locked = true } },
}, function(bind)
	hl.bind(bind[1], bind[2], bind[3])
end)

each({
	{ key = "h", direction = "left",  resize = { x = -64, y = 0, relative = true } },
	{ key = "l", direction = "right", resize = { x = 64, y = 0, relative = true } },
	{ key = "k", direction = "up",    resize = { x = 0, y = -64, relative = true } },
	{ key = "j", direction = "down",  resize = { x = 0, y = 64, relative = true } },
}, function(d)
	hl.bind(mainMod .. " + " .. d.key, hl.dsp.focus({ direction = d.direction }))
	hl.bind(mainMod .. " + SHIFT + " .. d.key, hl.dsp.window.swap({ direction = d.direction }))
	hl.bind(mainMod .. " + CTRL + " .. d.key, hl.dsp.window.resize(d.resize))
end)

each({ 1, 2, 3, 4, 5, 6 }, function(i)
	local ws = tostring(i)
	hl.bind(mainMod .. " + " .. ws, hl.dsp.focus({ workspace = ws }))
	hl.bind(mainMod .. " + SHIFT + " .. ws, hl.dsp.window.move({ workspace = ws, follow = false }))
end)

hl.bind(mainMod .. " + 0", hl.dsp.focus({ workspace = "name:external" }))
hl.bind(mainMod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = "name:external" }))

-------------------------
---- POP-UP APPS ----
-------------------------
-- Each app has its own special workspace. Its key starts the app if it isn't
-- running, and otherwise shows or hides it. Quitting the app closes the pop-up.

local popups = {
	{ key = "grave", name = "term",      cmd = "",        size = "(monitor_w*0.6) (monitor_h*0.6)" },
	{ key = "A",     name = "mail",      cmd = "aerc",    size = "(monitor_w*0.85) (monitor_h*0.85)" },
	{ key = "V",     name = "audio",     cmd = "wiremix", size = "(monitor_w*0.5) (monitor_h*0.5)" },
	{ key = "U",     name = "bluetooth", cmd = "bluetui", size = "(monitor_w*0.5) (monitor_h*0.6)" },
	{ key = "O",     name = "tasks",     cmd = "~/.config/hypr/scripts/tasks.sh", size = "(monitor_w*0.5) (monitor_h*0.6)" },
	{ key = "W",     name = "hours",     cmd = "~/.config/hypr/scripts/hours.sh", size = "(monitor_w*0.5) (monitor_h*0.6)" },
}

local popup_cmds = {} -- workspace name -> command

each(popups, function(p)
	local app_id    = "popup-" .. p.name
	local workspace = "special:" .. p.name

	popup_cmds[workspace] = terminal .. " --app-id=" .. app_id .. " " .. p.cmd

	hl.bind(mainMod .. " + " .. p.key, hl.dsp.workspace.toggle_special(p.name))
	hl.window_rule({
		name      = app_id,
		match     = { class = "^(" .. app_id .. ")$" },
		workspace = workspace,
		center    = true,
		float     = true,
		size      = p.size,
	})
end)

hl.on("workspace.created", function(ws)
	local cmd = ws and popup_cmds[ws.name]
	if cmd and ws.is_empty then hl.exec_cmd(cmd) end
end)

--------------------------------
---- QUIET WHILE SHARING ----
--------------------------------
-- Hold notifications while the screen is shared or recorded; they appear afterwards.
-- Critical ones still show (override_pause_level in dunstrc).

local shares  = 0   -- running screen shares
local quieted = nil -- what dunst was last told

local function update_quiet()
	local quiet = shares > 0
	if quiet == quieted then return end
	quieted = quiet
	hl.exec_cmd("dunstctl set-pause-level " .. (quiet and 50 or 0))
end

hl.on("screenshare.state", function(active)
	shares = math.max(0, shares + (active and 1 or -1))
	-- Wait a moment, so that a screenshot doesn't count as sharing
	hl.timer(update_quiet, { timeout = 300, type = "oneshot" })
end)

-- Changing workspace puts the open pop-up away
hl.config({ binds = { hide_special_on_workspace_change = true } })

--------------------------
---- WINDOW RULES ----
--------------------------

each({
	{
		name = "float-pavucontrol",
		match = { class = "^(org.pulseaudio.pavucontrol)$" },
		center = true,
		float = true,
		size = "(monitor_w*0.4) (monitor_h*0.4)",
	},
	{
		name = "float-rofi",
		match = { class = "^(Rofi)$" },
		float = true,
	},
	{
		name = "float-bluetooth",
		match = { class = "^(blueman-manager)$" },
		center = true,
		float = true,
		size = "(monitor_w*0.33) (monitor_h*0.5)",
	},
	{
		-- Opened by networkmanager_dmenu ("Edit connections" and "show password")
		name = "float-nmtui",
		match = { class = "^(nmtui)$" },
		center = true,
		float = true,
		size = "(monitor_w*0.45) (monitor_h*0.6)",
	},
	{
		-- yazi as the file picker (xdg-desktop-portal-termfilechooser)
		name = "float-filepicker",
		match = { class = "^(filepicker)$" },
		center = true,
		float = true,
		size = "(monitor_w*0.6) (monitor_h*0.6)",
	},
	{
		-- Terminal output in Neovim (foot/scrollback.sh)
		name = "float-scrollback",
		match = { class = "^(scrollback)$" },
		center = true,
		float = true,
		size = "(monitor_w*0.85) (monitor_h*0.85)",
	},
	{
		name = "open-image-float",
		match = { title = "^(Open Image).*" },
		center = true,
		float = true,
		size = "(monitor_w*0.45) (monitor_h*0.4)",
	},
	{
		name = "export-image-float",
		match = { title = "^(Export Image).*" },
		center = true,
		float = true,
		size = "(monitor_w*0.45) (monitor_h*0.4)",
	},
	{
		name = "open-file-float",
		match = { title = "^(Open File).*" },
		center = true,
		float = true,
		size = "(monitor_w*0.45) (monitor_h*0.4)",
	},
	{
		name = "file-upload-float",
		match = { title = "^(File Upload).*" },
		center = true,
		float = true,
		size = "(monitor_w*0.45) (monitor_h*0.4)",
	},
	{
		name = "extension-popup-float",
		match = { title = "^(Extension).*" },
		center = true,
		float = true,
		size = "(monitor_w*0.33) (monitor_h*0.25)",
	},
	{
		name = "library-popup-float",
		match = { title = "^(Library).*" },
		center = true,
		float = true,
		size = "(monitor_w*0.4) (monitor_h*0.5)",
	},
	{
		name           = "suppress-maximize",
		match          = { class = ".*" },
		suppress_event = "maximize",
	},
}, hl.window_rule)

-------------------------------------
---- FLOAT POPUPS TITLED LATE ----
-------------------------------------
-- Firefox opens extension popups (Bitwarden MFA/passkey, etc.) titled just
-- "Firefox Developer Edition" and renames them a moment later, after window
-- rules have already decided "tiled". So float them when the title changes.
--
-- Patterns are Lua patterns: escape ( ) . - + * ? [ ] ^ $ % with %.

local late_float = {
	{ class = "^firefox", title = "^Extension: ", size = { 520, 760 } },
}

local floated = {} -- address -> true, so each window is handled once

local function try(dispatcher)
	local ok, err = pcall(hl.dispatch, dispatcher)
	if not ok then
		hl.notification.create({ text = "late-float: " .. tostring(err), timeout = 8000 })
	end
end

hl.on("window.title", function(w)
	if not w or w.floating or floated[w.address] then return end
	for _, r in ipairs(late_float) do
		if (w.class or ""):find(r.class) and (w.title or ""):find(r.title) then
			floated[w.address] = true
			try(hl.dsp.window.float({ action = "enable", window = w }))
			try(hl.dsp.window.resize({ x = r.size[1], y = r.size[2], relative = false, window = w }))
			try(hl.dsp.window.center({ window = w }))
			return
		end
	end
end)

hl.on("window.close", function(w)
	if w then floated[w.address] = nil end
end)
