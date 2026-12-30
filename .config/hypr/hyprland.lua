-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/

--###############
--## MONITORS ###
--###############

-- See https://wiki.hypr.land/Configuring/Monitors/
local monitor_left_desc = "Dell Inc. DELL U2724DE 1DMQD34"
local monitor_right_desc = "Dell Inc. DELL U2724DE 7583G34"
local monitor_left = "desc:" .. monitor_left_desc
local monitor_right = "desc:" .. monitor_right_desc

hl.monitor({
	output = monitor_left,
	mode = "2560x1440",
	position = "0x0",
	scale = "1",
})

hl.monitor({
	output = monitor_right,
	mode = "2560x1440",
	position = "2560x0",
	scale = "1",
})

hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})

--############################
--## ENVIRONMENT VARIABLES ###
--############################

-- See https://wiki.hypr.land/Configuring/Environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("HYPRCURSOR_THEME", "Adwaita")

-- Hyprland starts without the login shell's PATH. The check stops a config reload from adding the
-- directory again.
local local_bin = os.getenv("HOME") .. "/.local/bin"
local path = os.getenv("PATH") or ""
if not (":" .. path .. ":"):find(":" .. local_bin .. ":", 1, true) then
	hl.env("PATH", local_bin .. ":" .. path)
end

--##################
--## PERMISSIONS ###
--##################

-- See https://wiki.hypr.land/Configuring/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

--####################
--## LOOK AND FEEL ###
--####################

-- Refer to https://wiki.hypr.land/Configuring/Variables/
-- https://wiki.hypr.land/Configuring/Variables/#general

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.animation({
	leaf = "global",
	enabled = true,
	speed = 10,
	bezier = "default",
})
hl.animation({
	leaf = "border",
	enabled = true,
	speed = 5.39,
	bezier = "easeOutQuint",
})
hl.animation({
	leaf = "windows",
	enabled = true,
	speed = 4.79,
	bezier = "easeOutQuint",
})
hl.animation({
	leaf = "windowsIn",
	enabled = true,
	speed = 4.1,
	bezier = "easeOutQuint",
	style = "popin 87%",
})
hl.animation({
	leaf = "windowsOut",
	enabled = true,
	speed = 1.49,
	bezier = "linear",
	style = "popin 87%",
})
hl.animation({
	leaf = "fadeIn",
	enabled = true,
	speed = 1.73,
	bezier = "almostLinear",
})
hl.animation({
	leaf = "fadeOut",
	enabled = true,
	speed = 1.46,
	bezier = "almostLinear",
})
hl.animation({
	leaf = "fade",
	enabled = true,
	speed = 3.03,
	bezier = "quick",
})
hl.animation({
	leaf = "layers",
	enabled = true,
	speed = 3.81,
	bezier = "easeOutQuint",
})
hl.animation({
	leaf = "layersIn",
	enabled = true,
	speed = 4,
	bezier = "easeOutQuint",
	style = "fade",
})
hl.animation({
	leaf = "layersOut",
	enabled = true,
	speed = 1.5,
	bezier = "linear",
	style = "fade",
})
hl.animation({
	leaf = "fadeLayersIn",
	enabled = true,
	speed = 1.79,
	bezier = "almostLinear",
})
hl.animation({
	leaf = "fadeLayersOut",
	enabled = true,
	speed = 1.39,
	bezier = "almostLinear",
})
hl.animation({
	leaf = "workspaces",
	enabled = true,
	speed = 1.94,
	bezier = "almostLinear",
	style = "fade",
})
hl.animation({
	leaf = "workspacesIn",
	enabled = true,
	speed = 1.21,
	bezier = "almostLinear",
	style = "fade",
})
hl.animation({
	leaf = "workspacesOut",
	enabled = true,
	speed = 1.94,
	bezier = "almostLinear",
	style = "fade",
})
hl.animation({
	leaf = "zoomFactor",
	enabled = true,
	speed = 7,
	bezier = "quick",
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

--###################
--## WORKSPACES #####
--###################

-- Bind Workspaces 1-10 to Left Monitor
for i = 1, 10 do
	hl.workspace_rule({ workspace = tostring(i), monitor = monitor_left, persistent = true, default = (i == 1) })
end

-- Bind Workspaces 11-20 to Right Monitor
for i = 1, 10 do
	hl.workspace_rule({ workspace = tostring(i + 10), monitor = monitor_right, persistent = true, default = (i == 1) })
end

-- F12 opens the special:dropdown workspace. Start the dropdown kitty when the workspace opens empty.
hl.on("workspace.created", function(workspace)
	if workspace.name == "special:dropdown" and workspace.is_empty then
		hl.exec_cmd('kitty --class=kitty-dropdown --config="$HOME/.config/kitty/kitty-dropdown.conf" zsh -c "tmuxs dropdown"')
	end
end)

--###################
--## KEY BINDINGS ###
--###################

-- MAIN
-- {
hl.bind("SUPER + CONTROL + Q", hl.dsp.exec_cmd("wlogout"))
hl.bind("SUPER + CONTROL + L", hl.dsp.exec_cmd("loginctl lock-session")) -- hypridle's lock_cmd starts hyprlock (guarded)
hl.bind("Print", hl.dsp.exec_cmd("flameshot gui"))
hl.bind("SUPER + R", hl.dsp.exec_cmd("rofi -show run"))
hl.bind(
	"SUPER + V",
	-- Shift+Delete is rofi's kb-delete-entry by default: unbind it, so the script gets the key.
	hl.dsp.exec_cmd(
		"rofi -modi clipboard:~/.config/rofi/modules/cliphist-img -show clipboard -show-icons"
			.. " -kb-delete-entry '' -kb-custom-1 Shift+Delete -kb-custom-2 Control+Shift+Delete"
	)
)
-- }

-- WINDOWS
-- {
hl.bind("SUPER + Escape", hl.dsp.window.close())
hl.bind("SUPER + P", hl.dsp.window.pseudo())
hl.bind("SUPER + M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind("SUPER + Space", hl.dsp.window.float({ action = "toggle" }))

hl.bind("SUPER + H", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + L", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + K", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + J", hl.dsp.focus({ direction = "down" }))

hl.bind("SUPER + Tab", hl.dsp.exec_cmd("rofi -show window"))
hl.bind("ALT_L + Tab", hl.dsp.window.cycle_next({ next = true }))
hl.bind("ALT_L + Tab", hl.dsp.window.bring_to_top())

hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
-- }

-- WORKSPACES
-- {
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind("SUPER + bracketright", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + bracketleft", hl.dsp.focus({ workspace = "e-1" }))

for i = 1, 10 do
	local key = tostring(i)
	if key == "10" then
		key = "0"
	end

	hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = "m~" .. i }))
	hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = "m~" .. i, follow = true }))
