#!/usr/bin/env bash
# Writes the Hyprland rice into ~/.config. Run as your normal user: bash rice-setup.sh
set -euo pipefail
[ "$(id -u)" -ne 0 ] || { echo "Run without sudo."; exit 1; }
C="$HOME/.config"
mkdir -p "$C"/{hypr,waybar,fuzzel,mako,kitty} "$HOME/Pictures/Screenshots"
stamp=$(date +%s)
backup() { if [ -e "$1" ]; then cp "$1" "$1.bak-$stamp"; fi; }

backup "$C/hypr/hyprland.lua"
cat > "$C/hypr/hyprland.lua" <<'RICE_EOF'
-- ~/.config/hypr/hyprland.lua  (Catppuccin Mocha, ThinkPad T480)
local mod      = "SUPER"
local terminal = "kitty"
local menu     = "fuzzel"
local files    = "thunar"
local browser  = "firefox-esr"

-- Screen: use scale 1.5 on the WQHD panel
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP && systemctl --user start hyprpolkitagent")
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("udiskie --tray")
    hl.exec_cmd("sh -c '$HOME/.local/bin/apply-theme'")
    hl.exec_cmd("sh -c '$HOME/.local/bin/battery-notify'")
    hl.exec_cmd("wl-paste --watch cliphist store")
    hl.exec_cmd("sh -c 'if [ -f ~/Pictures/wall.jpg ]; then exec swaybg -i ~/Pictures/wall.jpg -m fill; else exec swaybg -c \"#1e1e2e\"; fi'")
end)

hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 10,
        border_size = 2,
        col = {
            active_border = { colors = { "rgba(cba6f7ff)", "rgba(89b4faff)" }, angle = 45 },
            inactive_border = "rgba(313244ff)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 10,
        inactive_opacity = 0.95,
        shadow = { enabled = false },
        blur = { enabled = true, size = 5, passes = 2 },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    misc = { force_default_wallpaper = 0, disable_hyprland_logo = true },
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        touchpad = { natural_scroll = true },
    },
})

