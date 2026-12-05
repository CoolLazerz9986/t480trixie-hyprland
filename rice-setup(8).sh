#!/usr/bin/env bash
# Writes the Hyprland rice into ~/.config. Run as your normal user: bash rice-setup.sh
set -euo pipefail
[ "$(id -u)" -ne 0 ] || { echo "Run without sudo."; exit 1; }
C="$HOME/.config"
mkdir -p "$C"/{hypr,waybar,fuzzel,mako,kitty,greetd} "$HOME/Pictures/Screenshots"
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
    hl.exec_cmd("sh -c '$HOME/.local/bin/alttab-daemon'")
    hl.exec_cmd("wl-paste --watch cliphist store")
    hl.exec_cmd("sh -c 'if [ -f ~/Pictures/wall.png ]; then exec swaybg -i ~/Pictures/wall.png -m fit -c \"#1e1e2e\"; elif [ -f ~/Pictures/wall.jpg ]; then exec swaybg -i ~/Pictures/wall.jpg -m fill -c \"#1e1e2e\"; else exec swaybg -c \"#1e1e2e\"; fi'")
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
    hl.bind("Tab", at("next"), { repeating = true })
    hl.bind("SHIFT + Tab", at("prev"), { repeating = true })
    local function commit()
        hl.dispatch(at("commit"))
        hl.dispatch(hl.dsp.submap("reset"))
    end
    for _, mods in ipairs({ "", "ALT + ", "ALT + SHIFT + ", "SHIFT + " }) do
        hl.bind(mods .. "Alt_L", commit, { release = true, transparent = true })
        hl.bind(mods .. "Alt_R", commit, { release = true, transparent = true })
    end
    hl.bind("Escape", function()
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
  | jq -r '
      def trunc($n): if length > $n then .[0:($n - 3)] + "..." else . end;
      .[]
      | (.class // "window") as $cls
      | (.title // "" | gsub("[\t\n]"; " ")) as $title
      | "[\(.workspace.name)] \($title | trunc(38))\u0000icon\u001f\($cls | ascii_downcase)"' \
  | fuzzel --dmenu --index --width=48 --prompt "window ")
[ -z "$idx" ] && exit 0
addr=$(echo "$clients" | jq -r ".[$idx].address")
hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })"
SW_EOF
chmod +x "$HOME/.local/bin/window-switcher"

# Alt + Tab daemon (GTK4 + gtk4-layer-shell): persistent 0%-CPU background overlay
# with per-row Papirus icons and native Pango "..." cutoff, plus a <1ms FIFO client.
backup "$HOME/.local/bin/alttab-daemon"
cat > "$HOME/.local/bin/alttab-daemon" <<'ATD_EOF'
#!/usr/bin/python3
"""Persistent GTK4 + gtk4-layer-shell Alt+Tab switcher daemon (0% idle CPU)."""
from ctypes import CDLL, RTLD_GLOBAL
import ctypes.util
import fcntl
import glob
import json
import os
import select
import stat
import subprocess
import sys
import threading

_loaded = False
_errs = []
_candidates = []
for _pat in (
    "/usr/lib/*/libgtk4-layer-shell*.so*",
    "/usr/lib/libgtk4-layer-shell*.so*",
    "/lib/*/libgtk4-layer-shell*.so*",
    "/usr/local/lib*/libgtk4-layer-shell*.so*",
):
    _candidates.extend(sorted(glob.glob(_pat), key=len))
_found = ctypes.util.find_library("gtk4-layer-shell")
if _found:
    _candidates.append(_found)
_candidates.extend(["libgtk4-layer-shell.so.0", "libgtk4-layer-shell.so.1", "libgtk4-layer-shell.so"])

for _lib in dict.fromkeys(_candidates):
    try:
        CDLL(_lib, mode=RTLD_GLOBAL)
        _loaded = True
        break
    except OSError as exc:
        _errs.append(f"{_lib}: {exc}")
if not _loaded:
    print("alttab-daemon: could not load libgtk4-layer-shell:", file=sys.stderr)
    for _e in _errs:
        print(f"  {_e}", file=sys.stderr)
    raise SystemExit(1)

import gi
gi.require_version("Gtk", "4.0")
gi.require_version("Gtk4LayerShell", "1.0")
from gi.repository import Gdk, Gio, GLib, Gtk, Gtk4LayerShell as LayerShell, Pango

RUNTIME = os.environ.get("XDG_RUNTIME_DIR", "/tmp")
FIFO = os.path.join(RUNTIME, "alttab.fifo")
LOCK = os.path.join(RUNTIME, "alttab-daemon.lock")

_lock_fd = open(LOCK, "w")
try:
    fcntl.flock(_lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
except OSError:
    raise SystemExit(0)

CSS = """
window.alttab-win { background-color: transparent; }
box.alttab-card {
  background-color: rgba(30, 30, 46, 0.95);
  border: 2px solid #cba6f7;
  border-radius: 10px;
  padding: 10px;
}
box.alttab-row { padding: 7px 12px; border-radius: 8px; }
box.alttab-row.selected { background-color: #45475a; }
label.alttab-ws { color: #a6adc8; font-family: "JetBrains Mono", monospace; font-size: 12px; margin-right: 8px; }
label.alttab-title { color: #cdd6f4; font-family: "JetBrains Mono", monospace; font-size: 13px; }
box.alttab-row.selected label.alttab-title { color: #cba6f7; font-weight: bold; }
"""


class AltTabDaemon:
    def __init__(self, app):
        self.app = app
        self.clients = []
        self.rows = []
        self.idx = 0
        self.show_timer = 0
        self.buf = ""

        settings = Gtk.Settings.get_default()
        if settings is not None:
            settings.set_property("gtk-icon-theme-name", "Papirus-Dark")
        display = Gdk.Display.get_default()
        self.theme = Gtk.IconTheme.get_for_display(display)
        self.desktop_icons = self._load_desktop_icons()
        provider = Gtk.CssProvider()
        if hasattr(provider, "load_from_string"):
            provider.load_from_string(CSS)
        else:
            provider.load_from_data(CSS.encode("utf-8"))
        Gtk.StyleContext.add_provider_for_display(display, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)

        self.win = Gtk.Window(application=app)
        self.win.add_css_class("alttab-win")
        self.win.set_decorated(False)
        self.win.set_resizable(False)
        self.win.set_hide_on_close(True)
        LayerShell.init_for_window(self.win)
        LayerShell.set_layer(self.win, LayerShell.Layer.OVERLAY)
        LayerShell.set_keyboard_mode(self.win, LayerShell.KeyboardMode.NONE)
        LayerShell.set_namespace(self.win, "alttab")

        self.card = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        self.card.add_css_class("alttab-card")
        self.card.set_size_request(460, -1)
        self.win.set_child(self.card)

        if not os.path.exists(FIFO) or not stat.S_ISFIFO(os.stat(FIFO).st_mode):
            try:
                os.unlink(FIFO)
            except FileNotFoundError:
                pass
            os.mkfifo(FIFO, 0o600)

        self.fd = os.open(FIFO, os.O_RDWR | os.O_NONBLOCK)
        threading.Thread(target=self._fifo_loop, daemon=True).start()

    def _load_desktop_icons(self):
        mapping = {}
        try:
            apps = Gio.DesktopAppInfo.get_all()
            # Prefer visible apps over NoDisplay helpers; match StartupWMClass > desktop ID > executable
            apps.sort(key=lambda a: 1 if a.get_nodisplay() else 0)
            for tier_fn in (
                lambda a: [a.get_startup_wm_class() or ""],
                lambda a: [
                    (a.get_id() or "").removesuffix(".desktop"),
                    (a.get_id() or "").removesuffix(".desktop").rsplit(".", 1)[-1],
                ],
                lambda a: [os.path.basename(a.get_executable() or "")],
            ):
                for app_info in apps:
                    gicon = app_info.get_icon()
                    if not gicon:
                        continue
                    for key in tier_fn(app_info):
                        k = key.strip().lower()
                        if k and k not in mapping:
                            mapping[k] = gicon
        except Exception:
            pass
        return mapping

    def make_icon(self, cls):
        gicon = self.desktop_icons.get(cls.lower())
        if gicon is not None:
            img = Gtk.Image.new_from_gicon(gicon)
            img.set_pixel_size(22)
            return img
        for name in (cls, cls.lower()):
            if name and self.theme.has_icon(name):
                img = Gtk.Image.new_from_icon_name(name)
                img.set_pixel_size(22)
                return img
        img = Gtk.Image.new_from_icon_name("application-x-executable")
        img.set_pixel_size(22)
        return img

    def fetch_clients(self):
        raw = subprocess.check_output(["hyprctl", "clients", "-j"], text=True)
        items = [c for c in json.loads(raw) if c.get("mapped") and not c.get("hidden")]
        items.sort(key=lambda c: 99999 if c.get("focusHistoryID", -1) < 0 else c["focusHistoryID"])
        return items

    def rebuild_ui(self):
        while (child := self.card.get_first_child()) is not None:
            self.card.remove(child)
        self.rows = []
        for i, c in enumerate(self.clients):
            row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
            row.add_css_class("alttab-row")
            if i == self.idx:
                row.add_css_class("selected")
            icon = self.make_icon(c.get("class") or "window")
            ws = Gtk.Label(label=f"[{c.get('workspace', {}).get('name', '?')}]")
            ws.add_css_class("alttab-ws")
            title_text = (c.get("title") or c.get("class") or "window").replace("\t", " ").replace("\n", " ")
            lbl = Gtk.Label(label=title_text)
            lbl.add_css_class("alttab-title")
            lbl.set_ellipsize(Pango.EllipsizeMode.END)
            lbl.set_max_width_chars(38)
            lbl.set_single_line_mode(True)
            lbl.set_xalign(0)
            lbl.set_hexpand(True)
            row.append(icon)
            row.append(ws)
            row.append(lbl)
            self.card.append(row)
            self.rows.append(row)

    def update_selection(self):
        for i, row in enumerate(self.rows):
            if i == self.idx:
                row.add_css_class("selected")
            else:
                row.remove_css_class("selected")

    def show_popup(self):
        self.show_timer = 0
        if self.clients:
            self.rebuild_ui()
            LayerShell.set_layer(self.win, LayerShell.Layer.OVERLAY)
            LayerShell.set_keyboard_mode(self.win, LayerShell.KeyboardMode.NONE)
            self.win.set_visible(True)
            self.win.present()
        return False

    def hide_popup(self):
        if self.show_timer:
            GLib.source_remove(self.show_timer)
            self.show_timer = 0
        self.win.set_visible(False)

    def handle(self, cmd):
        if cmd in ("next", "prev"):
            if not self.clients:
                try:
                    self.clients = self.fetch_clients()
                except Exception as exc:
                    print(f"alttab-daemon: fetch_clients failed: {exc}", file=sys.stderr, flush=True)
                    return False
                if not self.clients:
                    return False
                self.idx = (1 if cmd == "next" else len(self.clients) - 1) if len(self.clients) >= 2 else 0
                if not self.show_timer:
                    self.show_timer = GLib.timeout_add(160, self.show_popup)
            else:
                step = 1 if cmd == "next" else -1
                self.idx = (self.idx + step) % len(self.clients)
                if self.win.get_visible():
                    self.update_selection()
                else:
                    if self.show_timer:
                        GLib.source_remove(self.show_timer)
                        self.show_timer = 0
                    self.show_popup()
        elif cmd == "commit":
            addr = self.clients[self.idx]["address"] if self.clients else ""
            self.clients = []
            self.rows = []
            self.hide_popup()
            if addr:
                subprocess.Popen(
                    ["hyprctl", "dispatch", f'hl.dsp.focus({{ window = "address:{addr}" }})'],
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                )
        elif cmd == "cancel":
            self.clients = []
            self.rows = []
            self.hide_popup()
        return False

    def _fifo_loop(self):
        buf = ""
        while True:
            select.select([self.fd], [], [])
            while True:
                try:
                    chunk = os.read(self.fd, 4096)
                except BlockingIOError:
                    break
                if not chunk:
                    break
                buf += chunk.decode("utf-8", "ignore")
                while "\n" in buf:
                    line, buf = buf.split("\n", 1)
                    cmd = line.strip()
                    if cmd:
                        GLib.idle_add(self.handle, cmd)


def on_activate(app):
    app.hold()
    app._alttab = AltTabDaemon(app)


app = Gtk.Application(application_id="org.t480.alttab", flags=Gio.ApplicationFlags.NON_UNIQUE)
app.connect("activate", on_activate)
app.run(None)
ATD_EOF
chmod +x "$HOME/.local/bin/alttab-daemon"

backup "$HOME/.local/bin/alttab"
cat > "$HOME/.local/bin/alttab" <<'AT_EOF'
#!/usr/bin/env bash
# Fast FIFO client for alttab-daemon (auto-starts daemon if not running).
dir="${XDG_RUNTIME_DIR:-/tmp}"
fifo="$dir/alttab.fifo"
lock="$dir/alttab-daemon.lock"
if [ ! -p "$fifo" ] || [ ! -e "$lock" ] || ( exec 8<"$lock" && flock -n 8 ); then
    rm -f "$fifo"
    setsid "$HOME/.local/bin/alttab-daemon" >"$dir/alttab-daemon.log" 2>&1 </dev/null &
    for _ in $(seq 1 25); do [ -p "$fifo" ] && break; sleep 0.03; done
fi
if [ ! -p "$fifo" ]; then
    echo "alttab-daemon failed to start. Log ($dir/alttab-daemon.log):" >&2
    cat "$dir/alttab-daemon.log" >&2 || true
    exit 1
fi
timeout 1 printf '%s\n' "${1:-next}" > "$fifo"
AT_EOF
chmod +x "$HOME/.local/bin/alttab"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ ! -f "$HOME/Pictures/wall.png" ]; then
    if [ -f "$SCRIPT_DIR/wall.png" ]; then
        cp "$SCRIPT_DIR/wall.png" "$HOME/Pictures/wall.png"
    elif [ -f "$SCRIPT_DIR/public/wall.png" ]; then
        cp "$SCRIPT_DIR/public/wall.png" "$HOME/Pictures/wall.png"
    fi
fi

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    pkill -f "$HOME/.local/bin/alttab-daemon" 2>/dev/null || true
    rm -f "${XDG_RUNTIME_DIR:-/tmp}/alttab.fifo"
    setsid "$HOME/.local/bin/alttab-daemon" >"${XDG_RUNTIME_DIR:-/tmp}/alttab-daemon.log" 2>&1 </dev/null &
    pkill -x swaybg 2>/dev/null || true
    setsid sh -c 'if [ -f ~/Pictures/wall.png ]; then exec swaybg -i ~/Pictures/wall.png -m fit -c "#1e1e2e"; elif [ -f ~/Pictures/wall.jpg ]; then exec swaybg -i ~/Pictures/wall.jpg -m fill -c "#1e1e2e"; else exec swaybg -c "#1e1e2e"; fi' >/dev/null 2>&1 </dev/null &
    hyprctl reload >/dev/null 2>&1 || true
    sleep 0.4
    if ! pgrep -f "$HOME/.local/bin/alttab-daemon" >/dev/null; then
        echo "Warning: alttab-daemon failed to start. Log:"
        cat "${XDG_RUNTIME_DIR:-/tmp}/alttab-daemon.log" 2>/dev/null || true
    fi
fi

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
general {
    hide_cursor = false
    grace = 0
}

background {
    monitor =
    path = screenshot
    color = rgb(1e1e2e)
    blur_passes = 2
    blur_size = 6
    noise = 0.0117
    contrast = 0.9000
    brightness = 0.6500
}

shape {
    monitor =
    size = 420, 440
    color = rgba(24, 24, 37, 0.90)
    rounding = 14
    border_size = 2
    border_color = rgb(cba6f7) rgb(89b4fa) 45deg
    position = 0, 0
    halign = center
    valign = center
    zindex = 1
}

label {
    monitor =
    text = THINKPAD T480 · HYPRLAND
    color = rgb(89b4fa)
    font_size = 11
    font_family = JetBrains Mono Bold
    position = 0, 175
    halign = center
    valign = center
    zindex = 2
}

label {
    monitor =
    text = $TIME
    color = rgb(cdd6f4)
    font_size = 68
    font_family = JetBrains Mono Bold
    position = 0, 110
    halign = center
    valign = center
    zindex = 2
}

label {
    monitor =
    text = cmd[update:60000] date +"%A, %d %B %Y"
    color = rgb(cba6f7)
    font_size = 15
    font_family = JetBrains Mono
    position = 0, 48
    halign = center
    valign = center
    zindex = 2
}

shape {
    monitor =
    size = 160, 2
    color = rgb(cba6f7)
    rounding = -1
    position = 0, 20
    halign = center
    valign = center
    zindex = 2
}

label {
    monitor =
    text = Welcome back, $USER
    color = rgb(bac2de)
    font_size = 14
    font_family = JetBrains Mono
    position = 0, -8
    halign = center
    valign = center
    zindex = 2
}

input-field {
    monitor =
    size = 320, 48
    outline_thickness = 2
    dots_size = 0.25
    dots_spacing = 0.25
    dots_center = true
    outer_color = rgb(cba6f7) rgb(89b4fa) 45deg
    inner_color = rgb(49, 50, 68)
    font_color = rgb(205, 214, 244)
    check_color = rgb(249, 226, 175)
    fail_color = rgb(243, 139, 168)
    fail_text = <i>$FAIL ($ATTEMPTS)</i>
    fade_on_empty = false
    placeholder_text = Enter password...
    position = 0, -72
    halign = center
    valign = center
    zindex = 2
}

label {
    monitor =
    text = cmd[update:10000] sh -c 'b0=$(cat /sys/class/power_supply/BAT0/capacity 2>/dev/null || echo "-"); b1=$(cat /sys/class/power_supply/BAT1/capacity 2>/dev/null || echo "-"); echo "BAT0 ${b0}% · BAT1 ${b1}% · Esc to clear"'
    color = rgb(166, 173, 200)
    font_size = 11
    font_family = JetBrains Mono
    position = 0, -162
    halign = center
    valign = center
    zindex = 2
}
RICE_EOF

# ---- Boot Login / Greeter (greetd + cage + gtkgreet, Catppuccin Mocha) ----
backup "$C/greetd/gtkgreet.css"
cat > "$C/greetd/gtkgreet.css" <<'RICE_EOF'
window {
    background-color: #1e1e2e;
    background-image: url("/etc/greetd/wall.png");
    background-size: contain;
    background-position: right bottom;
    background-repeat: no-repeat;
    color: #cdd6f4;
    font-family: "JetBrains Mono", monospace;
    font-size: 13px;
}

#body {
    background-color: rgba(24, 24, 37, 0.92);
    border: 2px solid #cba6f7;
    border-radius: 14px;
    padding: 28px 34px;
    box-shadow: 0 12px 32px rgba(17, 17, 27, 0.78);
}

