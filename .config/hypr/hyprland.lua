hl.monitor({ output = "DP-2",  mode = "1920x1080@144", position = "0x0", scale = 1 })
--hl.monitor({ output = "eDP-1",  mode = "1920x1080@144", position = "0x1080", scale = 1 })
hl.monitor({ output = "eDP-1", disabled = true })



hl.on("hyprland.start", function()
    start_dbus()
    hl.exec_cmd("hyprctl plugin load /home/pavel/Projects/hyprland-plugins/overview/build/liboverview.so")
    hl.exec_cmd("hyprctl plugin load /home/pavel/.config/hypr/scrollbar_fix/libscrollbar_fix.so")
    hl.exec_cmd("hyprctl plugin load /home/pavel/.config/hypr/disabled-output-cleanup/libdisabled-output-cleanup.so")
    hl.exec_cmd("hyprctl plugin load /home/pavel/Projects/hyprland-plugins/scanout/build/libscanout.so")
    hl.exec_cmd("audio-default.sh")
    hl.exec_cmd("clip-bridge")
    hl.exec_cmd("wlr-randr --output eDP-1 --on && sleep 5 && wlr-randr --output eDP-1 --off")
end)




hl.env("PATH", os.getenv("HOME") .. "/.local/bin:" .. os.getenv("PATH"))
hl.env("XCURSOR_SIZE",    "24")
hl.env("XCURSOR_THEME",   "LiOSV")
--hl.env("HYPRCURSOR_THEME", "Hackneyed Cursors")
--hl.env("HYPRCURSOR_SIZE", "24")

hl.env("XDG_CONFIG_HOME", os.getenv("HOME") .. "/.config")
hl.env("XDG_DATA_HOME", os.getenv("HOME") .. "/.local/share")
hl.env("XDG_CACHE_HOME", os.getenv("HOME") .. "/.cache")
hl.env("XDG_STATE_HOME", os.getenv("HOME") .. "/.local/state")
hl.env("EDITOR", "flow-open")
--hl.env("VISUAL", os.getenv("EDITOR"))
hl.env("VISUAL", "subl")
hl.env("TERMINAL", "kitty")
hl.env("BROWSER", "vivaldi")
hl.env("XCURSOR_SIZE", "24")

hl.env("ZDOTDIR", os.getenv("XDG_CONFIG_HOME") .. "/zsh")
hl.env("GTK2_RC_FILES", os.getenv("XDG_CONFIG_HOME") .. "/gtk-2.0/gtkrc")
hl.env("TERMINFO", os.getenv("XDG_DATA_HOME") .. "/terminfo")
hl.env("TERMINFO_DIRS", os.getenv("XDG_DATA_HOME") .. "/terminfo:/usr/share/terminfo")
hl.env("CODEX_HOME", os.getenv("XDG_CONFIG_HOME") .. "/codex")
hl.env("CARGO_HOME", os.getenv("XDG_DATA_HOME") .. "/cargo")
hl.env("NPM_CONFIG_USERCONFIG", os.getenv("XDG_CONFIG_HOME") .. "/npm/npmrc")
hl.env("WGETRC", os.getenv("XDG_CONFIG_HOME") .. "/wgetrc")

hl.env("NO_AT_BRIDGE", "1")
hl.env("LIBVIRT_DEFAULT_URI", "qemu:///system")

hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("NVD_BACKEND", "direct")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("MOZ_DISABLE_RDD_SANDBOX", "1")
hl.env("CUDA_DISABLE_PERF_BOOST", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("VIVALDI_FFMPEG_AUTO", "0")
hl.env("WEBKIT_DISABLE_DMABUF_RENDERER", "1")
hl.env("__GL_GSYNC_ALLOWED", "0")
hl.env("__GL_VRR_ALLOWED", "0")


hl.config({
    general = {
        gaps_in  = 0,
        gaps_out = 0,
        border_size = 0,
        resize_on_border = false,
        allow_tearing = true,
        layout = "dwindle",

        col = {
            active_border   = "0xff242424",
            inactive_border = "0xff242424",
        },
    },

    render = {
        direct_scanout = 1,
        --async_commit = true,
        cm_auto_hdr = 0,
        cm_enabled = false,
        --commit_timing_enabled
        expand_undersized_textures = true,
        icc_vcgt_enabled = false,
        keep_unmodified_copy = 0,
        new_render_scheduling = true,
        send_content_type = false,
        --use_fp16 = 0,
        --xp_mode = false
    },

    opengl = {
        nvidia_anti_flicker = false
    },

    xwayland = {
        enabled = false,
    },

    decoration = {
        rounding       = 0,
        border_part_of_window = true,

        active_opacity = 1.0,
        inactive_opacity = 1.0,
        fullscreen_opacity = 1.0,

       rounding_power = 4.0,
       --dim_inactive = true,
       --dim_modal = true,
       --dim_special = 0.2,
       --dim_strength = 0.2,
       --dim_around = 0.3,

        shadow = {
            enabled = false,
        },
        blur = {
            enabled = false,
        },
        motion_blur = {
            enabled = false,
        },
        wobble = {
            enabled = false,
        },
        glow = {
            enabled = false,
        }
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        force_split = 2,
        preserve_split = true,
        precise_mouse_move = true,
    },

    cursor = {
        no_hardware_cursors = 0,
        enable_hyprcursor = false,
        hotspot_padding = 1,
        zoom_disable_aa = true,
        --warp_on_change_workspace = 1,
        --no_break_fs_vrr = 0,
        --zoom_detached_camera = false,
        --zoom_rigid = true
    },

    misc = {
        --animate_manual_resizes = true,
        --animate_mouse_windowdragging = true,
        disable_autoreload = true,
        size_limits_tiled = true,
        --enable_swallow = true,
        --render_unfocused_fps = 1,
        force_default_wallpaper = 1,
        disable_hyprland_logo = true,
        background_color = 0xff171717,
        bell_sound = "none",
        initial_workspace_tracking = 0,
        disable_watchdog_warning = true,
        disable_splash_rendering = true,
        focus_on_activate        = true,
        middle_click_paste       = false,
    },

    ecosystem = {
        no_donation_nag = true,
        no_update_news = true,
    },

    group = {
        auto_group = true,
        insert_after_current = false,
        col = {
            border_active = "0xff242424",
            border_inactive = "0xff242424",
        },
        groupbar = {
            enabled = true,
            render_titles = true,
            height = 32,
            --font_family =
            font_size = 11,
            --font_weight_active =
            --font_weight_inactive =

            indicator_height = 0,
            indicator_gap = 0,
            gaps_in = 8,
            gaps_out = 2,
            keep_upper_gap = false,
            text_color = "0xffffffff",
            text_color_inactive = "0xff9a9a9a",
            col = {
                active = "0xff3c3c3c",
                inactive = "0xff242424",
            },
        },
    },

    input = {
        kb_layout = "us,se,ru",
        repeat_delay = 300,
        repeat_rate = 30,
        follow_mouse = 1,
        focus_on_close = 1,
        sensitivity = 0,
        accel_profile = "flat",
        --force_no_accel = true,
        --emulate_discrete_scroll = 0,
        --off_window_axis_events = 3,
        --resolve_binds_by_sym = false,

        --touchpad = {}
        touchdevice = {
            enabled = false,
        },
        --tablet = {
        --    enabled = false,
        --},
    },

    binds = {
        movefocus_cycles_groupfirst = true,
        scroll_event_delay = 0,
    },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { { 0.23, 1    }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear",         { type = "bezier", points = { { 0,    0    }, { 1,    1 } } })
hl.curve("almostLinear",   { type = "bezier", points = { { 0.5,  0.5  }, { 0.75, 1 } } })
hl.curve("quick",          { type = "bezier", points = { { 0.15, 0    }, { 0.1,  1 } } })
hl.curve("circle",         { type = "bezier", points = { { 0,    0.55 }, { 0.45, 1 } } })  -- wayfire "circle": sqrt(2x-x^2)
hl.curve("circle2",        { type = "bezier", points = { { 0,    0.3 }, { 0.35, 1 } } })

hl.animation({ leaf = "global",        enabled = true, speed = 2, bezier = "circle" })
hl.animation({ leaf = "border",        enabled = false })
hl.animation({ leaf = "windows",       enabled = true, speed = 2, bezier = "circle" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4, bezier = "circle", style = "popin 0%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 4, bezier = "circle", style = "popin 0%" })
hl.animation({ leaf = "windowsMove",   enabled = true, speed = 3, bezier = "circle" })
hl.animation({ leaf = "fadeIn",        enabled = false, speed = 4, bezier = "circle" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 4, bezier = "circle" })
hl.animation({ leaf = "fade",          enabled = false })
hl.animation({ leaf = "layers",        enabled = true, speed = 2, bezier = "circle", style = "popin 0%" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4, bezier = "circle", style = "popin 0%" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 4, bezier = "circle", style = "popin 0%" })
hl.animation({ leaf = "fadeLayersIn",  enabled = false, speed = 4, bezier = "circle" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 4, bezier = "circle" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 2, bezier = "circle" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 3.5, bezier = "circle" })


---------------------
---- KEYBINDINGS ----
---------------------


-- Terminal / core
hl.bind("SUPER + Q",           hl.dsp.window.close())
hl.bind("SUPER + F5",          hl.dsp.reload_config())

-- Move/resize windows with mouse
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind("SUPER + mouse_up", function()
    hl.config({ cursor = {
        zoom_factor = math.min(10, hl.get_config("cursor.zoom_factor") + 0.25),
    } })
end)

hl.bind("SUPER + mouse_down", function()
    hl.config({ cursor = {
        zoom_factor = math.max(1, hl.get_config("cursor.zoom_factor") - 0.25),
    } })
end)




local modifier_actions = {
    ["Super_L"]                 = function() hl.plugin.overview.toggle_all() end,
    ["Control_L"]               = "makoctl invoke && makoctl dismiss",
    ["Super_L+Shift_L+Alt_L"]   = "monstar",
    ["Super_L+Control_L+Alt_L"] = "subl",
    ["Super_L+Control_L"]       = "flow-open",
    ["Super_L+Shift_L"]         = "kitty.py -t zsh",
    ["Super_L+Alt_L"]           = "dashboard.sh --class float --session ~/.config/kitty/session.conf",
}

-- ESC: dismiss the top notification, otherwise pass the key to the application.
hl.bind("ESCAPE",                 function() return escape_notification() end)
-- Launchers
hl.bind("SUPER + Z",              function() lof_browser("browser_regular", "setsid -f vivaldi-snapshot", 2) end)
hl.bind("SUPER + SHIFT + Z",      function() lof_browser("browser_private", "setsid -f vivaldi-snapshot --incognito", 3) end)
hl.bind("SUPER + M",              function() lof("setsid -f mpv --player-operation-mode=pseudo-gui", ".*mpv$") end)
hl.bind("SUPER + A",              hl.dsp.exec_cmd("kitty.py yazi"))
hl.bind("SUPER + GRAVE",          hl.dsp.exec_cmd("kitty.py btm"))
hl.bind("SUPER + SHIFT + GRAVE",  hl.dsp.exec_cmd("kitty.py btop"))
hl.bind("SUPER + SPACE",          hl.dsp.exec_cmd("keyboard-layout-switcher.py"))
hl.bind("SUPER + L",              hl.dsp.exec_cmd("veila lock"))
hl.bind("SUPER + R",              hl.dsp.exec_cmd("gpu-screen-recorder-gtk"))
hl.bind("SUPER + C",              hl.dsp.exec_cmd("iriunwebcam"))
hl.bind("SUPER + D",              hl.dsp.exec_cmd("G_RESOURCE_OVERLAYS=/network/cycles/wdisplays/style.css=/home/pavel/.config/hypr/wdisplays.css wdisplays"))
hl.bind("SUPER + F4",             hl.dsp.exec_cmd("xdg-open https://wiki.hypr.land/configuring/core/config-options/"))
hl.bind("SUPER + F2",             hl.dsp.exec_cmd("flow-open ~/.config/hypr/hyprland.lua"))

-- Multimedia keys
hl.bind("XF86AudioRaiseVolume",   hl.dsp.exec_cmd("volume.sh up"),       { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",   hl.dsp.exec_cmd("volume.sh down"),     { locked = true, repeating = true })
hl.bind("XF86AudioMute",          hl.dsp.exec_cmd("volume.sh mute"),     { locked = true, repeating = true })
hl.bind("SUPER + Prior",          hl.dsp.exec_cmd("brightness.sh up"),   { repeating = true })
hl.bind("SUPER + Next",           hl.dsp.exec_cmd("brightness.sh down"), { repeating = true })

-- Terminal tabs in the main window
hl.bind("SUPER + U",              hl.dsp.exec_cmd("kitty.py -t yzf -u"))
hl.bind("SUPER + I",              hl.dsp.exec_cmd("kitty.py -t clipvault-images.sh"))
hl.bind("SUPER + K",              hl.dsp.exec_cmd("kitty.py -t nasc"))
hl.bind("SUPER + SHIFT + W",      hl.dsp.exec_cmd("kitty.py -t impala"))
hl.bind("SUPER + N",              hl.dsp.exec_cmd([[kitty.py -t vpn-shell nyaazf.sh 'naruto|-"kun.hu"|(varyg dual)']]))



hl.bind("SUPER + V",              hl.dsp.exec_cmd("clipvault-text.sh"))
hl.bind("SUPER + E",              hl.dsp.exec_cmd("emoji-picker.sh"))
hl.bind("SUPER + SHIFT + E",      hl.dsp.exec_cmd("nerdfont-picker.sh"))
hl.bind("SUPER + ALT + E",        hl.dsp.exec_cmd("unicode-picker.sh"))
hl.bind("SUPER + TAB",            hl.dsp.exec_cmd("rofi -show drun -show-icons"))
hl.bind("SUPER + W",              hl.dsp.exec_cmd("iwmenu --launcher rofi"))
hl.bind("SUPER + S",              hl.dsp.exec_cmd("alsa-switch"))
hl.bind("SUPER + SHIFT + Q",      hl.dsp.exec_cmd("power-menu.sh"))


-- Screenshot / capture
hl.bind("SUPER + SHIFT + S",      hl.dsp.exec_cmd("lumine-capture"))
hl.bind("SUPER + SHIFT + D",      hl.dsp.exec_cmd("way-magnitator -p -a --grid --offset --once --border-width 4 --zoom 10"))
hl.bind("SUPER + SHIFT + A",      hl.dsp.exec_cmd([[lumine-capture -t o -n | tesseract - stdout -l swe 2>/dev/null | wl-copy && notify-send -a osd -t 2000 "$(wl-paste)"]]))

-- Mic volume (repeatable, like wayfire's repeatable_binding_*)
hl.bind("SUPER + ALT + Prior",    hl.dsp.exec_cmd("mic-volume.sh up"),   { repeating = true })
hl.bind("SUPER + ALT + Next",     hl.dsp.exec_cmd("mic-volume.sh down"), { repeating = true })
hl.bind("SUPER + ALT + M",        hl.dsp.exec_cmd("mic-volume.sh mute"))


hl.bind("SUPER + ALT + CTRL + up",    function() rotate_dp2(2) end)
hl.bind("SUPER + ALT + CTRL + down",  function() rotate_dp2(0) end)
hl.bind("SUPER + ALT + CTRL + left",  function() rotate_dp2(3) end)
hl.bind("SUPER + ALT + CTRL + right", function() rotate_dp2(1) end)

-- simple-tile key_focus_* (wayfire used CTRL+SUPER; SUPER+ALT above is a hyprland-only extra)
hl.bind("SUPER + CTRL + up",          hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + CTRL + down",        hl.dsp.focus({ direction = "down" }))
hl.bind("SUPER + CTRL + left",        hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + CTRL + right",       hl.dsp.focus({ direction = "right" }))




--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- A fixed 3x3 grid
for i = 1, 9 do
    hl.workspace_rule({ workspace = tostring(i), persistent = true, monitor = "DP-2" })
end

hl.window_rule({ name = "main", match = { class = "^main$" },   workspace = "1" })
hl.window_rule({ name = "yazi", match = { class = "^yazi$" },   workspace = "7" })
hl.window_rule({ name = "btm",  match = { class = "^btm$" },    workspace = "9" })
hl.window_rule({ name = "btop", match = { class = "^btop$" },   workspace = "8" })
hl.window_rule({ name = "subl", match = { class = ".*subl.*" }, workspace = "4" })
hl.window_rule({ name = "bf4",  match = { class = "^steam_app_default$", title = "^Battlefield 4$" }, immediate = true, fullscreen = true })
hl.window_rule({ name = "flow", match = { class = ".*flow.*" }, workspace = "4" })
hl.window_rule({ name = "mpv",  match = { class = ".*mpv.*" },  workspace = "5" })
hl.window_rule({ name = "pwa-fake-fullscreen", match = { class = "^vivaldi-[a-p]{32}-.+$" }, fullscreen_state = "0 2" })
hl.window_rule({ name = "suppress-maximize-events",  match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "float-by-class",            match = { class = ".*(float|mousam|gpu_screen_recorder).*" }, float = true, rounding = 10, border_size = 2 })


hl.layer_rule({ name = "mako", match = { namespace = "^notifications$" }, animation = "slide" })
hl.layer_rule({ name = "no-animation", match = { namespace = "^(dulcepan|hyprpicker|omasnap|grabit|screenie|lumine-capture.*)$" }, no_anim = true })


hl.window_rule({ name = "float-small", match = { class = ".*float-small.*" }, float = true, move = "monitor_w*0.3 monitor_h*0.2", size = "monitor_w*0.4 monitor_h*0.6", rounding = 10, border_size = 2 })
hl.window_rule({ name = "float-half",  match = { class = ".*float-half.*" },  float = true, move = "monitor_w*0.25 monitor_h*0", size = "monitor_w*0.5 monitor_h*1", rounding = 10, border_size = 2 })
hl.window_rule({ name = "float-full",  match = { class = ".*float-full.*" },  float = true, move = "monitor_w*0 monitor_h*0", size = "monitor_w*1 monitor_h*1", rounding = 10, border_size = 2 })

hl.window_rule({
    name = "monstar-size",
    match = { class = "^dev\\.rockorager\\.monstar$" },
    tile = true,
    min_size = "1 1081",
})

--------------------
---- PLUGINS ----
--------------------
hl.config({ debug = { disable_logs = false } })

hl.bind("SUPER + O", function() hl.plugin.overview.toggle() end)
hl.bind("SUPER + SHIFT + O", function() hl.plugin.overview.toggle_all() end)
hl.config({ plugin = { overview = {
    rows = 3,
    columns = 3,
    border_size = 2,
    border_color = "#242424FF",
    --border_color = "#000000FF",
    duration = "230ms circle",
    skip_empty_workspaces = true,
    fullsize_rendering = false,
    grabbed_scale = 50,
    preview_border_color = 0xcc404080,
    preview_border_size = 3,
    preview_border_radius = 0,
    snapshot_switch = 0.6,
    scaled_target = true,
    overview_wait_timeout = 15,
    overview_focus_timeout = 50,
    switch_duration = "350ms circle",
    switch_wait_timeout = 1000,
    pool_buffers = 6,
} } })

hl.bind("SUPER + LEFT", function() hl.plugin.overview.move("left") end)
hl.bind("SUPER + RIGHT", function() hl.plugin.overview.move("right") end)
hl.bind("SUPER + UP", function() hl.plugin.overview.move("up") end)
hl.bind("SUPER + DOWN", function() hl.plugin.overview.move("down") end)

hl.bind("SUPER + SHIFT + LEFT", function() hl.plugin.overview.move_window("left") end)
hl.bind("SUPER + SHIFT + RIGHT", function() hl.plugin.overview.move_window("right") end)
hl.bind("SUPER + SHIFT + UP", function() hl.plugin.overview.move_window("up") end)
hl.bind("SUPER + SHIFT + DOWN", function() hl.plugin.overview.move_window("down") end)


if hl.plugin.scrollbar_fix then
    hl.plugin.scrollbar_fix.rule({
        app = "vivaldi-snapshot",
        scrollbar_width = 17,
        gap_top = 80,
        gap_bottom = 15,
        gaps_fullscreen = 15,
    })
end














function start_dbus()
    local ready_path = assert(os.getenv("XDG_RUNTIME_DIR"), "XDG_RUNTIME_DIR is not set")
        .. "/hyprland-dbus-" .. assert(os.getenv("HYPRLAND_INSTANCE_SIGNATURE")) .. ".ready"
    local quoted_path = "'" .. ready_path:gsub("'", "'\\''") .. "'"

    -- Child exit statuses are unreliable under Hyprland's SA_NOCLDWAIT.
    local setup = assert(io.popen("mkfifo -m 600 -- " .. quoted_path .. " && printf ready", "r"))
    local created = setup:read("*a")
    setup:close()
    assert(created == "ready", "Failed to create the D-Bus readiness pipe")

    -- exec replaces the shell; --nofork keeps D-Bus a child of Hyprland.
    hl.exec_cmd("exec env --default-signal dbus-daemon --session --nofork --syslog-only --print-address=3 3>" .. quoted_path)
    local ready = assert(io.open(ready_path, "r"))
    local address = ready:read("*l")
    ready:close()
    os.remove(ready_path)
    assert(address and address ~= "", "Failed to start the D-Bus session bus")

    hl.env("DBUS_SESSION_BUS_ADDRESS", address)
    os.execute("dbus-update-activation-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE DISPLAY XDG_RUNTIME_DIR XDG_SESSION_DESKTOP")
end

local pending_browser

-- Share tagging logic; serialize launches so regular/private requests cannot
-- claim the same new window. The browser command may start with setsid -f.
function lof_browser(tag, launch_command, workspace)
    local window = hl.get_window("tag:" .. tag)
    if window then
        hl.dispatch(hl.dsp.focus({ window = window }))
        return
    end

    if pending_browser then
        if pending_browser.tag ~= tag then
            pending_browser.next = { tag, launch_command, workspace }
        end
        return
    end

    workspace = tostring(workspace)
    local browser_command = launch_command:match("^%s*setsid%s+%-f%s+(.+)$") or launch_command
    local browser_class = assert(browser_command:match("^%s*(%S+)")):match("([^/]+)$"):lower()
    local before = {}
    for _, existing in ipairs(hl.get_windows()) do before[existing.address] = true end

    local request = { tag = tag }
    pending_browser = request
    local subscriptions
    local function finish(created)
        if pending_browser ~= request then return end
        for _, subscription in ipairs(subscriptions) do subscription:remove() end
        pending_browser = nil

        if created then
            hl.dispatch(hl.dsp.window.tag({ window = created, tag = "+" .. tag }))
            hl.dispatch(hl.dsp.window.move({ window = created, workspace = workspace, follow = true }))
        end
        if request.next then lof_browser(table.unpack(request.next)) end
    end
    local function adopt(created)
        if not created or not created.mapped or before[created.address]
            or not created.class:lower():find(browser_class, 1, true) then return end
        finish(created)
    end

    subscriptions = { hl.on("window.open", adopt), hl.on("window.class", adopt) }
    hl.timer(function() finish() end, { type = "oneshot", timeout = 6000 })
    hl.dispatch(hl.dsp.focus({ workspace = workspace }))
    hl.exec_cmd(launch_command, { workspace = workspace })
end

-- Native title regex: ^...$ for exact matching, .* for any characters.
function lof(launch_command, title)
    local window = hl.get_window("title:" .. title)
    if window then
        hl.dispatch(hl.dsp.focus({ window = window }))
        return
    end

    hl.exec_cmd(launch_command)
end


function rotate_dp2(transform)
    hl.dispatch(hl.dsp.force_renderer_reload())
    hl.monitor({ output = "DP-2", mode = "1920x1080@144", position = "0x0", scale = 1, transform = transform })
end

local MOD_KEYS = { "Super_L", "Control_L", "Control_R", "Shift_L", "Alt_L" }

-- Suppression belongs to one press/release cycle. A new press clears any mark
-- left behind when Hyprland shadowed the previous release callback.
local suppress_bare = {}

function mod_tap(self_key, pressed)
    if pressed then
        suppress_bare[self_key] = nil
        return
    end

    local down = { [self_key] = true }
    for _, k in ipairs(MOD_KEYS) do
        if k ~= self_key and hl.is_key_down(k) then down[k] = true end
    end

    local chord = {}
    for _, key in ipairs(MOD_KEYS) do
        if down[key] then chord[#chord + 1] = key end
    end

    if #chord > 1 then
        for _, key in ipairs(chord) do suppress_bare[key] = true end
    else
        -- Suppress the last key of a chord, regardless of how long it was held.
        local marked = suppress_bare[self_key]
        suppress_bare[self_key] = nil
        if marked then return end
    end

    local action = modifier_actions[table.concat(chord, "+")]
    if type(action) == "function" then
        action()
    elseif action then
        hl.exec_cmd(action)
    end
end

-- Empty `makoctl list` means no notification is showing. Returning pass_event
-- from the bind callback preserves native Escape handling in that case.
function escape_notification()
    local f = io.popen("makoctl list 2>/dev/null")
    local out = ""
    if f then
        out = f:read("*a") or ""
        f:close()
    end

    if out:match("%S") then
        hl.exec_cmd("makoctl dismiss")
        return { pass_event = false }
    end

    return { pass_event = true }
end

for _, k in ipairs(MOD_KEYS) do
    hl.bind(k, function() mod_tap(k, true) end, { ignore_mods = true, non_consuming = true })
    hl.bind(k, function() mod_tap(k) end, { release = true, ignore_mods = true, non_consuming = true })
end












--workspace_animation = {
--    leaf = "workspaces", enabled = true, speed = 3.5, bezier = "circle", style = "slidefade bottom 20%",
--}
--hl.animation(workspace_animation)
--
--hl.bind("SUPER + LEFT",  function() move_workspace(-1,  0, "slide left") end)
--hl.bind("SUPER + RIGHT", function() move_workspace( 1,  0, "slide right") end)
--hl.bind("SUPER + UP",    function() move_workspace( 0, -1, "slide top") end)
--hl.bind("SUPER + DOWN",  function() move_workspace( 0,  1, "slide bottom") end)
--
--
---- Directional navigation in the 1–9 workspace grid; stop at its edges.
--function move_workspace(dx, dy, style)
--    local workspace = hl.get_active_workspace()
--    local id = workspace and workspace.id
--    if not id or id < 1 or id > 9 then return end
--
--    local column = (id - 1) % 3 + dx
--    local row = (id - 1) // 3 + dy
--    if column < 0 or column > 2 or row < 0 or row > 2 then return end
--
--    local configured_style = workspace_animation.style
--    workspace_animation.style = style
--    hl.animation(workspace_animation)
--    hl.dispatch(hl.dsp.focus({ workspace = tostring(row * 3 + column + 1) }))
--    -- Native switching starts synchronously; restoring styles does not undo it.
--    workspace_animation.style = configured_style
--    hl.animation(workspace_animation)
--end