hl.curve("smooth", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "smooth", style = "popin 85%" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "smooth" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "smooth", style = "slide" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Apps and session
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + D", hl.dsp.exec_cmd(menu))
hl.bind(mod .. " + E", hl.dsp.exec_cmd(files))
hl.bind(mod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + SHIFT + space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + Escape", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())
hl.bind(mod .. " + X", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/power-menu'"))
hl.bind(mod .. " + SHIFT + Escape", hl.dsp.exec_cmd("systemctl suspend"))
hl.bind(mod .. " + CTRL + SHIFT + Escape", hl.dsp.exec_cmd("systemctl poweroff"))
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/rec-toggle'"))
hl.bind(mod .. " + CTRL + R", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/rec-toggle full'"))
hl.bind(mod .. " + V", hl.dsp.exec_cmd("cliphist list | fuzzel --dmenu | cliphist decode | wl-copy"))
hl.bind("Print", hl.dsp.exec_cmd("grim ~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | wl-copy"))

-- Focus and move: H J K L
for key, dir in pairs({ H = "left", J = "down", K = "up", L = "right" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end

-- Workspaces 1-10
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Window tools
hl.bind(mod .. " + C", hl.dsp.window.center())
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + Y", hl.dsp.window.pin())
hl.bind(mod .. " + T", hl.dsp.layout("togglesplit"))

-- Alt + Tab like Windows: hold Alt, tap Tab to move through windows (most
-- recently used first), release Alt to switch. Alt + Shift + Tab goes backwards.
-- Escape cancels. Needs the alttab helper written below.
local function at(cmd) return hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/alttab " .. cmd .. "'") end
hl.bind("ALT + Tab", function()
    hl.dispatch(at("next"))
    hl.dispatch(hl.dsp.submap("alttab"))
end)
hl.bind("ALT + SHIFT + Tab", function()
    hl.dispatch(at("prev"))
    hl.dispatch(hl.dsp.submap("alttab"))
end)
hl.define_submap("alttab", function()
    hl.bind("ALT + Tab", at("next"), { repeating = true })
    hl.bind("ALT + SHIFT + Tab", at("prev"), { repeating = true })
    local function commit()
        hl.dispatch(at("commit"))
        hl.dispatch(hl.dsp.submap("reset"))
    end
    hl.bind("ALT + Alt_L", commit, { release = true, transparent = true })
    hl.bind("ALT + Alt_R", commit, { release = true, transparent = true })
    hl.bind("escape", function()
        hl.dispatch(at("cancel"))
        hl.dispatch(hl.dsp.submap("reset"))
    end)
end)

-- Searchable window menu (all workspaces): Super + Shift + Tab
hl.bind(mod .. " + SHIFT + Tab", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/window-switcher'"))
hl.bind(mod .. " + W", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)

-- Resize with keys: Super + Ctrl + H J K L
for key, d in pairs({ H = { -40, 0 }, J = { 0, 40 }, K = { 0, -40 }, L = { 40, 0 } }) do
    hl.bind(mod .. " + CTRL + " .. key, hl.dsp.window.resize({ x = d[1], y = d[2], relative = true }), { repeating = true })
end

-- Groups (tabs)
hl.bind(mod .. " + G", hl.dsp.group.toggle())
hl.bind(mod .. " + SHIFT + G", hl.dsp.group.next())

-- Scratchpad (special workspace)
hl.bind(mod .. " + minus", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + minus", hl.dsp.window.move({ workspace = "special:magic" }))

-- Workspace navigation
hl.bind(mod .. " + Tab", hl.dsp.focus({ workspace = "previous" }))
hl.bind(mod .. " + bracketright", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + bracketleft", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Notifications
hl.bind(mod .. " + N", hl.dsp.exec_cmd("makoctl dismiss"))
hl.bind(mod .. " + SHIFT + N", hl.dsp.exec_cmd("makoctl restore"))

-- More screenshots
hl.bind(mod .. " + Print", hl.dsp.exec_cmd("grim - | wl-copy"))
hl.bind(mod .. " + ALT + S", hl.dsp.exec_cmd("grim -g \"$(slurp)\" ~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png"))

-- Media (playerctl)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ThinkPad media keys
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/osd volume up'"), held)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/osd volume down'"), held)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/osd volume mute'"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/osd mic mute'"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/osd brightness up'"), held)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/osd brightness down'"), held)
RICE_EOF

# Window switcher menu (Super + Shift + Tab): lists all windows in fuzzel, needs jq
command -v jq >/dev/null || echo "Warning: jq is missing. Run: sudo apt install -y jq"
mkdir -p "$HOME/.local/bin"
backup "$HOME/.local/bin/window-switcher"
cat > "$HOME/.local/bin/window-switcher" <<'SW_EOF'
#!/usr/bin/env bash
clients=$(hyprctl clients -j | jq '[.[] | select(.mapped)]')
idx=$(echo "$clients" \
  | jq -r '.[] | "[\(.workspace.name)] \(.class) — \(.title)"' \
  | fuzzel --dmenu --index --prompt "window ")
[ -z "$idx" ] && exit 0
addr=$(echo "$clients" | jq -r ".[$idx].address")
hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })"
SW_EOF
chmod +x "$HOME/.local/bin/window-switcher"

# Alt + Tab helper (hold Alt, tap Tab, release Alt), needs jq and mako
backup "$HOME/.local/bin/alttab"
cat > "$HOME/.local/bin/alttab" <<'AT_EOF'
#!/usr/bin/env bash
# Windows-style Alt + Tab helper. Called by Hyprland: alttab next | prev | show | commit | cancel
#   next / prev  step through windows (most recently used first)
#   commit       focus the selected window (runs when Alt is released)
#   cancel       close the list without switching (Escape)
set -u
shopt -u patsub_replacement 2>/dev/null   # keep "&" literal in the replacements below
dir="${XDG_RUNTIME_DIR:-/tmp}"
state="$dir/alttab.state"   # line 1: selected index, line 2: notification id, then "address<TAB>label" per window
exec 9>"$dir/alttab.lock"
flock 9

build() {
    hyprctl clients -j | jq -r '
        [.[] | select(.mapped and (.hidden | not))]
        | sort_by(if .focusHistoryID < 0 then 99999 else .focusHistoryID end)
        | .[]
        | "\(.address)\t[\(.workspace.name)] \(.class) — \(.title | gsub("[\t\n]"; " ") | .[0:60])"'
}

render() {
    [ -f "$state" ] || return 0
    local idx id n=0 body="" addr label newid
    idx=$(sed -n 1p "$state"); id=$(sed -n 2p "$state")
    while IFS=$'\t' read -r addr label; do
        label=${label//&/"&amp;"}; label=${label//</"&lt;"}; label=${label//>/"&gt;"}
        if [ "$n" -eq "$idx" ]; then body+="▶ $label"$'\n'; else body+="   $label"$'\n'; fi
        n=$((n + 1))
    done < <(tail -n +3 "$state")
    newid=$(notify-send -p -r "${id:-0}" -t 0 -u low "Switch window" "${body%$'\n'}") || return 0
    [ -f "$state" ] && sed -i "2s/.*/${newid:-0}/" "$state"
}

close_list() {
    local id
    id=$(sed -n 2p "$state" 2>/dev/null)
    [ -n "$id" ] && [ "$id" != 0 ] && makoctl dismiss -n "$id" >/dev/null 2>&1
    rm -f "$state"
}

case "${1:-}" in
    next|prev)
        if [ ! -f "$state" ]; then
            list=$(build)
            count=$(printf '%s\n' "$list" | grep -c .)
            [ "$count" -ge 1 ] || exit 0
            idx=0
            if [ "$count" -ge 2 ]; then
                [ "$1" = next ] && idx=1 || idx=$((count - 1))
            fi
            printf '%s\n0\n%s\n' "$idx" "$list" > "$state"
            # Show the list only if Alt is still held after a moment,
            # so a quick Alt + Tab tap switches without any flash.
            ( exec 9>&-; sleep 0.2; exec "$0" show ) >/dev/null 2>&1 &
            exit 0
        fi
        count=$(( $(wc -l < "$state") - 2 ))
        idx=$(sed -n 1p "$state")
        if [ "$1" = next ]; then idx=$(( (idx + 1) % count )); else idx=$(( (idx - 1 + count) % count )); fi
        sed -i "1s/.*/$idx/" "$state"
        render
        ;;
    show)
        render
        ;;
    commit)
        [ -f "$state" ] || exit 0
        idx=$(sed -n 1p "$state")
        addr=$(sed -n "$((idx + 3))p" "$state" | cut -f1)
        close_list
        [ -n "$addr" ] && hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })" >/dev/null
        ;;
    cancel)
        close_list
        ;;