#clock {
    color: #cdd6f4;
    font-size: 38px;
    font-weight: 700;
    margin-bottom: 10px;
}

label {
    color: #bac2de;
    font-weight: 600;
}

entry {
    background-color: #313244;
    color: #cdd6f4;
    border: 1px solid #45475a;
    border-radius: 8px;
    padding: 8px 12px;
    caret-color: #cba6f7;
}

entry:focus {
    border-color: #89b4fa;
    box-shadow: 0 0 0 1px #89b4fa;
}

#command-selector,
combobox button {
    background-color: #313244;
    color: #89b4fa;
    border: 1px solid #45475a;
    border-radius: 8px;
    padding: 6px 10px;
}

button {
    background-color: #313244;
    color: #cdd6f4;
    border: 1px solid #45475a;
    border-radius: 8px;
    padding: 8px 16px;
    font-weight: 700;
}

button:hover {
    background-color: #45475a;
    border-color: #cba6f7;
}

button.suggested-action {
    background-color: #cba6f7;
    color: #1e1e2e;
    border-color: #cba6f7;
}

button.suggested-action:hover {
    background-color: #89b4fa;
    border-color: #89b4fa;
}
RICE_EOF

backup "$C/greetd/environments"
cat > "$C/greetd/environments" <<'RICE_EOF'
start-hyprland
bash
RICE_EOF