end

hl.bind("SUPER + backslash", hl.dsp.focus({ workspace = "previous_per_monitor" }))
hl.bind("SUPER + SHIFT + H", hl.dsp.window.move({ monitor = "l", follow = true }))
hl.bind("SUPER + SHIFT + L", hl.dsp.window.move({ monitor = "r", follow = true }))

--hl.bind("F12", hl.dsp.exec_cmd("kitten quick-access-terminal tmuxs dropdown"))
hl.bind("F12", hl.dsp.workspace.toggle_special("dropdown"))
-- }

-- SPECIAL
-- {
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("swayosd-client --output-volume raise"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("swayosd-client --output-volume lower"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"),
	{ locked = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),
	{ locked = true }
)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("swayosd-client --playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("swayosd-client --playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("swayosd-client --playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("swayosd-client --playerctl prev"), { locked = true })

hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("hyprctl hyprsunset gamma -10"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("hyprctl hyprsunset gamma +10"), { locked = true, repeating = true })
-- }

--###################
--## WINDOW RULES ###
--###################

hl.window_rule({
	name = "suppress-maximize-events",
	match = {
		class = ".*",
	},
	-- Ignore maximize requests from all apps. You'll probably like this.
	suppress_event = "maximize",
})

hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	-- Fix some dragging issues with XWayland
	no_focus = true,
})

hl.window_rule({
	name = "float-hyprland-run-qalculate",
	match = {
		class = "(hyprland-run|qalculate-gtk)",
	},
	float = true,
})

local dropdown = { x = 3, y = 35, height = 0.6 }

hl.window_rule({
	name = "kitty-dropdown",
	match = {
		class = "kitty-dropdown",
	},
	workspace = "special:dropdown silent",
	move = { tostring(dropdown.x), tostring(dropdown.y) },
	size = { "monitor_w - " .. 2 * dropdown.x, "monitor_h * " .. dropdown.height },
	float = true,
})

-- Hyprland applies the rule above only when the window opens. While no monitor is connected, it
-- moves the window to a 1920 px wide fallback output, and the window comes back at a wrong position.
local function place_dropdown()
	for _, window in ipairs(hl.get_windows({ class = "kitty-dropdown" })) do
		local monitor = window.monitor
		if monitor then
			local width = monitor.width - 2 * dropdown.x
			local height = monitor.height * dropdown.height
			hl.dispatch(hl.dsp.window.resize({ x = width, y = height, window = window }))
			hl.dispatch(hl.dsp.window.move({ x = monitor.x + dropdown.x, y = monitor.y + dropdown.y, window = window }))
		end
	end
end
hl.on("workspace.special_active", place_dropdown)
hl.on("monitor.added", place_dropdown)

-- A click on the CPU or memory module of waybar opens this btop window under the right end of
-- the bar.
hl.window_rule({
	name = "cpu-monitor",
	match = {
		class = "cpu-monitor",
	},
	float = true,
	size = { "1000", "700" },
	move = { "monitor_w - 1003", "35" },
})

-- An app started from the dropdown terminal opens on the dropdown workspace. Move it to the regular
-- workspace of its monitor and hide the dropdown, so the app is visible.
hl.on("window.open", function(window)
	local on_dropdown = window.workspace and window.workspace.name == "special:dropdown"
	if not on_dropdown or window.class == "kitty-dropdown" then
		return
	end
	local workspace = hl.get_active_workspace(window.monitor)
	hl.dispatch(hl.dsp.window.move({ workspace = workspace.id, window = window }))
	hl.dispatch(hl.dsp.workspace.toggle_special("dropdown"))
	hl.dispatch(hl.dsp.focus({ window = window }))
end)

hl.config({
	general = {
		gaps_in = 3,
		gaps_out = 3,
		border_size = 1,
		-- https://wiki.hypr.land/Configuring/Variables/#variable-types for info about colors
		col = {
			-- The border colors of the AwesomeWM theme in ~/.config/awesome/theme.lua.
			active_border = "rgb(0099cc)",
			inactive_border = "rgb(252525)",
		},
		-- Set to true enable resizing windows by clicking and dragging on borders and gaps
		resize_on_border = false,
		-- Please see https://wiki.hypr.land/Configuring/Tearing/ before you turn this on
		allow_tearing = false,
		layout = "dwindle",
	},
	-- https://wiki.hypr.land/Configuring/Variables/#decoration
	decoration = {
		rounding = 10,
		rounding_power = 2,
		-- Change transparency of focused and unfocused windows
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
			color = "rgba(1a1a1aee)",
		},
		-- https://wiki.hypr.land/Configuring/Variables/#blur
		blur = {
			enabled = true,
			size = 3,
			passes = 1,
			vibrancy = 0.1696,
		},
	},
	-- https://wiki.hypr.land/Configuring/Variables/#animations
	animations = {
		enabled = true,
	},
	-- See https://wiki.hypr.land/Configuring/Dwindle-Layout/ for more
	dwindle = {
		preserve_split = true, -- You probably want this
	},
	-- See https://wiki.hypr.land/Configuring/Master-Layout/ for more
	master = {
		new_status = "master",
	},
	-- https://wiki.hypr.land/Configuring/Variables/#misc
	misc = {
		force_default_wallpaper = 0, -- Set to 0 or 1 to disable the anime mascot wallpapers
		disable_hyprland_logo = true, -- If true disables the random hyprland logo / anime girl background. :(
		key_press_enables_dpms = true, -- wake the screens on any key press while DPMS is off
		mouse_move_enables_dpms = true, -- wake the screens on mouse movement while DPMS is off
		-- Let a restarted hyprlock take over the lock after a crash, e.g. from a TTY:
		-- hyprctl --instance 0 dispatch 'hl.dsp.exec_cmd("hyprlock")'
		allow_session_lock_restore = true,
	},
	--############
	--## INPUT ###
	--############
	-- https://wiki.hypr.land/Configuring/Variables/#input
	input = {
		kb_layout = "us,hu",
		kb_variant = "",
		kb_model = "",
		kb_options = "grp:rctrl_rshift_toggle,grp:switch,grp_led:scroll,terminate:ctrl_alt_bksp",
		kb_rules = "",
		repeat_rate = 40,
		repeat_delay = 200,
		numlock_by_default = true,
		follow_mouse = 1,
		sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.
		touchpad = {
			natural_scroll = false,
		},
	},
})

--##############
--## PLUGINS ###
--##############

--package.path = package.path .. ";./?.lua;./?/init.lua"

--################
--## AUTOSTART ###
--################

hl.on("hyprland.start", function()
	hl.exec_cmd("hypridle")
	hl.exec_cmd("hyprpaper")
	hl.exec_cmd("hyprsunset")
	-- No hyprpm plugins are installed.
	-- hl.exec_cmd("hyprpm reload -n")
	hl.exec_cmd("systemctl --user start hyprpolkitagent")
	-- Restart waybar after each exit (a crash, e.g. when the monitors switch to the laptop,
	-- or a manual "pkill waybar"). The loop stops when Hyprland is gone (its socket is removed),
	-- so after logout it does not run waybar again and again.
	-- (exec_cmd already runs the command with /bin/sh -c.)
	hl.exec_cmd([[while [ -S "$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket.sock" ]; do waybar; sleep 1; done]])
	hl.exec_cmd("dunst")
	hl.exec_cmd("swayosd-server")
	hl.exec_cmd("udiskie")
	hl.exec_cmd("flameshot")
	hl.exec_cmd("tresorit --hidden")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