esac
AT_EOF
chmod +x "$HOME/.local/bin/alttab"

backup "$C/hypr/hypridle.conf"
cat > "$C/hypr/hypridle.conf" <<'RICE_EOF'
general {
    lock_cmd = pidof hyprlock || hyprlock
    before_sleep_cmd = loginctl lock-session
    after_sleep_cmd = hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })'
}
listener {
    timeout = 300
    on-timeout = loginctl lock-session
}
listener {
    timeout = 330
    on-timeout = hyprctl dispatch 'hl.dsp.dpms({ action = "disable" })'
    on-resume = hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })'
}
listener {
    timeout = 900
    on-timeout = systemctl suspend
}
RICE_EOF

backup "$C/hypr/hyprlock.conf"
cat > "$C/hypr/hyprlock.conf" <<'RICE_EOF'
background {
    monitor =
    color = rgb(1e1e2e)
}
label {
    monitor =
    text = cmd[update:60000] date +"%A, %d %B %Y"
    color = rgb(bac2de)
    font_size = 22
    font_family = JetBrains Mono
    position = 0, 190
    halign = center
    valign = center
}
label {
    monitor =
    text = $TIME
    color = rgb(cdd6f4)
    font_size = 72
    font_family = JetBrains Mono
    position = 0, 120
    halign = center
    valign = center
}
input-field {
    monitor =
    size = 300, 50
    outline_thickness = 2
    outer_color = rgb(cba6f7)
    inner_color = rgb(313244)
    font_color = rgb(cdd6f4)
    placeholder_text = Password
    position = 0, -40
    halign = center
    valign = center
}
RICE_EOF