backup "$C/greetd/config.toml"
cat > "$C/greetd/config.toml" <<'RICE_EOF'
[terminal]
vt = 1

[default_session]
command = "env GTK_THEME=Adwaita:dark cage -s -- gtkgreet -s /etc/greetd/gtkgreet.css -c start-hyprland"
user = "_greetd"
RICE_EOF

cat > "$HOME/.local/bin/apply-greeter" <<'AG_EOF'
#!/usr/bin/env bash
set -euo pipefail
C="$HOME/.config/greetd"
echo "Installing/updating Catppuccin Mocha boot login screen (cage + gtkgreet)..."
if ! command -v gtkgreet >/dev/null 2>&1 || ! command -v cage >/dev/null 2>&1; then
    sudo apt-get update -qq
    sudo apt-get install -y greetd gtkgreet cage
fi
sudo mkdir -p /etc/greetd
if [ -f /etc/greetd/config.toml ]; then
    sudo cp /etc/greetd/config.toml "/etc/greetd/config.toml.bak-$(date +%s)"
fi
sudo install -m 0644 "$C/gtkgreet.css" /etc/greetd/gtkgreet.css
sudo install -m 0644 "$C/environments" /etc/greetd/environments
if [ -f "$HOME/Pictures/wall.png" ]; then
    sudo install -m 0644 "$HOME/Pictures/wall.png" /etc/greetd/wall.png
