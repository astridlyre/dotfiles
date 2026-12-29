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
	"systemctl --user start hyprpolkitagent",
	"waybar",
	"hyprctl setcursor catppuccin-latte-dark-cursors 28",
	"hypridle",
	"voxtype daemon",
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
	-- Same as Adwaita, in every app: spacing 3, 6, 12, 18 or 24px; corners 15px, and 9px inside
	general = {
		gaps_in          = 3, -- on each side of a window, so 6px between two
		gaps_out         = 6,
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

-- Only movement that shows where something went: tiled windows gliding to their new
-- place, and pop-ups fading in and out. Speed is in tenths of a second.
local animations = true                                                        -- false turns them all off

hl.curve("settle", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } }) -- fast, then gentle
hl.animation({ leaf = "global", enabled = false })
hl.animation({ leaf = "windowsMove", enabled = animations, speed = 1.25, bezier = "settle" })
hl.animation({ leaf = "specialWorkspaceIn", enabled = animations, speed = 1.25, bezier = "settle", style = "fade" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = animations, speed = 0.5, bezier = "settle", style = "fade" })

-- Tiled windows stay flat
hl.window_rule({ name = "flat-tiles", match = { float = false }, no_shadow = true })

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
local shot    = "~/.config/hypr/scripts/shot.sh"