backup "$C/waybar/config.jsonc"
cat > "$C/waybar/config.jsonc" <<'RICE_EOF'
{
  "layer": "top",
  "position": "top",
  "height": 32,
  "margin-top": 6,
  "margin-left": 10,
  "margin-right": 10,
  "spacing": 6,
  "modules-left": ["hyprland/workspaces", "hyprland/window"],
  "modules-center": ["clock"],
  "modules-right": ["tray", "pulseaudio", "backlight", "network", "cpu", "memory", "battery#bat0", "battery#bat1"],
  "hyprland/workspaces": {
    "format": "{id}",
    "on-scroll-up": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'",
    "on-scroll-down": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'"
  },
  "hyprland/window": { "max-length": 40 },
  "clock": { "format": "{:%a %d %b  %H:%M}", "tooltip-format": "{:%Y-%m-%d}" },
  "pulseaudio": { "format": "VOL {volume}%", "format-muted": "MUTE", "on-click": "pavucontrol" },
  "backlight": { "format": "LUX {percent}%" },
  "network": { "format-wifi": "WIFI {signalStrength}%", "format-ethernet": "ETH", "format-disconnected": "OFFLINE", "tooltip-format": "{essid} {ipaddr}", "on-click": "kitty nmtui" },
  "cpu": { "format": "CPU {usage}%", "on-click": "kitty btop" },
  "memory": { "format": "RAM {percentage}%" },
  "battery#bat0": { "bat": "BAT0", "format": "B0 {capacity}%", "states": { "warning": 30, "critical": 15 } },
  "battery#bat1": { "bat": "BAT1", "format": "B1 {capacity}%", "states": { "warning": 30, "critical": 15 } },
  "tray": { "spacing": 8 }
}
RICE_EOF

backup "$C/waybar/style.css"
cat > "$C/waybar/style.css" <<'RICE_EOF'
* {
  font-family: "JetBrains Mono", monospace;
  font-size: 13px;
  min-height: 0;
}
window#waybar { background: transparent; color: #cdd6f4; }
#workspaces, #window, #clock, #tray, #pulseaudio, #backlight,
#network, #cpu, #memory, #battery {
  background: rgba(30, 30, 46, 0.9);
  border-radius: 10px;
  padding: 4px 10px;
}
window#waybar.empty #window { background: transparent; }
#workspaces { padding: 2px 4px; }
#workspaces button { color: #6c7086; padding: 0 7px; border: none; border-radius: 8px; }
#workspaces button.active { color: #1e1e2e; background: #cba6f7; }
#clock { color: #89b4fa; font-weight: bold; }
#pulseaudio { color: #f5c2e7; }
#backlight { color: #f9e2af; }
#network { color: #a6e3a1; }
#cpu { color: #fab387; }
#memory { color: #94e2d5; }
#battery { color: #a6e3a1; }
#battery.warning { color: #f9e2af; }
#battery.critical { color: #f38ba8; }
RICE_EOF

backup "$C/fuzzel/fuzzel.ini"
cat > "$C/fuzzel/fuzzel.ini" <<'RICE_EOF'
[main]
font=JetBrains Mono:size=12
terminal=kitty -e
icon-theme=Papirus-Dark
width=40
lines=10

[colors]
background=1e1e2ee6
text=cdd6f4ff
prompt=cba6f7ff
input=cdd6f4ff
match=f38ba8ff
selection=45475aff
selection-text=cdd6f4ff
selection-match=f38ba8ff
border=cba6f7ff

[border]
width=2
radius=10
RICE_EOF

backup "$C/mako/config"
cat > "$C/mako/config" <<'RICE_EOF'
font=JetBrains Mono 11
background-color=#1e1e2eee
text-color=#cdd6f4
border-color=#cba6f7
border-size=2
border-radius=10
padding=12
default-timeout=5000
progress-color=over #cba6f7
RICE_EOF

backup "$C/kitty/kitty.conf"
cat > "$C/kitty/kitty.conf" <<'RICE_EOF'
font_family JetBrains Mono
font_size 11.5
window_padding_width 10
background_opacity 0.92
confirm_os_window_close 0

foreground #cdd6f4
background #1e1e2e
cursor     #f5e0dc
selection_foreground #1e1e2e
selection_background #f5e0dc
color0  #45475a
color8  #585b70
color1  #f38ba8
color9  #f38ba8
color2  #a6e3a1
color10 #a6e3a1
color3  #f9e2af
color11 #f9e2af
color4  #89b4fa
color12 #89b4fa
color5  #f5c2e7
color13 #f5c2e7
color6  #94e2d5
color14 #94e2d5
color7  #bac2de
color15 #a6adc8
RICE_EOF