else
    sudo sed -i 's|background-image: url("/etc/greetd/wall.png");|/* wall.png not found yet */|' /etc/greetd/gtkgreet.css
fi
GREETD_USER="_greetd"
if [ -f /etc/greetd/config.toml ]; then
    detected=$(grep -m1 -E '^\s*user\s*=' /etc/greetd/config.toml | sed -E 's/.*=\s*"([^"]+)".*/\1/' || true)
    [ -n "$detected" ] && GREETD_USER="$detected"
fi
sudo tee /etc/greetd/config.toml >/dev/null <<EOF
[terminal]
vt = 1

[default_session]
command = "env GTK_THEME=Adwaita:dark cage -s -- gtkgreet -s /etc/greetd/gtkgreet.css -c start-hyprland"
user = "${GREETD_USER}"
EOF
sudo systemctl enable greetd
echo "Catppuccin Mocha boot login screen installed to /etc/greetd."
AG_EOF
chmod +x "$HOME/.local/bin/apply-greeter"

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

# ---- GTK 3 & GTK 4 settings (Papirus-Dark icons + dark theme immediately) ----
for d in "$C/gtk-3.0" "$C/gtk-4.0"; do
    mkdir -p "$d"
    backup "$d/settings.ini"
    cat > "$d/settings.ini" <<'GTK_EOF'