-- Key, description for the list on SUPER+/ (scripts/keys.sh), action
each({
	{ mainMod .. " + Return",        "Terminal",                              hl.dsp.exec_cmd(terminal) },
	{ mainMod .. " + Q",             "Close window",                          hl.dsp.window.close() },
	{ mainMod .. " + T",             "Float or tile window",                  hl.dsp.window.float({ action = "toggle" }) },
	{ mainMod .. " + SHIFT + T",     "Split side by side or stacked",         hl.dsp.layout("togglesplit") },
	{ mainMod .. " + R",             "Run a command",                         hl.dsp.exec_cmd(menu) },
	{ mainMod .. " + N",             "Network",                               hl.dsp.exec_cmd("pkill -x rofi; while pgrep -x rofi >/dev/null; do sleep 0.02; done; networkmanager_dmenu") },
	{ mainMod .. " + E",             "Files",                                 hl.dsp.exec_cmd(file_manager) },
	{ mainMod .. " + Backspace",     "Lock screen",                           hl.dsp.exec_cmd("loginctl lock-session") },

	{ mainMod .. " + Tab",           "Find a window",                         hl.dsp.exec_cmd("rofi-only -i -show window") },
	{ mainMod .. " + D",             "Open an app",                           hl.dsp.exec_cmd("rofi-only -i -show drun -modi drun,filebrowser,run,window") },

	{ mainMod .. " + SHIFT + X",     "Log out",                               hl.dsp.exec_cmd([[command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()']]) },

	{ mainMod .. " + comma",         "Notification: dismiss",                 hl.dsp.exec_cmd("dunstctl close") },
	{ mainMod .. " + SHIFT + comma", "Notification: dismiss all",             hl.dsp.exec_cmd("dunstctl close-all") },
	{ mainMod .. " + period",        "Notification: bring back the last one", hl.dsp.exec_cmd("dunstctl history-pop") },

	{ "Print",                       "Screenshot: monitor",                   hl.dsp.exec_cmd(shot .. " screen") },
	{ mainMod .. " + P",             "Screenshot: area or window",            hl.dsp.exec_cmd(shot .. " area") },
	{ mainMod .. " + SHIFT + P",     "Screenshot: area, copy without saving", hl.dsp.exec_cmd(shot .. " copy") },
	{ mainMod .. " + CTRL + P",      "Screenshot: copy the text in an area",  hl.dsp.exec_cmd(shot .. " text") },

	{ mainMod .. " + space",         "Dictate: start, or stop and type",      hl.dsp.exec_cmd("voxtype record toggle") },
	{ mainMod .. " + SHIFT + space", "Dictate: throw away",                   hl.dsp.exec_cmd("voxtype record cancel") },

	{ mainMod .. " + C",             "New login, saved to Bitwarden",         hl.dsp.exec_cmd("~/.config/hypr/scripts/new-login.sh") },
	{ mainMod .. " + SHIFT + C",     "Block or unblock an email alias",       hl.dsp.exec_cmd("~/.config/hypr/scripts/aliases.sh") },

	{ mainMod .. " + slash",         "This list",                             hl.dsp.exec_cmd("~/.config/hypr/scripts/keys.sh") },
}, function(bind)
	hl.bind(bind[1], bind[3], { description = bind[2] })
end)

-- Mouse and media keys
each({
	{ mainMod .. " + mouse_down",        hl.dsp.focus({ workspace = "e+1" }) },
	{ mainMod .. " + mouse_up",          hl.dsp.focus({ workspace = "e-1" }) },

	{ mainMod .. " + SHIFT + mouse:272", hl.dsp.window.drag(),                       { mouse = true } },
	{ mainMod .. " + SHIFT + mouse:273", hl.dsp.window.resize(),                     { mouse = true } },

	{ "XF86MonBrightnessUp",             hl.dsp.exec_cmd(osd .. " brightness up"),   { locked = true, repeating = true } },
	{ "XF86MonBrightnessDown",           hl.dsp.exec_cmd(osd .. " brightness down"), { locked = true, repeating = true } },
	{ "XF86AudioRaiseVolume",            hl.dsp.exec_cmd(osd .. " volume up"),       { locked = true, repeating = true } },
	{ "XF86AudioLowerVolume",            hl.dsp.exec_cmd(osd .. " volume down"),     { locked = true, repeating = true } },
	{ "XF86AudioMute",                   hl.dsp.exec_cmd(osd .. " volume mute"),     { locked = true } },
	{ "XF86AudioNext",                   hl.dsp.exec_cmd("playerctl next"),          { locked = true } },
	{ "XF86AudioPause",                  hl.dsp.exec_cmd("playerctl play-pause"),    { locked = true } },
	{ "XF86AudioPlay",                   hl.dsp.exec_cmd("playerctl play-pause"),    { locked = true } },
	{ "XF86AudioPrev",                   hl.dsp.exec_cmd("playerctl previous"),      { locked = true } },
}, function(bind)
	hl.bind(bind[1], bind[2], bind[3])
end)

each({
	{ key = "h", direction = "left",  resize = { x = -64, y = 0, relative = true } },
	{ key = "l", direction = "right", resize = { x = 64, y = 0, relative = true } },
	{ key = "k", direction = "up",    resize = { x = 0, y = -64, relative = true } },
	{ key = "j", direction = "down",  resize = { x = 0, y = 64, relative = true } },
}, function(d)
	-- Only the first of each group gets a line in the list, standing for all four
	local function group(text) return { description = d.key == "h" and "h j k l :: " .. text or nil } end
	hl.bind(mainMod .. " + " .. d.key, hl.dsp.focus({ direction = d.direction }), group("Focus a window"))
	hl.bind(mainMod .. " + SHIFT + " .. d.key, hl.dsp.window.swap({ direction = d.direction }), group("Swap windows"))
	hl.bind(mainMod .. " + CTRL + " .. d.key, hl.dsp.window.resize(d.resize), group("Resize window"))
end)

each({ 1, 2, 3, 4, 5, 6 }, function(i)
	local ws = tostring(i)
	local function group(text) return { description = i == 1 and "1-6 :: " .. text or nil } end
	hl.bind(mainMod .. " + " .. ws, hl.dsp.focus({ workspace = ws }), group("Go to workspace"))
	hl.bind(mainMod .. " + SHIFT + " .. ws, hl.dsp.window.move({ workspace = ws, follow = false }),
		group("Move window to workspace"))
end)

hl.bind(mainMod .. " + 0", hl.dsp.focus({ workspace = "name:external" }),
	{ description = "Go to the external monitor's workspace" })
hl.bind(mainMod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = "name:external" }),
	{ description = "Move window to the external monitor" })

---------------------------
---- FLOATING SIZES ----
---------------------------
-- Every pop-up and dialog has one of these, as fractions of the monitor

local sizes = {
	small    = { w = 0.35, h = 0.4 },
	medium   = { w = 0.5, h = 0.6 },
	terminal = { w = 0.6, h = 0.6 },
	large    = { w = 0.85, h = 0.85 },
}

-- The same, as a window rule wants it
local function rule_size(s) return ("(monitor_w*%s) (monitor_h*%s)"):format(s.w, s.h) end

-------------------------
---- POP-UP APPS ----
-------------------------
-- Each app has its own special workspace. Its key starts the app if it isn't
-- running, and otherwise shows or hides it. Quitting the app closes the pop-up.

local popups = {
	{ key = "grave",     name = "term",      desc = "Scratch terminal", cmd = "",                                size = sizes.terminal },
	{ key = "A",         name = "mail",      desc = "Mail",             cmd = "aerc",                            size = sizes.large },
	{ key = "V",         name = "audio",     desc = "Audio",            cmd = "wiremix",                         size = sizes.medium },
	{ key = "U",         name = "bluetooth", desc = "Bluetooth",        cmd = "bluetui",                         size = sizes.medium },
	{ key = "O",         name = "tasks",     desc = "Tasks",            cmd = "~/.config/hypr/scripts/tasks.sh", size = sizes.medium },
	{ key = "W",         name = "hours",     desc = "Logged hours",     cmd = "~/.config/hypr/scripts/hours.sh", size = sizes.medium },
	{ key = "G",         name = "system",    desc = "System monitor",   cmd = "btop",                            size = sizes.large },
	{ key = "SHIFT + N", name = "vpn",       desc = "VPN",              cmd = "vpn menu",                        size = sizes.small },
}

local popup_of = {} -- special workspace name -> pop-up

local function popup_window(p)
	for _, w in ipairs(hl.get_windows()) do
		-- A window that was just closed can still be listed, but isn't mapped any more
		if w.class == p.app_id and w.mapped then return w end
	end
end

local function is_open(p)
	local open = hl.get_active_special_workspace()
	return open ~= nil and open.name == p.workspace
end

-- Start the app, unless it is already on its way
local function start(p)
	if p.starting then return end
	p.starting = true
	hl.exec_cmd(terminal .. " --app-id=" .. p.app_id .. " " .. p.cmd)
	hl.timer(function() p.starting = false end, { timeout = 3000, type = "oneshot" })
end

-- Width and height of a monitor as you see it: scaled, and turned if it is rotated
local function visible_size(m)
	local w, h = m.width / m.scale, m.height / m.scale
	if m.transform % 2 == 1 then return math.min(w, h), math.max(w, h) end
	return w, h
end

-- Give a pop-up the right size for the monitor it is on
local function fit(p)
	local win = popup_window(p)
	if not win or not win.monitor then return end
	local w, h = visible_size(win.monitor)
	hl.dispatch(hl.dsp.window.resize({
		x = math.floor(w * p.size.w),
		y = math.floor(h * p.size.h),
		relative = false,
		window =
			win
	}))
	hl.dispatch(hl.dsp.window.center({ window = win }))
end

local function toggle(p)
	local win = popup_window(p)
	if not win then
		-- The window opens its workspace by itself (window rule below)
		start(p)
		return
	end
	if win.workspace and win.workspace.name ~= p.workspace then
		-- It was moved to a normal workspace: fetch it back, and show it here
		p.monitor = nil
		hl.dispatch(hl.dsp.window.move({ window = win, workspace = p.workspace, follow = false }))
		if is_open(p) then return end
	end
	hl.dispatch(hl.dsp.workspace.toggle_special(p.name))
end

each(popups, function(p)
	p.app_id              = "popup-" .. p.name
	p.workspace           = "special:" .. p.name
	popup_of[p.workspace] = p

	hl.bind(mainMod .. " + " .. p.key, function() toggle(p) end, { description = "Pop-up: " .. p.desc })
	hl.window_rule({
		name      = p.app_id,
		match     = { class = "^(" .. p.app_id .. ")$" },
		workspace = p.workspace,
		center    = true,
		float     = true,
		size      = rule_size(p.size),
	})
end)

-- Opened in another way, such as from waybar or at login, while the app isn't running
hl.on("workspace.created", function(ws)
	local p = ws and popup_of[ws.name]
	if p and ws.is_empty and not popup_window(p) then start(p) end
end)

hl.on("window.open", function(w)
	local p = w and w.class and popup_of["special:" .. w.class:gsub("^popup%-", "")]
	if not p or w.class ~= p.app_id then return end
	p.starting = false
	hl.timer(function()
		if popup_window(p) and not is_open(p) then hl.dispatch(hl.dsp.workspace.toggle_special(p.name)) end
	end, { timeout = 50, type = "oneshot" })
end)

hl.on("hyprland.start", function()
	hl.exec_cmd("sleep 1; ~/.config/hypr/scripts/mail-start.sh")
end)

-- Refit a pop-up when it shows up on another monitor than last time. On the same
-- monitor it is left alone, so that a size you set by hand stays.
hl.on("workspace.special_active", function(ws, monitor)
	local p = ws and popup_of[ws.name]
	if not p or not monitor or p.monitor == monitor.name then return end
	p.monitor = monitor.name
	hl.timer(function() fit(p) end, { timeout = 10, type = "oneshot" }) -- once it has moved
end)

-------------------------
---- JUMP TO APPS ----
-------------------------
-- Go to an app's window, or start the app if it has none. When already there, go to
-- its next window.

local function plain(text) return ((text or ""):lower():gsub("[^%w]", "")) end

-- Windows of an app, last used first. "Firefox Developer Edition" and "firefox" both
-- match the class firefox-developer-edition.
local function windows_of(app)
	local name, found = plain(app), {}
	if #name < 3 then return found end
	for _, w in ipairs(hl.get_windows()) do
		local class = plain(w.class)
		if #class >= 3 and (class:find(name, 1, true) or name:find(class, 1, true)) then
			found[#found + 1] = w
		end
	end
	table.sort(found, function(a, b) return a.focus_history_id < b.focus_history_id end)
	return found
end

local function go_to(w)
	-- An open pop-up would stay in front of the window
	local open = hl.get_active_special_workspace()
	if open and not (w.workspace and w.workspace.name == open.name) then
		hl.dispatch(hl.dsp.workspace.toggle_special((open.name:gsub("^special:", ""))))
	end
	hl.dispatch(hl.dsp.focus({ window = w }))
end

local function jump(app, cmd)
	local windows, active = windows_of(app), hl.get_active_window()
	if #windows == 0 then
		hl.exec_cmd(cmd)
	elseif active and active.address == windows[1].address then
		go_to(windows[#windows]) -- the one used longest ago, so this goes through all of them
	else
		go_to(windows[1])
	end
end

-- Run the notification's action, which makes Firefox switch to the tab, and go to the
-- window that asks for attention because of it. If none does, or the notification is
-- gone, go to the app that sent the last one (dunst/remember-app.sh).
local waiting = false

hl.on("window.urgent", function(w)
	if not waiting or not w then return end
	waiting = false
	go_to(w)
end)

local function last_notifier()
	local file = io.open(os.getenv("XDG_RUNTIME_DIR") .. "/last-notifier")
	if not file then return "" end
	local app = file:read("l")
	file:close()
	return app or ""
end

local function jump_to_notification()
	waiting = true
	hl.exec_cmd("dunstctl action")
	hl.timer(function()
		if not waiting then return end
		waiting = false
		local app = last_notifier()
		if app == "aerc" then
			local open = hl.get_active_special_workspace()
			if not (open and open.name == "special:mail") then toggle(popup_of["special:mail"]) end
		elseif windows_of(app)[1] then
			go_to(windows_of(app)[1])
		end
	end, { timeout = 700, type = "oneshot" })
end

each({
	{ mainMod .. " + B",         "Browser (again: next window)", function() jump("firefox", browser) end },
	{ mainMod .. " + SHIFT + B", "New browser window",           hl.dsp.exec_cmd(browser .. " --new-window") },
	{ mainMod .. " + I",         "Signal",                       function() jump("signal", "signal-desktop") end },
	{ mainMod .. " + M", "Beekeeper Studio (databases)", function()
		jump("beekeeper",
			"beekeeper-studio --enable-features=WaylandWindowDecorations --ozone-platform=wayland")
	end },
	{ mainMod .. " + S", "sqlit (databases)", function()
		-- The full path, to get the script in .bin and not /usr/bin/sqlit
		jump("sqlit", terminal .. " --app-id=sqlit ~/.local/bin/sqlit")
	end },
	{ mainMod .. " + SHIFT + period", "Notification: go to it", jump_to_notification },
}, function(bind)
	hl.bind(bind[1], bind[3], { description = bind[2] })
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
		size = rule_size(sizes.small),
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
		size = rule_size(sizes.medium),
	},
	{
		-- Opened by networkmanager_dmenu ("Edit connections" and "show password")
		name = "float-nmtui",
		match = { class = "^(nmtui)$" },
		center = true,
		float = true,
		size = rule_size(sizes.medium),
	},
	{
		-- yazi as the file picker (xdg-desktop-portal-termfilechooser)
		name = "float-filepicker",
		match = { class = "^(filepicker)$" },
		center = true,
		float = true,
		size = rule_size(sizes.terminal),
	},
	{
		name = "float-satty",
		match = { class = "^(com.gabm.satty)$" },
		center = true,
		float = true,
		size = rule_size(sizes.large),
	},
	{
		-- Terminal output in Neovim (foot/scrollback.sh)
		name = "float-scrollback",
		match = { class = "^(scrollback)$" },
		center = true,
		float = true,
		size = rule_size(sizes.large),
	},
	{
		name = "open-image-float",
		match = { title = "^(Open Image).*" },
		center = true,
		float = true,
		size = rule_size(sizes.medium),
	},
	{
		name = "export-image-float",
		match = { title = "^(Export Image).*" },
		center = true,
		float = true,
		size = rule_size(sizes.medium),
	},
	{
		name = "open-file-float",
		match = { title = "^(Open File).*" },
		center = true,
		float = true,
		size = rule_size(sizes.medium),
	},
	{
		name = "file-upload-float",
		match = { title = "^(File Upload).*" },
		center = true,
		float = true,
		size = rule_size(sizes.medium),
	},
	{
		name = "extension-popup-float",
		match = { title = "^(Extension).*" },
		center = true,
		float = true,
		size = rule_size(sizes.small),
	},
	{
		name = "library-popup-float",
		match = { title = "^(Library).*" },
		center = true,
		float = true,
		size = rule_size(sizes.medium),
	},
	{
		-- Ardour draws right up to the corners, with its own old GTK2 running under XWayland.
		-- The class covers its dialogs and menus as well.
		name = "square-ardour",
		match = { class = "^([Aa]rdour.*)$" },
		rounding = 0,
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