# ---- Helper scripts in ~/.local/bin ----
mkdir -p "$HOME/.local/bin" "$HOME/Videos" "$C/qt6ct/colors"

backup "$HOME/.local/bin/osd"
cat > "$HOME/.local/bin/osd" <<'OSD_EOF'
#!/usr/bin/env bash
# Volume / brightness with an on-screen popup (a mako notification with a bar).
pop() { notify-send -t 1500 -h string:x-canonical-private-synchronous:osd -h int:value:"$2" "$1"; }
case "$1 ${2:-}" in
  "volume up")       wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ ;;
  "volume down")     wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
  "volume mute")     wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
  "mic mute")        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
  "brightness up")   brightnessctl -q set 5%+ ;;
  "brightness down") brightnessctl -q set 5%- ;;
esac
case "$1" in
  volume)
    out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
    vol=$(awk '{printf "%.0f", $2*100}' <<<"$out")
    if [[ "$out" == *MUTED* ]]; then pop "Volume muted" 0; else pop "Volume ${vol}%" "$vol"; fi ;;
  mic)
    if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; then pop "Microphone muted" 0; else pop "Microphone on" 100; fi ;;
  brightness)
    pct=$(brightnessctl -m | cut -d, -f4 | tr -d %)
    pop "Brightness ${pct}%" "$pct" ;;
esac
OSD_EOF

backup "$HOME/.local/bin/battery-notify"
cat > "$HOME/.local/bin/battery-notify" <<'BAT_EOF'
#!/usr/bin/env bash
# Warns at 15% and 5% (average of both T480 batteries). Does not auto-suspend.
level=0
while sleep 60; do
  total=0; n=0; charging=0
  for b in /sys/class/power_supply/BAT*; do
    [ -r "$b/capacity" ] || continue
    total=$((total + $(<"$b/capacity"))); n=$((n + 1))
    [ "$(<"$b/status")" = "Charging" ] && charging=1
  done
  [ "$n" -gt 0 ] || continue
  pct=$((total / n))
  if [ "$charging" = 1 ] || [ "$pct" -gt 20 ]; then level=0; continue; fi
  if [ "$pct" -le 5 ] && [ "$level" -lt 2 ]; then
    notify-send -u critical "Battery critical" "${pct}% left. Plug in now."; level=2
  elif [ "$pct" -le 15 ] && [ "$level" -lt 1 ]; then
    notify-send "Battery low" "${pct}% left."; level=1
  fi
done
BAT_EOF

backup "$HOME/.local/bin/rec-toggle"
cat > "$HOME/.local/bin/rec-toggle" <<'REC_EOF'
#!/usr/bin/env bash
# Super+Shift+R: record a region. Super+Ctrl+R: record the screen. Same key stops.
if pgrep -x wf-recorder >/dev/null; then
  pkill -INT -x wf-recorder
  notify-send "Recording saved" "~/Videos"
  exit 0
fi
mkdir -p "$HOME/Videos"
out="$HOME/Videos/rec-$(date +%F_%H-%M-%S).mp4"
if [ "${1:-}" = "full" ]; then
  notify-send "Recording started" "Press the same keys to stop"
  wf-recorder -f "$out"
else
  region=$(slurp) || exit 0
  notify-send "Recording started" "Press the same keys to stop"
  wf-recorder -g "$region" -f "$out"
fi
REC_EOF

backup "$HOME/.local/bin/power-menu"
cat > "$HOME/.local/bin/power-menu" <<'PWR_EOF'
#!/usr/bin/env bash
choice=$(printf 'Lock\nSuspend\nLog out\nReboot\nShut down\n' | fuzzel --dmenu --prompt "power ")
case "$choice" in
  Lock)      loginctl lock-session ;;
  Suspend)   systemctl suspend ;;
  "Log out") loginctl terminate-user "$USER" ;;
  Reboot|"Shut down")
    ok=$(printf 'No\nYes\n' | fuzzel --dmenu --prompt "$choice? ")
    [ "$ok" = "Yes" ] || exit 0
    if [ "$choice" = "Reboot" ]; then systemctl reboot; else systemctl poweroff; fi ;;