[Settings]
gtk-application-prefer-dark-theme=1
gtk-theme-name=Adwaita-dark
gtk-icon-theme-name=Papirus-Dark
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
GTK_EOF
done
if [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
    "$HOME/.local/bin/apply-theme" >/dev/null 2>&1 || true
fi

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
if [ -x /usr/bin/python3 ]; then
    /usr/bin/python3 -c 'import gi' 2>/dev/null || missing="$missing python3-gi"
    /usr/bin/python3 -c 'import gi; gi.require_version("Gtk","4.0"); from gi.repository import Gtk' 2>/dev/null || missing="$missing gir1.2-gtk-4.0"
    /usr/bin/python3 -c 'import gi; gi.require_version("Gtk4LayerShell","1.0"); from gi.repository import Gtk4LayerShell' 2>/dev/null || missing="$missing gir1.2-gtk4layershell-1.0"
else
    missing="$missing python3"
fi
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

if [ -t 0 ]; then
    if ! command -v gtkgreet >/dev/null 2>&1 || ! command -v cage >/dev/null 2>&1 || [ ! -f /etc/greetd/gtkgreet.css ] || ! cmp -s "$C/greetd/gtkgreet.css" /etc/greetd/gtkgreet.css; then
        printf "Install/update Catppuccin Mocha boot login screen (cage + gtkgreet) into /etc/greetd? [Y/n] "
        read -r ans || true
        case "${ans:-Y}" in
            [Yy]*|"") "$HOME/.local/bin/apply-greeter" || echo "Skipped /etc/greetd setup; run ~/.local/bin/apply-greeter anytime." ;;
            *) echo "Skipped /etc/greetd setup; run ~/.local/bin/apply-greeter anytime." ;;
        esac
    fi
else
    echo "Run ~/.local/bin/apply-greeter to install the Catppuccin Mocha boot login screen into /etc/greetd."
fi

echo "Done. Now reboot: sudo reboot"