esac
PWR_EOF

backup "$HOME/.local/bin/apply-theme"
cat > "$HOME/.local/bin/apply-theme" <<'THEME_EOF'
#!/usr/bin/env bash
# Dark GTK apps, Papirus icons, Adwaita cursor. Runs at every login.
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'
gsettings set org.gnome.desktop.interface cursor-theme 'Adwaita'
gsettings set org.gnome.desktop.interface cursor-size 24
THEME_EOF

chmod +x "$HOME"/.local/bin/{osd,battery-notify,rec-toggle,power-menu,apply-theme}

# ---- Qt6 theme (qt6ct, Catppuccin Mocha palette) ----
backup "$C/qt6ct/qt6ct.conf"
cat > "$C/qt6ct/qt6ct.conf" <<QT_EOF
[Appearance]
color_scheme_path=$HOME/.config/qt6ct/colors/catppuccin-mocha.conf
custom_palette=true
icon_theme=Papirus-Dark
standard_dialogs=default
style=Fusion
QT_EOF

backup "$C/qt6ct/colors/catppuccin-mocha.conf"
cat > "$C/qt6ct/colors/catppuccin-mocha.conf" <<'QTC_EOF'
[ColorScheme]
active_colors=#ffcdd6f4, #ff313244, #ff45475a, #ff3b3d4f, #ff11111b, #ff1e1e2e, #ffcdd6f4, #fff5e0dc, #ffcdd6f4, #ff1e1e2e, #ff181825, #ff11111b, #ffcba6f7, #ff1e1e2e, #ff89b4fa, #ffb4befa, #ff313244, #ff000000, #ff313244, #ffcdd6f4, #ff6c7086, #ffcba6f7
inactive_colors=#ffcdd6f4, #ff313244, #ff45475a, #ff3b3d4f, #ff11111b, #ff1e1e2e, #ffcdd6f4, #fff5e0dc, #ffcdd6f4, #ff1e1e2e, #ff181825, #ff11111b, #ffcba6f7, #ff1e1e2e, #ff89b4fa, #ffb4befa, #ff313244, #ff000000, #ff313244, #ffcdd6f4, #ff6c7086, #ffcba6f7
disabled_colors=#ff6c7086, #ff313244, #ff45475a, #ff3b3d4f, #ff11111b, #ff1e1e2e, #ff6c7086, #fff5e0dc, #ff6c7086, #ff1e1e2e, #ff181825, #ff11111b, #ff45475a, #ff6c7086, #ff6c7086, #ff6c7086, #ff313244, #ff000000, #ff313244, #ff6c7086, #ff6c7086, #ff45475a
QTC_EOF

# Check that the packages from the guide are installed
missing=""
for c in jq udiskie file-roller wf-recorder qt6ct gsettings notify-send 7z; do
    command -v "$c" >/dev/null || missing="$missing $c"
done
# Debian's imv package may ship only imv-wayland / imv-x11, so accept any of them
command -v imv >/dev/null || command -v imv-wayland >/dev/null || command -v imv-x11 >/dev/null || missing="$missing imv"
[ -z "$missing" ] || echo "Missing commands:$missing . Install the extras from section 4 of the guide."

# Optional: HyprMod (GTK settings app, not packaged in Debian). Recent
# releases support Lua configs, but it is young software: on first launch it
# asks to add one include line to hyprland.lua. Opt in with:
#   INSTALL_HYPRMOD=1 bash rice-setup.sh
if [ "${INSTALL_HYPRMOD:-0}" = "1" ]; then
    # python3-cairo and the -dev packages let pip build PyGObject/pycairo if it
    # cannot reuse the system copies
    sudo apt install -y pipx git lua5.4 python3-gi python3-cairo gir1.2-adw-1 \
        libcairo2-dev libgirepository-2.0-dev pkg-config python3-dev gcc
    if pipx install --system-site-packages git+https://github.com/BlueManCZ/hyprmod.git; then
        echo "HyprMod installed to ~/.local/bin/hyprmod. Run it from a terminal."
    else
        echo "HyprMod install failed, skipping. Everything else is already set up."
    fi
fi

echo "Done. Now reboot: sudo reboot"
