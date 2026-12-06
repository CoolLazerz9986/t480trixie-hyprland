#!/usr/bin/env bash
# Writes the Hyprland rice into ~/.config. Run as your normal user: bash rice-setup.sh
# Variant: Enhanced (rice-setup(8).sh — cage+gtkgreet + minimal blurred hyprlock)
# Accent: #cba6f7 (203, 166, 247) · Secondary: #89b4fa · Scale: 1.25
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
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1.25 })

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
    hl.exec_cmd("sh -c 'command -v opensnitch-ui >/dev/null 2>&1 && sleep 2 && exec env QT_QPA_PLATFORMTHEME=qt5ct opensnitch-ui'")
    hl.exec_cmd("sh -c 'if [ -f ~/Pictures/wall.png ]; then exec swaybg -i ~/Pictures/wall.png -m fit -c \"#1e1e2e\"; elif [ -f ~/Pictures/wall.jpg ]; then exec swaybg -i ~/Pictures/wall.jpg -m fill -c \"#1e1e2e\"; elif [ -f ~/Pictures/wall.jpeg ]; then exec swaybg -i ~/Pictures/wall.jpeg -m fill -c \"#1e1e2e\"; else exec swaybg -c \"#1e1e2e\"; fi'")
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

hl.layer_rule({ match = { namespace = "power-menu" }, no_anim = true })
hl.layer_rule({ match = { namespace = "alttab" }, no_anim = true })

-- OpenSnitch (Qt UI, class "opensnitch_ui"): never tile its windows.
hl.window_rule({ name = "opensnitch-float", match = { class = "^(opensnitch_ui)$" }, float = true })
-- The connection prompt (title "OpenSnitch"): keep its own compact size, park it
-- top-right under waybar and show it on every workspace. The stats window
-- ("OpenSnitch Network Statistics") does not match and just floats normally.
-- Fallback if the corner placement misbehaves: replace `move = ...` with `center = true`.
hl.window_rule({
    name = "opensnitch-prompt",
    match = { class = "^(opensnitch_ui)$", title = "^OpenSnitch( v[0-9.]+)?$" },
    float = true,
    pin = true,
    move = { "monitor_w - window_w - 14", 52 },
})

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
hl.bind(mod .. " + V", hl.dsp.exec_cmd("sh -c 'sel=$(cliphist list | fuzzel --dmenu) && [ -n \"$sel\" ] && printf \"%s\\n\" \"$sel\" | cliphist decode | wl-copy'"))
hl.bind("Print", hl.dsp.exec_cmd("sh -c 'mkdir -p \"$HOME/Pictures/Screenshots\" && grim \"$HOME/Pictures/Screenshots/$(date +%F_%H-%M-%S).png\"'"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd("sh -c 'g=$(slurp) && [ -n \"$g\" ] && grim -g \"$g\" - | wl-copy'"))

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

-- Alt + Tab like Windows: hold Alt, tap Tab to move through windows (MRU first)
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
    for _, esc in ipairs({ "Escape", "ALT + Escape", "ALT + SHIFT + Escape" }) do
        hl.bind(esc, function()
            hl.dispatch(at("cancel"))
            hl.dispatch(hl.dsp.submap("reset"))
        end)
    end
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
hl.bind(mod .. " + ALT + S", hl.dsp.exec_cmd("sh -c 'g=$(slurp) && [ -n \"$g\" ] && mkdir -p \"$HOME/Pictures/Screenshots\" && grim -g \"$g\" \"$HOME/Pictures/Screenshots/$(date +%F_%H-%M-%S).png\"'"))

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
[ "$(printf '%s\n' "$clients" | jq 'length')" -gt 0 ] || exit 0
idx=$(printf '%s\n' "$clients" \
  | jq -r '
      def trunc($n): if length > $n then .[0:($n - 3)] + "..." else . end;
      .[]
      | (.class // "window") as $cls
      | (.title // "" | gsub("[\t\n]"; " ")) as $title
      | "[\(.workspace.name)] \($title | trunc(38))\u0000icon\u001f\($cls | ascii_downcase)"' \
  | fuzzel --dmenu --index --width=48 --prompt "window ")
[[ "$idx" =~ ^[0-9]+$ ]] || exit 0
addr=$(printf '%s\n' "$clients" | jq -r ".[$idx].address // empty")
[ -n "$addr" ] || exit 0
hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })"
SW_EOF
chmod +x "$HOME/.local/bin/window-switcher"

# Alt + Tab daemon (GTK4 + gtk4-layer-shell): persistent 0%-CPU background overlay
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

RUNTIME = os.environ.get("XDG_RUNTIME_DIR") or f"/tmp/alttab-{os.getuid()}"
os.makedirs(RUNTIME, mode=0o700, exist_ok=True)
FIFO = os.path.join(RUNTIME, "alttab.fifo")
LOCK = os.path.join(RUNTIME, "alttab-daemon.lock")

_lock_fd = open(LOCK, "w")
try:
    fcntl.flock(_lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
except OSError:
    raise SystemExit(0)

CSS = """
window.alttab-win,
window.alttab-win.background { background-color: transparent; background-image: none; box-shadow: none; }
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
dir="${XDG_RUNTIME_DIR:-/tmp/alttab-$(id -u)}"
mkdir -p "$dir" && chmod 700 "$dir" 2>/dev/null || true
fifo="$dir/alttab.fifo"
lock="$dir/alttab-daemon.lock"
if [ ! -e "$lock" ] || ( exec 8<"$lock" && flock -n 8 ); then
    rm -f "$fifo"
    setsid "$HOME/.local/bin/alttab-daemon" >"$dir/alttab-daemon.log" 2>&1 </dev/null &
fi
for _ in $(seq 1 40); do [ -p "$fifo" ] && break; sleep 0.025; done
if [ ! -p "$fifo" ]; then
    echo "alttab-daemon failed to start. Log ($dir/alttab-daemon.log):" >&2
    cat "$dir/alttab-daemon.log" >&2 || true
    exit 1
fi
timeout 1 sh -c 'printf "%s\n" "$1" > "$2"' _ "${1:-next}" "$fifo"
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
    for _ in $(seq 1 20); do
        pgrep -f "$HOME/.local/bin/alttab-daemon" >/dev/null || break
        sleep 0.05
    done
    runtime_dir="${XDG_RUNTIME_DIR:-/tmp/alttab-$(id -u)}"
    rm -f "$runtime_dir/alttab.fifo"
    setsid "$HOME/.local/bin/alttab-daemon" >"$runtime_dir/alttab-daemon.log" 2>&1 </dev/null &
    pkill -f "$HOME/.local/bin/battery-notify" 2>/dev/null || true
    setsid "$HOME/.local/bin/battery-notify" >/dev/null 2>&1 </dev/null &
    pkill -x swaybg 2>/dev/null || true
    setsid sh -c 'if [ -f ~/Pictures/wall.png ]; then exec swaybg -i ~/Pictures/wall.png -m fit -c "#1e1e2e"; elif [ -f ~/Pictures/wall.jpg ]; then exec swaybg -i ~/Pictures/wall.jpg -m fill -c "#1e1e2e"; elif [ -f ~/Pictures/wall.jpeg ]; then exec swaybg -i ~/Pictures/wall.jpeg -m fill -c "#1e1e2e"; else exec swaybg -c "#1e1e2e"; fi' >/dev/null 2>&1 </dev/null &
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
    hide_cursor = true
    grace = 0
}

background {
    monitor =
    path = screenshot
    color = rgb(1e1e2e)
    blur_passes = 3
    blur_size = 6
    noise = 0.0117
    contrast = 0.9200
    brightness = 0.5800
    vibrancy = 0.1600
}

label {
    monitor =
    text = cmd[update:60000] date +"%A, %d %B %Y"
    color = rgb(cba6f7)
    font_size = 16
    font_family = JetBrains Mono
    position = 0, 148
    halign = center
    valign = center
    shadow_passes = 2
    shadow_size = 4
    shadow_color = rgba(17, 17, 27, 0.65)
}

label {
    monitor =
    text = $TIME
    color = rgb(cdd6f4)
    font_size = 96
    font_family = JetBrains Mono Bold
    position = 0, 72
    halign = center
    valign = center
    shadow_passes = 2
    shadow_size = 8
    shadow_color = rgba(17, 17, 27, 0.72)
}

input-field {
    monitor =
    size = 260, 44
    outline_thickness = 2
    rounding = 12
    dots_size = 0.24
    dots_spacing = 0.30
    dots_center = true
    outer_color = rgb(cba6f7)
    inner_color = rgba(24, 24, 37, 0.72)
    font_color = rgb(205, 214, 244)
    check_color = rgb(249, 226, 175)
    fail_color = rgb(243, 139, 168)
    fail_text = <i>$FAIL ($ATTEMPTS)</i>
    fade_on_empty = true
    fade_timeout = 1200
    placeholder_text = Password
    position = 0, -110
    halign = center
    valign = center
    shadow_passes = 2
    shadow_size = 6
    shadow_color = rgba(17, 17, 27, 0.55)
}
RICE_EOF

# ---- Boot Login / Greeter (greetd + cage + gtkgreet, Catppuccin Mocha) ----
backup "$C/greetd/gtkgreet.css"
cat > "$C/greetd/gtkgreet.css" <<'RICE_EOF'
/* Catppuccin Mocha — Mocha Card theme for gtkgreet 0.8 (GTK 3.24) */
window,
window.background {
    background-color: #1e1e2e;
    background-image: linear-gradient(180deg, rgba(30, 30, 46, 0.56), rgba(17, 17, 27, 0.74)), url("file:///etc/greetd/wall.png");
    background-size: 100% 100%, cover;
    background-position: center, center;
    background-repeat: no-repeat, no-repeat;
    color: #cdd6f4;
    font-family: "JetBrains Mono", monospace;
    font-size: 13px;
}

/* Strip stock Adwaita gradients, shadows, and dashed focus rings */
entry,
button,
combobox,
combobox button,
menu,
menuitem {
    background-image: none;
    text-shadow: none;
    -gtk-icon-shadow: none;
    outline-style: none;
}

/* Collapse GTK3 client-side titlebar/headerbar ("gtkgreet"/"greetd") at top of screen */
headerbar,
.titlebar,
.default-decoration {
    min-height: 0px;
    padding: 0px;
    margin: 0px;
    border: none;
    background-color: transparent;
    background-image: none;
    box-shadow: none;
    color: transparent;
    opacity: 0;
}

headerbar button.titlebutton,
.titlebar button.titlebutton,
.default-decoration .titlebutton {
    min-height: 0px;
    min-width: 0px;
    padding: 0px;
    margin: 0px;
    border: none;
    background-color: transparent;
    background-image: none;
    opacity: 0;
}

/* Top-center gtkgreet 0.8 clock */
#clock,
label#clock {
    color: #cdd6f4;
    font-size: 52px;
    font-weight: 700;
    margin: 48px 0 0 0;
    padding: 0;
    text-shadow: 0 6px 24px rgba(17, 17, 27, 0.72);
}

/* Centered login card — solid 2px border matches fuzzel, mako & alttab-daemon cleanly in GTK3 */
box#body {
    background-color: rgba(24, 24, 37, 0.92);
    background-image: none;
    color: #cdd6f4;
    border: 2px solid #cba6f7;
    border-radius: 14px;
    padding: 32px 38px;
    min-width: 360px;
    box-shadow: 0 20px 52px rgba(17, 17, 27, 0.72);
}

/* Scope prompt labels so button, combobox, menuitem, and clock labels stay clean & centered */
box#body grid > label {
    color: #bac2de;
    font-size: 12px;
    font-weight: 500;
    margin: 0 12px 0 0;
}

box#body button label,
box#body combobox label,
menu menuitem label {
    margin: 0;
    padding: 0;
}

#error,
label.error {
    color: #f38ba8;
    font-size: 12px;
    font-weight: 500;
    margin: 6px 0 0 0;
}

/* Text / password input fields */
entry {
    background-color: #313244;
    color: #cdd6f4;
    border: 2px solid #45475a;
    border-radius: 10px;
    padding: 8px 13px;
    margin: 4px 0;
    min-height: 22px;
    min-width: 240px;
    caret-color: #cba6f7;
    box-shadow: none;
    transition: all 150ms ease;
}

entry:focus {
    background-color: #313244;
    border-color: #cba6f7;
    box-shadow: 0 0 0 1px rgba(203, 166, 247, 0.25);
}

entry selection {
    background-color: #cba6f7;
    color: #11111b;
}

/* Secondary ghost button (Cancel) */
box#body button {
    background-color: transparent;
    color: #a6adc8;
    border: 2px solid #45475a;
    border-radius: 10px;
    padding: 7px 16px;
    margin: 10px 0 0 8px;
    min-height: 22px;
    font-weight: 600;
    box-shadow: none;
    transition: all 150ms ease;
}

box#body button:hover {
    background-color: #313244;
    border-color: #6c7086;
    color: #cdd6f4;
}

box#body button:active {
    background-color: #45475a;
    color: #cdd6f4;
}

box#body button:disabled {
    opacity: 0.45;
}

/* Primary accent button (Log in) — explicit label rule overrides Adwaita dark defaults */
box#body button.suggested-action {
    background-color: #cba6f7;
    color: #1e1e2e;
    border: 2px solid #cba6f7;
    font-weight: 700;
}

box#body button.suggested-action label {
    color: #1e1e2e;
    font-weight: 700;
}

box#body button.suggested-action:hover {
    background-color: #f5c2e7;
    border-color: #f5c2e7;
    color: #1e1e2e;
}

box#body button.suggested-action:hover label {
    color: #1e1e2e;
}

box#body button.suggested-action:active {
    background-color: #89b4fa;
    border-color: #89b4fa;
    color: #1e1e2e;
}

/* Session/Command combobox (defined after box#body button so arrow button keeps margin: 0) */
box#body combobox,
box#body #command-selector {
    background-color: transparent;
    border: none;
    padding: 0;
    margin: 4px 0;
    box-shadow: none;
}

box#body combobox box.linked {
    background-color: transparent;
    border: none;
    padding: 0;
    margin: 0;
}

box#body combobox button.combo {
    background-color: #313244;
    color: #89b4fa;
    border: 2px solid #45475a;
    border-radius: 10px;
    padding: 7px 12px;
    margin: 0;
    min-height: 22px;
    font-weight: 500;
    box-shadow: none;
    transition: all 150ms ease;
}

/* Seamless join when gtkgreet uses GtkComboBoxText with entry */
box#body combobox entry.combo {
    color: #89b4fa;
    font-weight: 500;
    border-top-right-radius: 0;
    border-bottom-right-radius: 0;
    border-right-width: 0;
    margin: 0;
    min-width: 204px;
}

box#body combobox entry.combo + button.combo {
    border-top-left-radius: 0;
    border-bottom-left-radius: 0;
    border-left-width: 1px;
    padding: 7px 10px;
    min-width: 18px;
}

box#body combobox entry.combo:focus {
    border-color: #cba6f7;
}

box#body combobox entry.combo:focus + button.combo,
box#body combobox button.combo:hover,
box#body combobox button.combo:checked {
    background-color: #45475a;
    border-color: #cba6f7;
    color: #cdd6f4;
}

box#body combobox arrow {
    color: #cba6f7;
    min-width: 14px;
    min-height: 14px;
}

/* Dropdown session popup menu */
menu,
.context-menu {
    background-color: #1e1e2e;
    border: 2px solid #cba6f7;
    border-radius: 10px;
    padding: 4px;
    box-shadow: 0 12px 32px rgba(17, 17, 27, 0.72);
}

menuitem {
    color: #cdd6f4;
    border-radius: 8px;
    padding: 7px 12px;
    margin: 0;
}

menuitem:hover {
    background-color: #45475a;
    color: #cba6f7;
    font-weight: 600;
}
RICE_EOF

backup "$C/greetd/environments"
cat > "$C/greetd/environments" <<'RICE_EOF'
start-hyprland
bash
RICE_EOF

backup "$C/greetd/launch-greeter"
cat > "$C/greetd/launch-greeter" <<'RICE_EOF'
#!/bin/sh
export GTK_THEME="Adwaita:dark"
export XDG_CONFIG_HOME="/etc/greetd"
export XCURSOR_THEME="Adwaita"
export XCURSOR_SIZE="24"
exec gtkgreet -s /etc/greetd/gtkgreet.css
RICE_EOF
chmod +x "$C/greetd/launch-greeter"

backup "$C/greetd/config.toml"
cat > "$C/greetd/config.toml" <<'RICE_EOF'
[terminal]
vt = 1

[default_session]
command = "cage -s -d -- /etc/greetd/launch-greeter"
user = "_greetd"
RICE_EOF

cat > "$HOME/.local/bin/apply-greeter" <<'AG_EOF'
#!/usr/bin/env bash
set -euo pipefail
C="$HOME/.config/greetd"
echo "Installing/updating Catppuccin Mocha boot login screen (cage + gtkgreet)..."
pkgs=()
command -v greetd >/dev/null 2>&1 || pkgs+=(greetd)
command -v gtkgreet >/dev/null 2>&1 || pkgs+=(gtkgreet)
command -v cage >/dev/null 2>&1 || pkgs+=(cage)
if command -v fc-list >/dev/null 2>&1 && ! fc-list | grep -qi "JetBrains Mono"; then
    pkgs+=(fonts-jetbrains-mono)
fi
if [ "${#pkgs[@]}" -gt 0 ]; then
    sudo apt-get update -qq
    sudo apt-get install -y "${pkgs[@]}"
fi
sudo install -d -m 0755 /etc/greetd /etc/greetd/gtk-3.0
if [ -f /etc/greetd/config.toml ]; then
    sudo cp /etc/greetd/config.toml "/etc/greetd/config.toml.bak-$(date +%s)"
fi
sudo install -m 0644 "$C/gtkgreet.css" /etc/greetd/gtkgreet.css
sudo install -m 0644 "$C/environments" /etc/greetd/environments
if [ -x /usr/local/bin/start-hyprland-quiet ]; then
    { echo "start-hyprland-quiet"; cat "$C/environments"; } | sudo tee /etc/greetd/environments >/dev/null
    sudo chmod 0644 /etc/greetd/environments
fi
sudo install -m 0755 "$C/launch-greeter" /etc/greetd/launch-greeter
sudo tee /etc/greetd/gtk-3.0/settings.ini >/dev/null <<'GTKINI_EOF'
[Settings]
gtk-application-prefer-dark-theme=1
gtk-theme-name=Adwaita-dark
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=JetBrains Mono 11
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-decoration-layout=
GTKINI_EOF
sudo chmod 0644 /etc/greetd/gtk-3.0/settings.ini
sudo rm -f /etc/greetd/wall.png /etc/greetd/wall.jpg /etc/greetd/wall.jpeg
wall_installed=""
for ext in png jpg jpeg; do
    if [ -f "$HOME/Pictures/wall.${ext}" ]; then
        sudo install -m 0644 "$HOME/Pictures/wall.${ext}" "/etc/greetd/wall.${ext}"
        wall_installed="/etc/greetd/wall.${ext}"
        break
    fi
done
if [ -n "$wall_installed" ]; then
    sudo sed -i "s|file:///etc/greetd/wall\\.png|file://${wall_installed}|g" /etc/greetd/gtkgreet.css
else
    sudo sed -i 's|, url("file:///etc/greetd/wall\.png")||g' /etc/greetd/gtkgreet.css
    sudo sed -i 's|background-size: 100% 100%, cover;|background-size: 100% 100%;|g' /etc/greetd/gtkgreet.css
    sudo sed -i 's|background-position: center, center;|background-position: center;|g' /etc/greetd/gtkgreet.css
    sudo sed -i 's|background-repeat: no-repeat, no-repeat;|background-repeat: no-repeat;|g' /etc/greetd/gtkgreet.css
fi
GREETD_USER="_greetd"
if [ -f /etc/greetd/config.toml ]; then
    detected=$(grep -m1 -E '^\s*user\s*=\s*"[^"]+"' /etc/greetd/config.toml | sed -E 's/.*=\s*"([^"]+)".*/\1/' || true)
    if [ -n "$detected" ] && id "$detected" >/dev/null 2>&1; then
        GREETD_USER="$detected"
    fi
fi
if ! id "$GREETD_USER" >/dev/null 2>&1 && id greeter >/dev/null 2>&1; then
    GREETD_USER="greeter"
fi
sudo tee /etc/greetd/config.toml >/dev/null <<EOF
[terminal]
vt = 1

[default_session]
command = "cage -s -d -- /etc/greetd/launch-greeter"
user = "${GREETD_USER}"
EOF
sudo chmod 0644 /etc/greetd/config.toml
if [ -x /usr/bin/python3 ] && /usr/bin/python3 -c 'import gi; gi.require_version("Gtk","3.0"); from gi.repository import Gtk' 2>/dev/null; then
    /usr/bin/python3 - <<'PY_EOF' || echo "Warning: GTK3 reported a CSS parsing issue above."
import gi, sys
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk
errors = []
p = Gtk.CssProvider()
p.connect("parsing-error", lambda _p, sec, err: errors.append(f"line {sec.get_start_line()+1}: {err.message}"))
try:
    p.load_from_path("/etc/greetd/gtkgreet.css")
except Exception as exc:
    errors.append(str(exc))
if errors:
    for e in errors:
        print("GTK3 CSS error:", e, file=sys.stderr)
    sys.exit(1)
print("GTK3 CSS syntax verified OK.")
PY_EOF
fi
if [ -f /etc/systemd/system/greetd.service.d/plymouth.conf ] && grep -q 'Conflicts=plymouth-quit.service' /etc/systemd/system/greetd.service.d/plymouth.conf; then
    sudo rm -f /etc/systemd/system/greetd.service.d/plymouth.conf
    sudo rmdir --ignore-fail-on-non-empty /etc/systemd/system/greetd.service.d 2>/dev/null || true
    sudo systemctl daemon-reload
fi
sudo systemctl enable greetd
echo "Catppuccin Mocha boot login screen installed to /etc/greetd (wallpaper: ${wall_installed:-solid #1e1e2e})."
echo "Test inside Hyprland without rebooting:"
echo "  XDG_CONFIG_HOME=/etc/greetd GTK_THEME=Adwaita:dark gtkgreet -s /etc/greetd/gtkgreet.css"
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
case "${1:-} ${2:-}" in
  "volume up")       wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ ;;
  "volume down")     wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
  "volume mute")     wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
  "mic mute")        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
  "brightness up")   brightnessctl -q set 5%+ ;;
  "brightness down") brightnessctl -q set 5%- ;;
esac
case "${1:-}" in
  volume)
    out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null) || exit 0
    vol=$(LC_ALL=C awk '{printf "%.0f", $2*100}' <<<"$out")
    if [[ "$out" == *MUTED* ]]; then pop "Volume muted" 0; elif [[ "$vol" =~ ^[0-9]+$ ]]; then pop "Volume ${vol}%" "$vol"; fi ;;
  mic)
    out=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null) || exit 0
    if [[ "$out" == *MUTED* ]]; then pop "Microphone muted" 0; else pop "Microphone on" 100; fi ;;
  brightness)
    pct=$(brightnessctl -m 2>/dev/null | cut -d, -f4 | tr -d %)
    [[ "$pct" =~ ^[0-9]+$ ]] && pop "Brightness ${pct}%" "$pct" ;;
esac
OSD_EOF

backup "$HOME/.local/bin/battery-notify"
cat > "$HOME/.local/bin/battery-notify" <<'BAT_EOF'
#!/usr/bin/env bash
# Warns at 15% and 5% (average of both T480 batteries). Does not auto-suspend.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/battery-notify-$(id -u).lock"
flock -n 9 || exit 0
level=0
while true; do
  total=0; n=0; on_ac=0
  for ac in /sys/class/power_supply/AC*/online /sys/class/power_supply/ADP*/online; do
    [ -r "$ac" ] || continue
    [ "$(<"$ac")" = "1" ] && on_ac=1
  done
  for b in /sys/class/power_supply/BAT*; do
    [ -r "$b/capacity" ] || continue
    total=$((total + $(<"$b/capacity"))); n=$((n + 1))
    [ -r "$b/status" ] && [ "$(<"$b/status")" = "Charging" ] && on_ac=1
  done
  if [ "$n" -gt 0 ]; then
    pct=$((total / n))
    if [ "$on_ac" = 1 ] || [ "$pct" -gt 20 ]; then
      level=0
    elif [ "$pct" -le 5 ] && [ "$level" -lt 2 ]; then
      notify-send -u critical "Battery critical" "${pct}% left. Plug in now."; level=2
    elif [ "$pct" -le 15 ] && [ "$level" -lt 1 ]; then
      notify-send "Battery low" "${pct}% left."; level=1
    fi
  fi
  sleep 60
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
command -v wf-recorder >/dev/null || { notify-send -u critical "Recording failed" "wf-recorder is not installed"; exit 1; }
mkdir -p "$HOME/Videos"
out="$HOME/Videos/rec-$(date +%F_%H-%M-%S).mp4"
if [ "${1:-}" = "full" ]; then
  notify-send "Recording started" "Press the same keys to stop"
  wf-recorder -f "$out"
else
  region=$(slurp) && [ -n "$region" ] || exit 0
  notify-send "Recording started" "Press the same keys to stop"
  wf-recorder -g "$region" -f "$out"
fi
REC_EOF

backup "$HOME/.local/bin/power-menu"
cat > "$HOME/.local/bin/power-menu" <<'PWR_EOF'
#!/usr/bin/python3
"""Minimal Catppuccin Mocha power dock (GTK4 + gtk4-layer-shell).

Reuses the exact GTK4/layer-shell stack already installed for alttab-daemon.
Press Super+X again (or Esc / q / click backdrop) to dismiss.
Shortcuts: l Lock · s Suspend · e Log out · r Reboot · p Shut down
Automatically falls back to tight fuzzel (--lines=5) if layer-shell is absent.
"""
from ctypes import CDLL, RTLD_GLOBAL
import ctypes.util
import glob
import os
import pwd
import signal
import subprocess
import sys
import time


def _current_user():
    return os.environ.get("USER") or pwd.getpwuid(os.getuid()).pw_name


def _logout_cmd():
    if os.environ.get("HYPRLAND_INSTANCE_SIGNATURE"):
        return ["hyprctl", "dispatch", "hl.dsp.exit()"]
    return ["loginctl", "terminate-user", _current_user()]


def _fallback_fuzzel():
    try:
        p = subprocess.run(
            ["fuzzel", "--dmenu", "--lines=5", "--width=22", "--prompt", "power "],
            input="Lock\nSuspend\nLog out\nReboot\nShut down\n",
            text=True,
            capture_output=True,
        )
    except FileNotFoundError:
        return None
    choice = p.stdout.strip()
    if choice == "Lock":
        return ["loginctl", "lock-session"]
    if choice == "Suspend":
        return ["systemctl", "suspend"]
    if choice == "Log out":
        return _logout_cmd()
    if choice in ("Reboot", "Shut down"):
        c = subprocess.run(
            ["fuzzel", "--dmenu", "--lines=2", "--width=22", "--prompt", f"{choice}? "],
            input="No\nYes\n",
            text=True,
            capture_output=True,
        )
        if c.stdout.strip() == "Yes":
            return ["systemctl", "reboot" if choice == "Reboot" else "poweroff"]
    return None


def _run_cmd(cmd):
    if not cmd:
        return
    # Give Hyprland a moment to unmap the overlay before hyprlock captures screenshot
    if cmd[:2] == ["loginctl", "lock-session"]:
        time.sleep(0.15)
    subprocess.Popen(
        cmd,
        start_new_session=True,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


# Single-instance toggle: running power-menu while open dismisses it
_runtime = os.environ.get("XDG_RUNTIME_DIR") or f"/tmp/power-menu-{os.getuid()}"
os.makedirs(_runtime, mode=0o700, exist_ok=True)
_pid_file = os.path.join(_runtime, "power-menu.pid")
_my_pid = os.getpid()

if os.path.exists(_pid_file):
    try:
        with open(_pid_file, "r", encoding="utf-8") as _pf:
            _old = int(_pf.read().strip())
        if _old != _my_pid:
            with open(f"/proc/{_old}/cmdline", "rb") as _cf:
                if b"power-menu" in _cf.read():
                    os.kill(_old, signal.SIGTERM)
                    raise SystemExit(0)
    except (OSError, ValueError):
        pass

# Preload libgtk4-layer-shell before importing gi (required for Wayland interposition)
_loaded = False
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
    except OSError:
        continue

if not _loaded:
    _run_cmd(_fallback_fuzzel())
    raise SystemExit(0)

try:
    import gi
    gi.require_version("Gtk", "4.0")
    gi.require_version("Gtk4LayerShell", "1.0")
    from gi.repository import Gdk, GLib, Gtk, Gtk4LayerShell as LayerShell
except (ImportError, ValueError):
    _run_cmd(_fallback_fuzzel())
    raise SystemExit(0)


CSS = """
window.pwr-win,
window.pwr-win.background {
  background-color: transparent;
  background-image: none;
  box-shadow: none;
}
.pwr-backdrop {
  background-color: rgba(17, 17, 27, 0.34);
}
box.pwr-dock {
  background-color: rgba(24, 24, 37, 0.80);
  border: 2px solid #cba6f7;
  border-radius: 14px;
  padding: 12px;
  box-shadow: 0 20px 56px rgba(17, 17, 27, 0.56);
}
button.pwr-tile {
  background-image: none;
  box-shadow: none;
  background-color: rgba(49, 50, 68, 0.34);
  border: 1.5px solid transparent;
  border-radius: 10px;
  padding: 14px 8px 10px 8px;
  min-width: 96px;
  min-height: 92px;
  outline-style: none;
  transition: background-color 120ms ease, border-color 120ms ease;
}
button.pwr-tile:hover,
button.pwr-tile.selected {
  background-color: rgba(49, 50, 68, 0.78);
  border-color: #cba6f7;
}
button.pwr-tile.warn:hover,
button.pwr-tile.warn.selected {
  background-color: rgba(249, 226, 175, 0.12);
  border-color: #f9e2af;
}
button.pwr-tile.danger:hover,
button.pwr-tile.danger.selected {
  background-color: rgba(243, 139, 168, 0.13);
  border-color: #f38ba8;
}
.pwr-icon {
  color: #bac2de;
  margin-bottom: 6px;
}
button.pwr-tile:hover .pwr-icon,
button.pwr-tile.selected .pwr-icon {
  color: #cba6f7;
}
button.pwr-tile.warn:hover .pwr-icon,
button.pwr-tile.warn.selected .pwr-icon {
  color: #f9e2af;
}
button.pwr-tile.danger:hover .pwr-icon,
button.pwr-tile.danger.selected .pwr-icon {
  color: #f38ba8;
}
label.pwr-label {
  color: #cdd6f4;
  font-family: "JetBrains Mono", monospace;
  font-size: 12px;
  font-weight: 500;
}
label.pwr-key {
  color: #6c7086;
  font-family: "JetBrains Mono", monospace;
  font-size: 10px;
  margin-top: 2px;
}
button.pwr-tile:hover label.pwr-key,
button.pwr-tile.selected label.pwr-key {
  color: #a6adc8;
}
box.pwr-confirm {
  padding: 8px 12px;
}
label.pwr-confirm-title {
  color: #cdd6f4;
  font-family: "JetBrains Mono", monospace;
  font-size: 13px;
  font-weight: 700;
}
.pwr-confirm-icon.warn { color: #f9e2af; }
.pwr-confirm-icon.danger { color: #f38ba8; }
button.pwr-btn {
  background-image: none;
  box-shadow: none;
  background-color: #313244;
  border: 1.5px solid #45475a;
  border-radius: 10px;
  padding: 8px 18px;
  min-width: 108px;
  color: #cdd6f4;
  font-family: "JetBrains Mono", monospace;
  font-size: 12px;
  font-weight: 600;
  outline-style: none;
  transition: background-color 120ms ease, border-color 120ms ease;
}
button.pwr-btn.selected,
button.pwr-btn:hover {
  background-color: #45475a;
  border-color: #cba6f7;
}
button.pwr-btn.warn {
  color: #f9e2af;
  border-color: rgba(249, 226, 175, 0.35);
  background-color: rgba(249, 226, 175, 0.08);
}
button.pwr-btn.warn.selected,
button.pwr-btn.warn:hover {
  background-color: #f9e2af;
  border-color: #f9e2af;
  color: #11111b;
}
button.pwr-btn.danger {
  color: #f38ba8;
  border-color: rgba(243, 139, 168, 0.35);
  background-color: rgba(243, 139, 168, 0.08);
}
button.pwr-btn.danger.selected,
button.pwr-btn.danger:hover {
  background-color: #f38ba8;
  border-color: #f38ba8;
  color: #11111b;
}
"""

ACTIONS = [
    ("Lock", "l", ("system-lock-screen-symbolic", "changes-prevent-symbolic"), "", False,
     lambda: ["loginctl", "lock-session"]),
    ("Suspend", "s", ("weather-clear-night-symbolic", "system-suspend-symbolic", "media-playback-pause-symbolic"), "", False,
     lambda: ["systemctl", "suspend"]),
    ("Log out", "e", ("system-log-out-symbolic", "application-exit-symbolic"), "", False,
     _logout_cmd),
    ("Reboot", "r", ("system-reboot-symbolic", "view-refresh-symbolic"), "warn", True,
     lambda: ["systemctl", "reboot"]),
    ("Shut down", "p", ("system-shutdown-symbolic", "window-close-symbolic"), "danger", True,
     lambda: ["systemctl", "poweroff"]),
]


class PowerMenu:
    def __init__(self, app):
        self.app = app
        self.idx = None
        self.confirm_action = None
        self.confirm_idx = None
        self.pending_cmd = None
        self._closing = False
        self._opacity = 0.0
        self._fade_id = 0
        self.tiles = []

        settings = Gtk.Settings.get_default()
        if settings is not None:
            settings.set_property("gtk-application-prefer-dark-theme", True)
            settings.set_property("gtk-icon-theme-name", "Papirus-Dark")

        display = Gdk.Display.get_default()
        self.icon_theme = Gtk.IconTheme.get_for_display(display)

        provider = Gtk.CssProvider()
        if hasattr(provider, "load_from_string"):
            provider.load_from_string(CSS)
        else:
            provider.load_from_data(CSS.encode("utf-8"))
        Gtk.StyleContext.add_provider_for_display(
            display, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )

        self.win = Gtk.Window(application=app)
        self.win.add_css_class("pwr-win")
        self.win.set_decorated(False)
        # Keep resizable=True (default) when all 4 layer-shell edges are anchored so
        # GTK4 accepts the compositor's fullscreen configure size instead of clamping
        # to dock dimensions and snapping into a corner or flashing on map.

        LayerShell.init_for_window(self.win)
        LayerShell.set_layer(self.win, LayerShell.Layer.OVERLAY)
        LayerShell.set_keyboard_mode(self.win, LayerShell.KeyboardMode.EXCLUSIVE)
        LayerShell.set_namespace(self.win, "power-menu")
        LayerShell.set_exclusive_zone(self.win, -1)
        for edge in (
            LayerShell.Edge.TOP,
            LayerShell.Edge.BOTTOM,
            LayerShell.Edge.LEFT,
            LayerShell.Edge.RIGHT,
        ):
            LayerShell.set_anchor(self.win, edge, True)

        self.backdrop = Gtk.CenterBox(orientation=Gtk.Orientation.VERTICAL)
        self.backdrop.add_css_class("pwr-backdrop")
        self.backdrop.set_hexpand(True)
        self.backdrop.set_vexpand(True)

        self.dock = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        self.dock.add_css_class("pwr-dock")
        self.dock.set_halign(Gtk.Align.CENTER)
        self.dock.set_valign(Gtk.Align.CENTER)
        self.dock.set_hexpand(False)
        self.dock.set_vexpand(False)

        self.stack = Gtk.Stack()
        self.stack.set_hhomogeneous(False)
        self.stack.set_vhomogeneous(False)
        self.stack.set_transition_type(Gtk.StackTransitionType.CROSSFADE)
        self.stack.set_transition_duration(110)

        # Page 1: compact 5-tile horizontal row
        row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        for i, (label, key, icons, tone, _confirm, _cmd_fn) in enumerate(ACTIONS):
            btn = Gtk.Button()
            btn.add_css_class("pwr-tile")
            if tone:
                btn.add_css_class(tone)
            btn.set_focusable(False)

            inner = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
            inner.set_halign(Gtk.Align.CENTER)
            inner.set_valign(Gtk.Align.CENTER)

            icon_w = self._make_icon(icons, key.upper(), 26)
            icon_w.add_css_class("pwr-icon")
            inner.append(icon_w)

            lbl = Gtk.Label(label=label)
            lbl.add_css_class("pwr-label")
            inner.append(lbl)

            hint = Gtk.Label(label=key)
            hint.add_css_class("pwr-key")
            inner.append(hint)

            btn.set_child(inner)
            btn.connect("clicked", lambda _b, idx=i: self._trigger(idx))

            motion = Gtk.EventControllerMotion()
            motion.connect("enter", lambda _m, _x, _y, idx=i: self._select(idx))
            motion.connect("leave", lambda _m, idx=i: self._leave_tile(idx))
            btn.add_controller(motion)

            row.append(btn)
            self.tiles.append(btn)

        self.stack.add_named(row, "menu")

        # Page 2: compact inline confirmation (zero empty rows)
        confirm_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=14)
        confirm_box.add_css_class("pwr-confirm")
        confirm_box.set_halign(Gtk.Align.CENTER)

        header = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        header.set_halign(Gtk.Align.CENTER)
        self.confirm_icon_slot = Gtk.Box()
        self.confirm_title = Gtk.Label(label="")
        self.confirm_title.add_css_class("pwr-confirm-title")
        header.append(self.confirm_icon_slot)
        header.append(self.confirm_title)
        confirm_box.append(header)

        btn_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        btn_row.set_halign(Gtk.Align.CENTER)

        self.cancel_btn = Gtk.Button(label="Cancel")
        self.cancel_btn.add_css_class("pwr-btn")
        self.cancel_btn.set_focusable(False)
        self.cancel_btn.connect("clicked", lambda _b: self._leave_confirm())
        cm0 = Gtk.EventControllerMotion()
        cm0.connect("enter", lambda _m, _x, _y: self._select_confirm(0))
        cm0.connect("leave", lambda _m: self._leave_confirm_btn(0))
        self.cancel_btn.add_controller(cm0)

        self.ok_btn = Gtk.Button(label="Confirm")
        self.ok_btn.add_css_class("pwr-btn")
        self.ok_btn.set_focusable(False)
        self.ok_btn.connect("clicked", lambda _b: self._finish_confirm())
        cm1 = Gtk.EventControllerMotion()
        cm1.connect("enter", lambda _m, _x, _y: self._select_confirm(1))
        cm1.connect("leave", lambda _m: self._leave_confirm_btn(1))
        self.ok_btn.add_controller(cm1)

        btn_row.append(self.cancel_btn)
        btn_row.append(self.ok_btn)
        confirm_box.append(btn_row)

        self.stack.add_named(confirm_box, "confirm")
        self.dock.append(self.stack)
        self.backdrop.set_center_widget(self.dock)
        self.win.set_child(self.backdrop)

        # Keyboard navigation
        key_ctrl = Gtk.EventControllerKey()
        key_ctrl.connect("key-pressed", self._on_key)
        self.win.add_controller(key_ctrl)

        # Clear highlight whenever pointer leaves the dock area
        dock_motion = Gtk.EventControllerMotion()
        dock_motion.connect("leave", lambda _m: (self._select(None), self._select_confirm(None)))
        self.dock.add_controller(dock_motion)

        # Click outside the centered dock to dismiss
        click_ctrl = Gtk.GestureClick()
        click_ctrl.connect("pressed", self._on_backdrop_click)
        self.win.add_controller(click_ctrl)

        self.backdrop.set_opacity(0.0)
        self.win.present()
        self._start_fade(1.0, 0.14)

    def _make_icon(self, names, fallback_text, size):
        for name in names:
            if self.icon_theme.has_icon(name):
                img = Gtk.Image.new_from_icon_name(name)
                img.set_pixel_size(size)
                return img
        lbl = Gtk.Label(label=fallback_text)
        lbl.set_size_request(size, size)
        return lbl

    def _start_fade(self, target, duration, on_done=None):
        if self._fade_id:
            GLib.source_remove(self._fade_id)
            self._fade_id = 0
        start_op = self._opacity
        if duration <= 0 or abs(target - start_op) < 0.001:
            self._opacity = target
            self.backdrop.set_opacity(target)
            if on_done:
                on_done()
            return
        start_t = time.monotonic()

        def _step():
            t = min(1.0, (time.monotonic() - start_t) / duration)
            eased = 1.0 - (1.0 - t) ** 3
            self._opacity = start_op + (target - start_op) * eased
            self.backdrop.set_opacity(self._opacity)
            if t >= 1.0:
                self._fade_id = 0
                if on_done:
                    on_done()
                return GLib.SOURCE_REMOVE
            return GLib.SOURCE_CONTINUE

        self._fade_id = GLib.timeout_add(16, _step)

    def _select(self, idx):
        if idx is None:
            self.idx = None
            for btn in self.tiles:
                btn.remove_css_class("selected")
            return
        self.idx = idx % len(self.tiles)
        for i, btn in enumerate(self.tiles):
            if i == self.idx:
                btn.add_css_class("selected")
            else:
                btn.remove_css_class("selected")

    def _leave_tile(self, idx):
        if self.idx == idx:
            self._select(None)

    def _select_confirm(self, idx):
        if idx is None:
            self.confirm_idx = None
            self.cancel_btn.remove_css_class("selected")
            self.ok_btn.remove_css_class("selected")
            return
        self.confirm_idx = idx % 2
        if self.confirm_idx == 0:
            self.cancel_btn.add_css_class("selected")
            self.ok_btn.remove_css_class("selected")
        else:
            self.cancel_btn.remove_css_class("selected")
            self.ok_btn.add_css_class("selected")

    def _leave_confirm_btn(self, idx):
        if self.confirm_idx == idx:
            self._select_confirm(None)

    def _trigger(self, idx):
        if self._closing:
            return
        label, key, icons, tone, needs_confirm, cmd_fn = ACTIONS[idx]
        if not needs_confirm:
            self._close_with(cmd_fn())
            return
        self.confirm_action = (label, tone, cmd_fn)
        while True:
            child = self.confirm_icon_slot.get_first_child()
            if child is None:
                break
            self.confirm_icon_slot.remove(child)
        icon_w = self._make_icon(icons, key.upper(), 20)
        icon_w.add_css_class("pwr-confirm-icon")
        if tone:
            icon_w.add_css_class(tone)
        self.confirm_icon_slot.append(icon_w)
        self.confirm_title.set_text(f"{label} now?")
        self.ok_btn.set_label(label)
        self.ok_btn.remove_css_class("warn")
        self.ok_btn.remove_css_class("danger")
        if tone:
            self.ok_btn.add_css_class(tone)
        self._select_confirm(None)
        self.stack.set_visible_child_name("confirm")

    def _leave_confirm(self):
        if self._closing:
            return
        self.confirm_action = None
        self._select_confirm(None)
        self._select(None)
        self.stack.set_visible_child_name("menu")

    def _finish_confirm(self):
        if self._closing or self.confirm_action is None:
            return
        _label, _tone, cmd_fn = self.confirm_action
        self._close_with(cmd_fn())

    def _close_with(self, cmd=None):
        if self._closing:
            return
        self._closing = True
        self.pending_cmd = cmd
        if not self.win.get_mapped():
            self.win.set_visible(False)
            self.app.quit()
            return
        dur = max(0.04, 0.13 * self._opacity)

        def _done():
            self.win.set_visible(False)
            self.app.quit()

        self._start_fade(0.0, dur, on_done=_done)

    def _on_backdrop_click(self, _gesture, _n_press, x, y):
        if self._closing:
            return
        picked = self.win.pick(x, y, Gtk.PickFlags.DEFAULT)
        if picked is not None and (picked is self.dock or picked.is_ancestor(self.dock)):
            return
        self._close_with(None)

    def _on_key(self, _ctrl, keyval, _keycode, _state):
        if self._closing:
            return True
        low = Gdk.keyval_to_lower(keyval)
        if self.confirm_action is not None:
            if keyval in (Gdk.KEY_Escape,) or low in (ord("n"), ord("q")):
                self._leave_confirm()
                return True
            if low == ord("y"):
                self._finish_confirm()
                return True
            if keyval in (Gdk.KEY_Left, Gdk.KEY_Right, Gdk.KEY_Tab, Gdk.KEY_ISO_Left_Tab):
                self._select_confirm(0 if self.confirm_idx is None else (self.confirm_idx + 1))
                return True
            if keyval in (Gdk.KEY_Return, Gdk.KEY_KP_Enter, Gdk.KEY_space):
                if self.confirm_idx == 1:
                    self._finish_confirm()
                else:
                    self._leave_confirm()
                return True
            return False

        if keyval == Gdk.KEY_Escape or low == ord("q"):
            self._close_with(None)
            return True
        if keyval in (Gdk.KEY_Left, Gdk.KEY_ISO_Left_Tab):
            self._select((len(self.tiles) - 1) if self.idx is None else (self.idx - 1))
            return True
        if keyval in (Gdk.KEY_Right, Gdk.KEY_Tab):
            self._select(0 if self.idx is None else (self.idx + 1))
            return True
        if keyval in (Gdk.KEY_Return, Gdk.KEY_KP_Enter, Gdk.KEY_space):
            if self.idx is not None:
                self._trigger(self.idx)
            else:
                self._select(0)
            return True
        for i, (_lbl, key, _icons, _tone, _c, _fn) in enumerate(ACTIONS):
            if low == ord(key):
                self._select(i)
                self._trigger(i)
                return True
        return False


def main():
    with open(_pid_file, "w", encoding="utf-8") as pf:
        pf.write(str(_my_pid))
    holder = {"menu": None}
    app = Gtk.Application()
    app.connect("activate", lambda a: holder.__setitem__("menu", PowerMenu(a)))
    def _on_sigterm():
        menu = holder["menu"]
        if menu is not None:
            menu._close_with(None)
        else:
            app.quit()
        return GLib.SOURCE_REMOVE

    GLib.unix_signal_add(GLib.PRIORITY_DEFAULT, signal.SIGTERM, _on_sigterm)
    try:
        app.run(None)
    finally:
        try:
            with open(_pid_file, "r", encoding="utf-8") as pf:
                if pf.read().strip() == str(_my_pid):
                    os.unlink(_pid_file)
        except OSError:
            pass
    if holder["menu"] is not None:
        _run_cmd(holder["menu"].pending_cmd)


if __name__ == "__main__":
    main()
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

# ---- Qt5 theme (qt5ct) — OpenSnitch's UI is Qt5 on Debian 13; same Catppuccin palette ----
mkdir -p "$C/qt5ct/colors"
backup "$C/qt5ct/qt5ct.conf"
cat > "$C/qt5ct/qt5ct.conf" <<QT5_EOF
[Appearance]
color_scheme_path=$HOME/.config/qt5ct/colors/catppuccin-mocha.conf
custom_palette=true
icon_theme=Papirus-Dark
standard_dialogs=default
style=Fusion
QT5_EOF

# Qt5 palettes have 21 roles (Qt6 added a 22nd, "Accent"), so this is the qt6ct list minus its last entry.
backup "$C/qt5ct/colors/catppuccin-mocha.conf"
cat > "$C/qt5ct/colors/catppuccin-mocha.conf" <<'QT5C_EOF'
[ColorScheme]
active_colors=#ffcdd6f4, #ff313244, #ff45475a, #ff3b3d4f, #ff11111b, #ff1e1e2e, #ffcdd6f4, #fff5e0dc, #ffcdd6f4, #ff1e1e2e, #ff181825, #ff11111b, #ffcba6f7, #ff1e1e2e, #ff89b4fa, #ffb4befa, #ff313244, #ff000000, #ff313244, #ffcdd6f4, #ff6c7086
inactive_colors=#ffcdd6f4, #ff313244, #ff45475a, #ff3b3d4f, #ff11111b, #ff1e1e2e, #ffcdd6f4, #fff5e0dc, #ffcdd6f4, #ff1e1e2e, #ff181825, #ff11111b, #ffcba6f7, #ff1e1e2e, #ff89b4fa, #ffb4befa, #ff313244, #ff000000, #ff313244, #ffcdd6f4, #ff6c7086
disabled_colors=#ff6c7086, #ff313244, #ff45475a, #ff3b3d4f, #ff11111b, #ff1e1e2e, #ff6c7086, #fff5e0dc, #ff6c7086, #ff1e1e2e, #ff181825, #ff11111b, #ff45475a, #ff6c7086, #ff6c7086, #ff6c7086, #ff313244, #ff000000, #ff313244, #ff6c7086, #ff6c7086
QT5C_EOF

# Check that the packages from the guide are installed
missing=""
for c in jq udiskie file-roller wf-recorder qt6ct gsettings notify-send 7z; do
    command -v "$c" >/dev/null || missing="$missing $c"
done
command -v imv >/dev/null || command -v imv-wayland >/dev/null || command -v imv-x11 >/dev/null || missing="$missing imv"
if [ -x /usr/bin/python3 ]; then
    /usr/bin/python3 -c 'import gi' 2>/dev/null || missing="$missing python3-gi"
    /usr/bin/python3 -c 'import gi; gi.require_version("Gtk","4.0"); from gi.repository import Gtk' 2>/dev/null || missing="$missing gir1.2-gtk-4.0"
    /usr/bin/python3 -c 'import gi; gi.require_version("Gtk4LayerShell","1.0"); from gi.repository import Gtk4LayerShell' 2>/dev/null || missing="$missing gir1.2-gtk4layershell-1.0"
else
    missing="$missing python3"
fi
[ -z "$missing" ] || echo "Missing commands:$missing . Install the extras from section 4 of the guide."

# Optional: HyprMod (GTK settings app, not packaged in Debian)
if [ "${INSTALL_HYPRMOD:-0}" = "1" ]; then
    sudo apt install -y pipx git lua5.4 python3-gi python3-cairo gir1.2-adw-1 \
        libcairo2-dev libgirepository-2.0-dev pkg-config python3-dev gcc
    if pipx install --system-site-packages git+https://github.com/BlueManCZ/hyprmod.git; then
        echo "HyprMod installed to ~/.local/bin/hyprmod. Run it from a terminal."
    else
        echo "HyprMod install failed, skipping. Everything else is already set up."
    fi
fi

# ---- Boot Loading Screen helper (Plymouth + optional hidden GRUB + quiet Hyprland) ----
cat > "$HOME/.local/bin/apply-bootsplash" <<'BS_EOF'
#!/usr/bin/env bash
# Opt-in silent boot & Catppuccin Mocha Plymouth splash for ThinkPad T480 (Debian 13).
# Runtime overrides:
#   STYLE=ring|dots|bar
#   BG=mocha|crust|black|wallpaper   BG_IMAGE=/path/to/wall.png
#   LOGO=emblem|takkun|none|custom|/path/to/logo.png   (custom reads ~/.config/plymouth/logo.png)
#   FADE=1|0   HIDE_GRUB=1|0
# To completely revert everything:
#   ~/.local/bin/apply-bootsplash --uninstall
set -euo pipefail

STAMP="$(date +%s)"
THEME_DIR="/usr/share/plymouth/themes/catppuccin-mocha"

if [ "${1:-}" = "--uninstall" ] || [ "${1:-}" = "uninstall" ]; then
    echo "Removing Catppuccin Mocha Plymouth splash and restoring default boot settings..."
    sudo rm -f /etc/systemd/system/greetd.service.d/plymouth.conf
    sudo rm -f /etc/systemd/system/plymouth-quit.service.d/retain-splash.conf
    sudo rm -f /etc/systemd/system/plymouth-quit-wait.service.d/timeout.conf
    sudo rmdir --ignore-fail-on-non-empty /etc/systemd/system/greetd.service.d 2>/dev/null || true
    sudo rmdir --ignore-fail-on-non-empty /etc/systemd/system/plymouth-quit.service.d 2>/dev/null || true
    sudo rmdir --ignore-fail-on-non-empty /etc/systemd/system/plymouth-quit-wait.service.d 2>/dev/null || true
    sudo systemctl daemon-reload

    if [ -f /etc/greetd/environments ]; then
        sudo cp /etc/greetd/environments "/etc/greetd/environments.bak-${STAMP}"
        grep -vx 'start-hyprland-quiet' /etc/greetd/environments | sudo tee /etc/greetd/environments.tmp >/dev/null || true
        sudo mv /etc/greetd/environments.tmp /etc/greetd/environments
        sudo chmod 0644 /etc/greetd/environments
    fi
    sudo rm -f /usr/local/bin/start-hyprland-quiet

    if [ -f /etc/default/grub ]; then
        sudo cp /etc/default/grub "/etc/default/grub.bak-${STAMP}"
        sudo /usr/bin/python3 - <<'GRUB_UNDO'
import re, sys
path = sys.argv[1] if len(sys.argv) > 1 else "/etc/default/grub"
txt = open(path, "r", encoding="utf-8").read()
drop = {"splash", "loglevel=3", "systemd.show_status=auto", "rd.udev.log_level=3", "vt.global_cursor_default=0"}
def clean_cmdline(m):
    q = m.group(1)
    tokens = [t for t in m.group(2).split() if t not in drop]
    if "quiet" not in tokens:
        tokens.insert(0, "quiet")
    return f"GRUB_CMDLINE_LINUX_DEFAULT={q}{' '.join(tokens)}{q}"
txt = re.sub(r'''^GRUB_CMDLINE_LINUX_DEFAULT=(["'])(.*?)\1''', clean_cmdline, txt, count=1, flags=re.M)
txt = re.sub(r'^GRUB_HIDDEN_TIMEOUT_QUIET=.*\n?', '', txt, flags=re.M)
if re.search(r'''^GRUB_TIMEOUT_STYLE=["']?hidden["']?\s*$''', txt, re.M):
    txt = re.sub(r'^GRUB_TIMEOUT_STYLE=.*$', 'GRUB_TIMEOUT_STYLE=menu', txt, count=1, flags=re.M)
    if re.search(r'''^GRUB_TIMEOUT=["']?[01]["']?\s*$''', txt, re.M):
        txt = re.sub(r'^GRUB_TIMEOUT=.*$', 'GRUB_TIMEOUT=5', txt, count=1, flags=re.M)
with open(path, "w", encoding="utf-8") as f:
    f.write(txt)
GRUB_UNDO
        sudo update-grub
    fi

    sudo rm -rf "$THEME_DIR"
    if command -v plymouth-set-default-theme >/dev/null 2>&1; then
        sudo plymouth-set-default-theme -R details >/dev/null 2>&1 || sudo update-initramfs -u
    fi
    echo "Reverted silent boot & Plymouth theme. You can now reboot safely."
    exit 0
fi

STYLE="${STYLE:-ring}"
BG="${BG:-crust}"
BG_IMAGE="${BG_IMAGE:-}"
LOGO="${LOGO:-takkun}"
FADE="${FADE:-1}"
HIDE_GRUB="${HIDE_GRUB:-1}"
ACCENT="cba6f7"
SECONDARY="89b4fa"
TERTIARY="f5c2e7"

case "$STYLE" in
    ring|dots|bar) ;;
    *) echo "Invalid STYLE '$STYLE'. Use: ring, dots, or bar." >&2; exit 1 ;;
esac
case "$BG" in
    mocha|crust|black|wallpaper) ;;
    *) echo "Invalid BG '$BG'. Use: mocha, crust, black, or wallpaper." >&2; exit 1 ;;
esac
case "$FADE" in
    0|1) ;;
    *) echo "Invalid FADE '$FADE'. Use: 0 or 1." >&2; exit 1 ;;
esac
case "$HIDE_GRUB" in
    0|1) ;;
    *) echo "Invalid HIDE_GRUB '$HIDE_GRUB'. Use: 0 or 1." >&2; exit 1 ;;
esac

# Check /boot free space (>= 100 MB) before rebuilding initramfs
if [ -d /boot ]; then
    avail_kb=$(df -Pk /boot | awk 'NR==2 {print $4}')
    if [ -n "${avail_kb:-}" ] && [ "$avail_kb" -lt 102400 ]; then
        echo "Aborting: less than 100 MB free on /boot ($((avail_kb / 1024)) MB available). Free space (e.g. sudo apt autoremove) before rebuilding initramfs." >&2
        exit 1
    fi
fi

convert_to_png() {
    local src="$1" dst="$2"
    [ -f "$src" ] || return 1
    if /usr/bin/python3 -c 'import sys; d=open(sys.argv[1],"rb").read(8); sys.exit(0 if d==b"\x89PNG\r\n\x1a\n" else 1)' "$src"; then
        cp "$src" "$dst"
        return 0
    fi
    if /usr/bin/python3 -c 'import sys; from PIL import Image; Image.open(sys.argv[1]).convert("RGBA").save(sys.argv[2], "PNG")' "$src" "$dst" 2>/dev/null; then
        return 0
    fi
    if command -v ffmpeg >/dev/null 2>&1 && ffmpeg -loglevel error -y -i "$src" "$dst" 2>/dev/null; then
        return 0
    fi
    if command -v convert >/dev/null 2>&1 && convert "$src" "$dst" 2>/dev/null; then
        return 0
    fi
    return 2
}

echo "Configuring silent boot & splash (style: ${STYLE}, bg: ${BG}, logo: ${LOGO}, fade: ${FADE}, hide GRUB: ${HIDE_GRUB})..."

pkgs=()
command -v plymouth >/dev/null 2>&1 || pkgs+=(plymouth)
if [ ! -f /usr/lib/x86_64-linux-gnu/plymouth/script.so ] && [ ! -f /usr/lib/plymouth/script.so ]; then
    pkgs+=(plymouth-themes)
fi
if [ "${#pkgs[@]}" -gt 0 ]; then
    sudo apt-get update -qq
    sudo apt-get install -y "${pkgs[@]}"
fi

# 1. Early Intel KMS (i915) so native panel resolution activates before Plymouth starts
if [ -f /etc/initramfs-tools/modules ]; then
    if ! grep -qxE '\s*i915\s*' /etc/initramfs-tools/modules; then
        sudo cp /etc/initramfs-tools/modules "/etc/initramfs-tools/modules.bak-${STAMP}"
        echo "i915" | sudo tee -a /etc/initramfs-tools/modules >/dev/null
    fi
fi

# 2. Build & install Catppuccin Mocha Plymouth theme (pure Python 3 stdlib, zero pip deps)
TMP_THEME="$(mktemp -d)"
trap 'rm -rf "$TMP_THEME"' EXIT

/usr/bin/python3 - "$TMP_THEME" "$STYLE" "$ACCENT" "$SECONDARY" "$TERTIARY" "$LOGO" <<'PY_EOF'
import math, os, struct, sys, zlib

out_dir, style, acc_hex, sec_hex, ter_hex = sys.argv[1:6]
logo_mode = sys.argv[6] if len(sys.argv) > 6 else "emblem"

def hex_rgb(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))

def write_png(path, w, h, rows):
    raw = b"".join(b"\x00" + bytes(r) for r in rows)
    def chunk(tag, data):
        return struct.pack("!I", len(data)) + tag + data + struct.pack("!I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    ihdr = struct.pack("!IIBBBBB", w, h, 8, 6, 0, 0, 0)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b""))

def write_solid(path, r, g, b, a):
    row = bytes([r, g, b, a]) * 4
    write_png(path, 4, 4, [row] * 4)

def clamp01(v):
    return 0.0 if v < 0.0 else (1.0 if v > 1.0 else v)

def mix(c1, c2, t):
    return (
        int(c1[0] + (c2[0] - c1[0]) * t + 0.5),
        int(c1[1] + (c2[1] - c1[1]) * t + 0.5),
        int(c1[2] + (c2[2] - c1[2]) * t + 0.5),
    )

def sd_round_box(px, py, bx, by, r):
    qx = abs(px) - bx + r
    qy = abs(py) - by + r
    return math.hypot(max(qx, 0.0), max(qy, 0.0)) + min(max(qx, qy), 0.0) - r

acc = hex_rgb(acc_hex)
sec = hex_rgb(sec_hex)
ter = hex_rgb(ter_hex)
crust = (17, 17, 27)
mantle = (24, 24, 37)
surface0 = (49, 50, 68)
surface1 = (69, 71, 90)
text_col = (205, 214, 244)

# Tiny 4x4 overlays scaled inside Plymouth (negligible initramfs footprint)
write_solid(os.path.join(out_dir, "black.png"), 0, 0, 0, 255)
write_solid(os.path.join(out_dir, "scrim.png"), 17, 17, 27, 158)

def render_logo():
    w = h = 76
    rows = []
    for y in range(h):
        row = bytearray(w * 4)
        for x in range(w):
            px = x - (w - 1) * 0.5
            py = y - (h - 1) * 0.5
            d_out = sd_round_box(px, py, 32.0, 32.0, 14.0)
            a_out = clamp01(0.5 - d_out)
            if a_out <= 0.0:
                continue
            d_in = sd_round_box(px, py, 29.5, 29.5, 11.5)
            t_grad = clamp01((px - py) / 64.0 + 0.5)
            border_col = mix(acc, sec, t_grad)
            a_in = clamp01(0.5 - d_in)
            r = border_col[0] * (1.0 - a_in) + mantle[0] * a_in
            g = border_col[1] * (1.0 - a_in) + mantle[1] * a_in
            b = border_col[2] * (1.0 - a_in) + mantle[2] * a_in
            p_left = clamp01(0.5 - sd_round_box(px + 8.0, py, 6.0, 13.5, 3.0))
            p_tr = clamp01(0.5 - sd_round_box(px - 8.0, py + 7.5, 6.0, 6.0, 3.0))
            p_br = clamp01(0.5 - sd_round_box(px - 8.0, py - 7.5, 6.0, 6.0, 3.0))
            for alpha, col in ((p_left, acc), (p_tr, sec), (p_br, surface1)):
                if alpha > 0.0:
                    r = r * (1.0 - alpha) + col[0] * alpha
                    g = g * (1.0 - alpha) + col[1] * alpha
                    b = b * (1.0 - alpha) + col[2] * alpha
            idx = x * 4
            row[idx] = int(r + 0.5)
            row[idx + 1] = int(g + 0.5)
            row[idx + 2] = int(b + 0.5)
            row[idx + 3] = int(a_out * 255.0 + 0.5)
        rows.append(row)
    write_png(os.path.join(out_dir, "logo.png"), w, h, rows)

def render_takkun():
    grid = [
        "..............##...................##.",
        ".............#####...............#####",
        ".............#######...........#######",
        ".............########.........########",
        ".............##########.....##########",
        "..............#######################.",
        "##............#######################.",
        "###...........#######################.",
        ".###...........#####################..",
        ".###...........#####################..",
        "..###...........###################...",
        "..####.........#####################..",
        "...###.........##EEEEE#EE#EE#EEEEE##..",
        "....###........##EEEEE#EE#EE#EEEEE##..",
        "....####........##EEEEEE###EEEEEE##...",
        ".....####.......###EEEE#####EEEE#####.",
        "......############################....",
        ".......############################...",
        ".......#########################...#..",
        ".......#######################..#.....",
        "......#######################....#....",
        "......#######################.........",
        "......########################........",
        "......##########...####...####........",
        ".....#####..####...####....####.......",
        ".....####....####...###.....###.......",
        ".....###......###...###......###......",
        ".....###......###....##.......##......",
        ".....##........##....##...............",
    ]
    cols, rows_n = len(grid[0]), len(grid)
    sc, pad = 4, 2
    w, h = cols * sc + pad * 2, rows_n * sc + pad * 2
    buf = [bytearray(w * 4) for _ in range(h)]
    def fill_rect(rx, ry, rw, rh, col):
        px_bytes = bytes((col[0], col[1], col[2], 255))
        for yy in range(ry, ry + rh):
            row_b = buf[yy]
            for xx in range(rx, rx + rw):
                i = xx * 4
                row_b[i:i + 4] = px_bytes
    for r_i, line in enumerate(grid):
        for c_i, ch in enumerate(line):
            if ch != ".":
                fill_rect(c_i * sc, r_i * sc, sc + pad * 2, sc + pad * 2, acc)
    for r_i, line in enumerate(grid):
        for c_i, ch in enumerate(line):
            if ch == "#":
                fill_rect(c_i * sc + pad, r_i * sc + pad, sc, sc, crust)
            elif ch == "E":
                fill_rect(c_i * sc + pad, r_i * sc + pad, sc, sc, text_col)
    write_png(os.path.join(out_dir, "logo.png"), w, h, buf)

def render_circle(path, size, radius, col):
    rows = []
    c = (size - 1) * 0.5
    for y in range(size):
        row = bytearray(size * 4)
        for x in range(size):
            a = clamp01(0.5 - (math.hypot(x - c, y - c) - radius))
            if a > 0.0:
                idx = x * 4
                row[idx], row[idx + 1], row[idx + 2], row[idx + 3] = col[0], col[1], col[2], int(a * 255 + 0.5)
        rows.append(row)
    write_png(path, size, size, rows)

def render_luks_assets():
    w, h = 264, 40
    rows = []
    for y in range(h):
        row = bytearray(w * 4)
        for x in range(w):
            px = x - (w - 1) * 0.5
            py = y - (h - 1) * 0.5
            a_out = clamp01(0.5 - sd_round_box(px, py, 130.0, 18.0, 10.0))
            if a_out <= 0.0:
                continue
            a_in = clamp01(0.5 - sd_round_box(px, py, 128.4, 16.4, 8.4))
            r = acc[0] * (1.0 - a_in) + mantle[0] * a_in
            g = acc[1] * (1.0 - a_in) + mantle[1] * a_in
            b = acc[2] * (1.0 - a_in) + mantle[2] * a_in
            idx = x * 4
            row[idx], row[idx + 1], row[idx + 2], row[idx + 3] = int(r + 0.5), int(g + 0.5), int(b + 0.5), int(a_out * 242 + 0.5)
        rows.append(row)
    write_png(os.path.join(out_dir, "luks_box.png"), w, h, rows)
    render_circle(os.path.join(out_dir, "bullet.png"), 10, 3.6, text_col)

if logo_mode == "takkun":
    render_takkun()
else:
    render_logo()
render_luks_assets()

if style == "ring":
    size = 44
    c = (size - 1) * 0.5
    rad = 15.5
    half_w = 1.65
    arc_len = math.radians(108.0)
    for f in range(36):
        head = (f / 36.0) * math.tau - math.pi * 0.5
        tail = head - arc_len
        hx, hy = math.cos(head) * rad, math.sin(head) * rad
        tx, ty = math.cos(tail) * rad, math.sin(tail) * rad
        rows = []
        for y in range(size):
            row = bytearray(size * 4)
            for x in range(size):
                px = x - c
                py = y - c
                dist = math.hypot(px, py)
                ring_a = clamp01(0.5 - (abs(dist - rad) - half_w))
                ang = math.atan2(py, px)
                delta = (head - ang) % math.tau
                arc_a = 0.0
                if delta <= arc_len:
                    arc_a = ring_a
                    t_arc = 1.0 - delta / arc_len
                else:
                    cap_h = clamp01(0.5 - (math.hypot(px - hx, py - hy) - half_w))
                    cap_t = clamp01(0.5 - (math.hypot(px - tx, py - ty) - half_w))
                    if cap_h >= cap_t and cap_h > 0.0:
                        arc_a = cap_h
                        t_arc = 1.0
                    elif cap_t > 0.0:
                        arc_a = cap_t
                        t_arc = 0.0
                    else:
                        t_arc = 0.0
                bg_a = ring_a * 0.90
                out_a = arc_a + bg_a * (1.0 - arc_a)
                if out_a <= 0.0:
                    continue
                fg_col = mix(sec, acc, t_arc)
                r = (fg_col[0] * arc_a + surface0[0] * bg_a * (1.0 - arc_a)) / out_a
                g = (fg_col[1] * arc_a + surface0[1] * bg_a * (1.0 - arc_a)) / out_a
                b = (fg_col[2] * arc_a + surface0[2] * bg_a * (1.0 - arc_a)) / out_a
                idx = x * 4
                row[idx], row[idx + 1], row[idx + 2], row[idx + 3] = int(r + 0.5), int(g + 0.5), int(b + 0.5), int(out_a * 255 + 0.5)
            rows.append(row)
        write_png(os.path.join(out_dir, f"ring_{f:02d}.png"), size, size, rows)
elif style == "dots":
    for i, col in enumerate((acc, sec, ter)):
        render_circle(os.path.join(out_dir, f"dot_{i}.png"), 14, 4.6, col)
elif style == "bar":
    def render_pill(path, w, h, c_left, c_right):
        rows = []
        for y in range(h):
            row = bytearray(w * 4)
            for x in range(w):
                px = x - (w - 1) * 0.5
                py = y - (h - 1) * 0.5
                a = clamp01(0.5 - sd_round_box(px, py, (w - 2) * 0.5, (h - 2) * 0.5, (h - 2) * 0.5))
                if a > 0.0:
                    col = mix(c_left, c_right, x / max(1, w - 1))
                    idx = x * 4
                    row[idx], row[idx + 1], row[idx + 2], row[idx + 3] = col[0], col[1], col[2], int(a * 255 + 0.5)
            rows.append(row)
        write_png(path, w, h, rows)
    render_pill(os.path.join(out_dir, "track.png"), 208, 8, surface0, surface0)
    render_pill(os.path.join(out_dir, "fill.png"), 68, 8, acc, sec)
PY_EOF

# Resolve background mode (wallpaper -> bg.png capped at 8 MB to keep /boot initrd lean)
RESOLVED_BG="$BG"
if [ "$BG" = "wallpaper" ]; then
    src_bg="$BG_IMAGE"
    if [ -z "$src_bg" ]; then
        for cand in "$HOME/Pictures/wall.png" "$HOME/Pictures/wall.jpg" "$HOME/Pictures/wall.jpeg"; do
            if [ -f "$cand" ]; then
                src_bg="$cand"
                break
            fi
        done
    fi
    if [ -n "$src_bg" ] && convert_to_png "$src_bg" "$TMP_THEME/bg.png"; then
        bg_bytes=$(wc -c < "$TMP_THEME/bg.png")
        if [ "$bg_bytes" -gt 8388608 ]; then
            echo "Note: wallpaper PNG is > 8 MB ($((bg_bytes / 1048576)) MB); skipping to avoid bloating /boot initramfs. Falling back to Mocha gradient."
            rm -f "$TMP_THEME/bg.png"
            RESOLVED_BG="mocha"
        else
            echo "Using boot splash wallpaper: $src_bg"
        fi
    else
        echo "Note: no PNG wallpaper found (or install python3-pil/ffmpeg for JPG). Falling back to Mocha gradient."
        RESOLVED_BG="mocha"
    fi
fi

# Resolve logo mode: emblem | takkun | none | custom (~/.config/plymouth/logo.png) | /path/to/file.png
SHOW_LOGO=1
if [ "$LOGO" = "none" ]; then
    SHOW_LOGO=0
    rm -f "$TMP_THEME/logo.png"
elif [ "$LOGO" != "emblem" ] && [ "$LOGO" != "takkun" ]; then
    src_logo="$LOGO"
    if [ "$LOGO" = "custom" ]; then
        src_logo="$HOME/.config/plymouth/logo.png"
    fi
    if convert_to_png "$src_logo" "$TMP_THEME/logo.png"; then
        echo "Using custom boot splash logo: $src_logo"
    else
        echo "Note: custom logo not found or not PNG at '$src_logo'. Keeping Mocha emblem."
    fi
fi

cat > "$TMP_THEME/catppuccin-mocha.plymouth" <<'PLYMETA_EOF'
[Plymouth Theme]
Name=Catppuccin Mocha
Description=Minimal Catppuccin Mocha boot splash for ThinkPad T480 (Debian 13)
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/catppuccin-mocha
ScriptFile=/usr/share/plymouth/themes/catppuccin-mocha/catppuccin-mocha.script
PLYMETA_EOF

cat > "$TMP_THEME/catppuccin-mocha.script" <<CFG_EOF
# Catppuccin Mocha minimal boot splash (${STYLE}) — Debian 13 Plymouth script
bg_mode = "${RESOLVED_BG}";
show_logo = ${SHOW_LOGO};
logo_max_dim = 160;
fade_in = ${FADE};

CFG_EOF

cat >> "$TMP_THEME/catppuccin-mocha.script" <<'PLYSETUP_EOF'
# Background fill (mocha gradient | crust | black | wallpaper + dark scrim)
if (bg_mode == "black") {
    Window.SetBackgroundTopColor(0.0, 0.0, 0.0);
    Window.SetBackgroundBottomColor(0.0, 0.0, 0.0);
} else if (bg_mode == "crust" || bg_mode == "wallpaper") {
    Window.SetBackgroundTopColor(0.067, 0.067, 0.106);
    Window.SetBackgroundBottomColor(0.067, 0.067, 0.106);
} else {
    Window.SetBackgroundTopColor(0.118, 0.118, 0.180);
    Window.SetBackgroundBottomColor(0.067, 0.067, 0.106);
}

wx = Window.GetX();
wy = Window.GetY();
sw = Window.GetWidth();
sh = Window.GetHeight();
cx = wx + sw / 2;
cy = wy + sh / 2;

if (bg_mode == "wallpaper") {
    raw_bg = Image("bg.png");
    bw = raw_bg.GetWidth();
    bh = raw_bg.GetHeight();
    if (bw > 0 && bh > 0) {
        sx = sw / bw;
        sy = sh / bh;
        sc = sx;
        if (sy > sc) sc = sy;
        nw = Math.Int(bw * sc + 0.5);
        nh = Math.Int(bh * sc + 0.5);
        bg_spr = Sprite(raw_bg.Scale(nw, nh));
        bg_spr.SetPosition(wx + (sw - nw) / 2, wy + (sh - nh) / 2, 0);
    }
    scrim_spr = Sprite(Image("scrim.png").Scale(sw, sh));
    scrim_spr.SetPosition(wx, wy, 1);
}

# Optional centered logo (emblem, takkun, or custom PNG scaled to max 160px); omit for spinner-only
spin_cy = cy;
if (show_logo == 1) {
    raw_logo = Image("logo.png");
    lw = raw_logo.GetWidth();
    lh = raw_logo.GetHeight();
    max_dim = lw;
    if (lh > max_dim) max_dim = lh;
    if (max_dim > logo_max_dim) {
        lsc = logo_max_dim / max_dim;
        lw = Math.Int(lw * lsc + 0.5);
        lh = Math.Int(lh * lsc + 0.5);
        logo_img = raw_logo.Scale(lw, lh);
    } else {
        logo_img = raw_logo;
    }
    logo_top = cy - (lh + 64) / 2;
    logo_spr = Sprite(logo_img);
    logo_spr.SetPosition(cx - lw / 2, logo_top, 10);
    spin_cy = logo_top + lh + 46;
}

# Optional smooth fade-in from pure black (no duplicate firmware logo)
fade_done = 1;
if (fade_in == 1) {
    fade_done = 0;
    black_spr = Sprite(Image("black.png").Scale(sw, sh));
    black_spr.SetPosition(wx, wy, 30);
    black_spr.SetOpacity(1.0);
}

fun update_fade (t) {
    if (fade_done == 1) return;
    if (t < 18) {
        pk = t / 18.0;
        ek = pk * pk * (3.0 - 2.0 * pk);
        black_spr.SetOpacity(1.0 - ek);
    } else {
        black_spr.SetOpacity(0.0);
        fade_done = 1;
    }
}

PLYSETUP_EOF

case "$STYLE" in
    dots)
        cat >> "$TMP_THEME/catppuccin-mocha.script" <<'PLYANIM_EOF'
dot_count = 3;
dot_spacing = 22;
dot_spr = [];
dot_base_y = [];
for (i = 0; i < dot_count; i++) {
    img = Image("dot_" + i + ".png");
    dot_spr[i] = Sprite(img);
    dx = cx + (i - 1) * dot_spacing - img.GetWidth() / 2;
    dy = spin_cy - img.GetHeight() / 2;
    dot_spr[i].SetPosition(dx, dy, 12);
    dot_base_y[i] = dy;
}

tick = 0;
fun refresh_callback () {
    update_fade(tick);
    for (i = 0; i < dot_count; i++) {
        phase = tick * 0.10 - i * 0.95;
        wave = (Math.Sin(phase) + 1.0) * 0.5;
        dot_spr[i].SetOpacity(0.28 + wave * 0.72);
        dot_spr[i].SetY(dot_base_y[i] - wave * 5.0);
    }
    tick = tick + 1;
}
Plymouth.SetRefreshFunction(refresh_callback);

PLYANIM_EOF
        ;;
    bar)
        cat >> "$TMP_THEME/catppuccin-mocha.script" <<'PLYANIM_EOF'
track_img = Image("track.png");
fill_img = Image("fill.png");
track_x = cx - track_img.GetWidth() / 2;
track_y = spin_cy - track_img.GetHeight() / 2;
track_spr = Sprite(track_img);
track_spr.SetPosition(track_x, track_y, 11);

fill_spr = Sprite(fill_img);
fill_spr.SetPosition(track_x, track_y, 12);
max_offset = track_img.GetWidth() - fill_img.GetWidth();

tick = 0;
fun refresh_callback () {
    update_fade(tick);
    t = (Math.Sin(tick * 0.055) + 1.0) * 0.5;
    eased = t * t * (3.0 - 2.0 * t);
    fill_spr.SetX(track_x + eased * max_offset);
    tick = tick + 1;
}
Plymouth.SetRefreshFunction(refresh_callback);

PLYANIM_EOF
        ;;
    *)
        cat >> "$TMP_THEME/catppuccin-mocha.script" <<'PLYANIM_EOF'
total_frames = 36;
frames = [];
for (i = 0; i < total_frames; i++) {
    if (i < 10)
        frames[i] = Image("ring_0" + i + ".png");
    else
        frames[i] = Image("ring_" + i + ".png");
}

ring_spr = Sprite(frames[0]);
ring_spr.SetPosition(cx - frames[0].GetWidth() / 2, spin_cy - frames[0].GetHeight() / 2, 12);

tick = 0;
fun refresh_callback () {
    update_fade(tick);
    idx = Math.Int(tick / 1.5) % total_frames;
    ring_spr.SetImage(frames[idx]);
    tick = tick + 1;
}
Plymouth.SetRefreshFunction(refresh_callback);

PLYANIM_EOF
        ;;
esac

cat >> "$TMP_THEME/catppuccin-mocha.script" <<'PLYLUKS_EOF'
# ---- LUKS full-disk encryption password prompt (bullet dots, zero font deps) ----
luks_box_img = Image("luks_box.png");
luks_bullet_img = Image("bullet.png");
luks_y = spin_cy + 42;
luks_box = Sprite(luks_box_img);
luks_box.SetPosition(cx - luks_box_img.GetWidth() / 2, luks_y, 40);
luks_box.SetOpacity(0);
bullets_spr = [];
bullet_max = 18;
for (bi = 0; bi < bullet_max; bi++) {
    bullets_spr[bi] = Sprite(luks_bullet_img);
    bullets_spr[bi].SetOpacity(0);
}

fun hide_password_dialog () {
    luks_box.SetOpacity(0);
    for (bi = 0; bi < bullet_max; bi++) {
        bullets_spr[bi].SetOpacity(0);
    }
}

fun display_normal_callback () {
    hide_password_dialog();
}

fun display_password_callback (prompt, bullets) {
    if (fade_in == 1 && fade_done == 0) {
        black_spr.SetOpacity(0.0);
        fade_done = 1;
    }
    luks_box.SetOpacity(1);
    count = bullets;
    if (count > bullet_max) count = bullet_max;
    step = 13;
    start_x = cx - (count * step) / 2 + 2;
    by = luks_y + luks_box_img.GetHeight() / 2 - luks_bullet_img.GetHeight() / 2;
    for (bi = 0; bi < bullet_max; bi++) {
        if (bi < count) {
            bullets_spr[bi].SetPosition(start_x + bi * step, by, 45);
            bullets_spr[bi].SetOpacity(1);
        } else {
            bullets_spr[bi].SetOpacity(0);
        }
    }
}

Plymouth.SetDisplayNormalFunction(display_normal_callback);
Plymouth.SetDisplayPasswordFunction(display_password_callback);

fun quit_callback () {
    if (fade_in == 1) {
        black_spr.SetOpacity(0.0);
    }
}
Plymouth.SetQuitFunction(quit_callback);
PLYLUKS_EOF

sudo rm -rf "$THEME_DIR"
sudo install -d -m 0755 -o root -g root "$THEME_DIR"
sudo install -m 0644 -o root -g root "$TMP_THEME"/* "$THEME_DIR/"
sudo plymouth-set-default-theme -R catppuccin-mocha

# 3. Silent kernel args + optional hidden GRUB (1s window so Esc/Shift still works for recovery)
if [ -f /etc/default/grub ]; then
    sudo cp /etc/default/grub "/etc/default/grub.bak-${STAMP}"
    sudo /usr/bin/python3 - "$HIDE_GRUB" <<'GRUB_PY'
import re, sys
hide_grub = sys.argv[1] == "1"
path = sys.argv[2] if len(sys.argv) > 2 else "/etc/default/grub"
txt = open(path, "r", encoding="utf-8").read()

needed = [
    "quiet",
    "splash",
    "loglevel=3",
    "systemd.show_status=auto",
    "rd.udev.log_level=3",
    "vt.global_cursor_default=0",
]

def update_cmdline(match):
    q = match.group(1)
    tokens = match.group(2).split()
    keys_present = {t.split("=", 1)[0] for t in tokens}
    for item in needed:
        k = item.split("=", 1)[0]
        if k not in keys_present:
            tokens.append(item)
        else:
            tokens = [item if t.split("=", 1)[0] == k else t for t in tokens]
    return f"GRUB_CMDLINE_LINUX_DEFAULT={q}{' '.join(tokens)}{q}"

cmdline_pat = re.compile(r'''^GRUB_CMDLINE_LINUX_DEFAULT=(["'])(.*?)\1''', re.M)
if cmdline_pat.search(txt):
    txt = cmdline_pat.sub(update_cmdline, txt, count=1)
else:
    txt += '\nGRUB_CMDLINE_LINUX_DEFAULT="' + " ".join(needed) + '"\n'

# Remove deprecated GRUB 1.99 variable that triggers warnings in GRUB 2.12
txt = re.sub(r'^GRUB_HIDDEN_TIMEOUT_QUIET=.*\n?', '', txt, flags=re.M)

def set_kv(src, key, val):
    pat = re.compile(rf'^#?\s*{re.escape(key)}=.*$', re.M)
    line = f"{key}={val}"
    if pat.search(src):
        return pat.sub(line, src, count=1)
    return src.rstrip("\n") + "\n" + line + "\n"

if hide_grub:
    txt = set_kv(txt, "GRUB_TIMEOUT_STYLE", "hidden")
    txt = set_kv(txt, "GRUB_TIMEOUT", "1")
elif re.search(r'''^GRUB_TIMEOUT_STYLE=["']?hidden["']?\s*$''', txt, re.M):
    txt = set_kv(txt, "GRUB_TIMEOUT_STYLE", "menu")
    if re.search(r'''^GRUB_TIMEOUT=["']?[01]["']?\s*$''', txt, re.M):
        txt = set_kv(txt, "GRUB_TIMEOUT", "3")

with open(path, "w", encoding="utf-8") as f:
    f.write(txt)
GRUB_PY
    sudo update-grub
fi

# 4. Deadlock-free Plymouth -> greetd handoff
# Clean up older buggy drop-in that set Conflicts=plymouth-quit.service (deadlocked plymouth-quit-wait!)
if [ -f /etc/systemd/system/greetd.service.d/plymouth.conf ]; then
    sudo rm -f /etc/systemd/system/greetd.service.d/plymouth.conf
    sudo rmdir --ignore-fail-on-non-empty /etc/systemd/system/greetd.service.d 2>/dev/null || true
fi

# Ensure plymouth-quit-wait.service can NEVER hang with "no limit"
sudo install -d -m 0755 /etc/systemd/system/plymouth-quit-wait.service.d
sudo tee /etc/systemd/system/plymouth-quit-wait.service.d/timeout.conf >/dev/null <<'WAIT_EOF'
[Service]
TimeoutStartSec=10s
WAIT_EOF
sudo chmod 0644 /etc/systemd/system/plymouth-quit-wait.service.d/timeout.conf

# Only use --retain-splash for graphical cage/gtkgreet (tuigreet needs plain text VT reset).
# Overriding plymouth-quit.service itself avoids Conflicts= deadlocks with greetd.service!
if [ -f /etc/greetd/config.toml ] && grep -qE 'cage|gtkgreet' /etc/greetd/config.toml; then
    sudo install -d -m 0755 /etc/systemd/system/plymouth-quit.service.d
    sudo tee /etc/systemd/system/plymouth-quit.service.d/retain-splash.conf >/dev/null <<'QUIT_EOF'
[Service]
ExecStart=
ExecStart=-/usr/bin/plymouth quit --retain-splash
TimeoutStartSec=5s
QUIT_EOF
    sudo chmod 0644 /etc/systemd/system/plymouth-quit.service.d/retain-splash.conf
else
    sudo rm -f /etc/systemd/system/plymouth-quit.service.d/retain-splash.conf
    sudo rmdir --ignore-fail-on-non-empty /etc/systemd/system/plymouth-quit.service.d 2>/dev/null || true
fi

if systemctl is-enabled plymouth-quit.service 2>/dev/null | grep -q '^masked$'; then
    echo "Warning: plymouth-quit.service is masked; unmasking so Plymouth exits cleanly at boot."
    sudo systemctl unmask plymouth-quit.service || true
fi
sudo systemctl daemon-reload

# 5. Quiet Hyprland wrapper (eliminates bash/Hyprland TTY log flash after logging in; keeps log file)
sudo tee /usr/local/bin/start-hyprland-quiet >/dev/null <<'SHQ_EOF'
#!/bin/sh
clear >/dev/null 2>&1 || true
log="${XDG_RUNTIME_DIR:-/tmp}/hyprland-boot-$(id -u).log"
exec start-hyprland >"$log" 2>&1
SHQ_EOF
sudo chmod 0755 /usr/local/bin/start-hyprland-quiet

if [ -f /etc/greetd/environments ]; then
    sudo cp /etc/greetd/environments "/etc/greetd/environments.bak-${STAMP}"
    if ! grep -qx 'start-hyprland-quiet' /etc/greetd/environments; then
        printf 'start-hyprland-quiet\n' | cat - /etc/greetd/environments | sudo tee /etc/greetd/environments.tmp >/dev/null
        sudo mv /etc/greetd/environments.tmp /etc/greetd/environments
        sudo chmod 0644 /etc/greetd/environments
    fi
fi

echo "Silent boot & Plymouth splash (${STYLE}, bg=${BG}, logo=${LOGO}, fade=${FADE}) installed."
echo "plymouth-quit-wait.service timeout capped at 10s (no infinite boot hang)."
echo "Hyprland startup logs will be saved to \$XDG_RUNTIME_DIR/hyprland-boot-<uid>.log."
echo "Tip: tap Esc or Shift right after the Lenovo logo to open the GRUB menu (1s hidden window)."
echo "To remove everything in one command: ~/.local/bin/apply-bootsplash --uninstall"
BS_EOF
chmod +x "$HOME/.local/bin/apply-bootsplash"

# ---- Firewall stack: ufw + gufw (inbound) and OpenSnitch (outbound, per-app) ----
backup "$HOME/.local/bin/apply-firewall"
cat > "$HOME/.local/bin/apply-firewall" <<'FW_EOF'
#!/usr/bin/env bash
# Installs and configures the firewall stack (Debian 13). Run as your normal user; safe to re-run.
#   ufw + gufw    inbound firewall and its GUI
#   OpenSnitch    outbound per-application firewall (daemon + tray UI)
#
# Optional overrides (environment):
#   OS_ACTION=deny|allow|reject        what a prompt does when you don't answer in time   (default: deny)
#   OS_DURATION=always|until-restart|once   duration pre-selected in the prompt            (default: always)
#   OS_TIMEOUT=30                      seconds before the prompt applies OS_ACTION         (default: 30)
#   OS_SEED_RULES=1|0                  baseline allow rules for system services            (default: 1)
#   OS_UFW_ENABLE=1|0                  turn ufw on: deny incoming, allow outgoing          (default: 1)
set -euo pipefail

OS_ACTION="${OS_ACTION:-deny}"
OS_DURATION="${OS_DURATION:-always}"
OS_TIMEOUT="${OS_TIMEOUT:-30}"
OS_SEED_RULES="${OS_SEED_RULES:-1}"
OS_UFW_ENABLE="${OS_UFW_ENABLE:-1}"

case "$OS_ACTION" in deny|allow|reject) ;; *) echo "Invalid OS_ACTION '$OS_ACTION' (deny|allow|reject)." >&2; exit 1 ;; esac
case "$OS_DURATION" in always|until-restart|once) ;; *) echo "Invalid OS_DURATION '$OS_DURATION' (always|until-restart|once)." >&2; exit 1 ;; esac
[[ "$OS_TIMEOUT" =~ ^[0-9]+$ ]] || { echo "OS_TIMEOUT must be a whole number of seconds." >&2; exit 1; }

echo "Installing ufw, gufw and OpenSnitch..."
sudo apt-get update -qq
# qtwayland5 = native Wayland for the Qt5 UI; qt5ct = Catppuccin theme for it
sudo apt-get install -y ufw gufw opensnitch python3-opensnitch-ui qtwayland5 qt5ct

# --- gufw launcher for Hyprland ---
# gufw runs its GUI as root via pkexec, and pkexec drops WAYLAND_DISPLAY / XDG_RUNTIME_DIR,
# so on Wayland the window never opens. This wrapper passes them through (and the dark theme,
# since root doesn't read your GTK settings). Needs a polkit agent: hyprpolkitagent is started
# by hyprland.lua. Fallback if native Wayland misbehaves: GUFW_XHOST=1 gufw-wayland
# (grants root X access to your XWayland session only while gufw is open).
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications"
cat > "$HOME/.local/bin/gufw-wayland" <<'GW_EOF'
#!/usr/bin/env bash
set -euo pipefail
user="$(id -un)"
if [ "${GUFW_XHOST:-0}" = 1 ]; then
    command -v xhost >/dev/null || { echo "xhost missing: sudo apt install x11-xserver-utils" >&2; exit 1; }
    xhost +si:localuser:root >/dev/null
    trap 'xhost -si:localuser:root >/dev/null' EXIT
    pkexec gufw-pkexec "$user"
else
    pkexec env \
        WAYLAND_DISPLAY="${WAYLAND_DISPLAY:?not in a Wayland session}" \
        XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:?not in a Wayland session}" \
        GDK_BACKEND=wayland GTK_THEME=Adwaita:dark \
        gufw-pkexec "$user"
fi
GW_EOF
chmod +x "$HOME/.local/bin/gufw-wayland"
# Point the app-launcher entry (fuzzel) at the wrapper; a user-level .desktop overrides the system one.
if [ -f /usr/share/applications/gufw.desktop ]; then
    sed "s|^Exec=.*|Exec=$HOME/.local/bin/gufw-wayland|" /usr/share/applications/gufw.desktop \
        > "$HOME/.local/share/applications/gufw.desktop"
fi

# --- ufw (gufw is just a front-end for it; it asks for your password via polkit) ---
if [ "$OS_UFW_ENABLE" = 1 ]; then
    if ! sudo ufw status | grep -q '^Status: active'; then
        sudo ufw default deny incoming
        sudo ufw default allow outgoing
        sudo ufw --force enable
    fi
    sudo systemctl enable ufw >/dev/null 2>&1 || true
fi

# --- OpenSnitch baseline rules: system plumbing only, so a missed prompt can't cut your network ---
if [ "$OS_SEED_RULES" = 1 ]; then
    sudo install -d -m 0755 /etc/opensnitchd/rules
    now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    sed "s/@NOW@/$now/g" <<'RULE_EOF' | sudo tee /etc/opensnitchd/rules/allow-system-essentials.json >/dev/null
{
  "created": "@NOW@",
  "updated": "@NOW@",
  "name": "allow-system-essentials",
  "description": "Network management, DNS, time sync and apt (installed by apply-firewall)",
  "enabled": true,
  "precedence": false,
  "nolog": false,
  "action": "allow",
  "duration": "always",
  "operator": {
    "type": "regexp",
    "operand": "process.path",
    "sensitive": false,
    "data": "^(/usr/sbin/NetworkManager|/usr/sbin/wpa_supplicant|/usr/lib/systemd/systemd-(resolved|timesyncd|networkd)|/usr/lib/apt/methods/.+|/usr/bin/apt(-get)?)$",
    "list": []
  }
}
RULE_EOF
    sudo chmod 0644 /etc/opensnitchd/rules/allow-system-essentials.json
fi

sudo systemctl enable --now opensnitch

# --- OpenSnitch UI defaults (~/.config/opensnitch/settings.conf, [global]) ---
# The UI rewrites this file on exit, so close it first and start it again afterwards.
ui_was_running=0
if pgrep -f 'bin/opensnitch-ui' >/dev/null 2>&1; then
    ui_was_running=1
    pkill -f 'bin/opensnitch-ui' || true
    sleep 1
fi

/usr/bin/python3 - "$OS_ACTION" "$OS_DURATION" "$OS_TIMEOUT" <<'OSPY_EOF'
import glob, os, sys
import xml.etree.ElementTree as ET

action, duration, timeout = sys.argv[1:4]

# The settings store combo-box *indexes*, and upstream has reordered the duration list
# between releases (a "12h" entry was added). So read the order from the installed UI.
ui_files = glob.glob("/usr/lib/python3*/dist-packages/opensnitch/res/preferences.ui")

def combo_items(widget):
    for path in ui_files:
        try:
            root = ET.parse(path).getroot()
        except (ET.ParseError, OSError):
            continue
        for w in root.iter("widget"):
            if w.get("class") == "QComboBox" and w.get("name") == widget:
                items = []
                for it in w.findall("item"):
                    s = it.find("./property[@name='text']/string")
                    items.append((s.text or "").strip().lower() if s is not None else "")
                return items
    return []

def index_of(items, *needles):
    for i, text in enumerate(items):
        if any(n in text for n in needles):
            return i
    return None

action_items = combo_items("comboUIAction")
dur_items = combo_items("comboUIDuration")

a_idx = index_of(action_items, action)
if a_idx is None:                       # long-stable order: deny, allow, reject
    a_idx = {"deny": 0, "allow": 1, "reject": 2}[action]

needles = {"always": ("always", "forever"),
           "until-restart": ("until restart", "until reboot"),
           "once": ("once",)}[duration]
d_idx = index_of(dur_items, *needles)

values = {"default_action": a_idx, "default_timeout": int(timeout)}
if d_idx is not None:
    values["default_duration"] = d_idx
else:
    print("Warning: could not read the duration list from the installed UI; set "
          "Preferences > Pop-ups > Duration yourself.", file=sys.stderr)

def set_keys(path, section, vals):
    lines = open(path, encoding="utf-8").read().splitlines() if os.path.exists(path) else []
    hdr = "[%s]" % section
    out, in_sec, found, seen = [], False, False, set()
    def flush():
        for k, v in vals.items():
            if k not in seen:
                out.append("%s=%s" % (k, v))
                seen.add(k)
    for ln in lines:
        s = ln.strip()
        if s.startswith("[") and s.endswith("]"):
            if in_sec:
                flush()
            in_sec = (s == hdr)
            found = found or in_sec
        elif in_sec and "=" in s and s[0] not in ";#":
            k = s.split("=", 1)[0].strip()
            if k in vals:
                out.append("%s=%s" % (k, vals[k]))
                seen.add(k)
                continue
        out.append(ln)
    if in_sec:
        flush()
    if not found:
        if out and out[-1].strip():
            out.append("")
        out.append(hdr)
        flush()
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")

conf = os.path.expanduser("~/.config/opensnitch/settings.conf")
os.makedirs(os.path.dirname(conf), exist_ok=True)
set_keys(conf, "global", values)
print("OpenSnitch UI defaults written to %s: %s" % (conf, values))
OSPY_EOF

if [ "$ui_was_running" = 1 ] || { [ -n "${WAYLAND_DISPLAY:-}" ] && [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; }; then
    setsid env QT_QPA_PLATFORMTHEME=qt5ct opensnitch-ui >/dev/null 2>&1 </dev/null &
fi

echo
echo "ufw:       $(sudo ufw status | head -n1)"
echo "opensnitch: $(systemctl is-active opensnitch)"
echo "Open the firewall GUI with: gufw-wayland (or fuzzel > Firewall Configuration). OpenSnitch lives in the waybar tray."
echo "Prompt answers are saved as rules in /etc/opensnitchd/rules/ (edit them from the OpenSnitch window > Rules tab)."
FW_EOF
chmod +x "$HOME/.local/bin/apply-firewall"


if [ -t 0 ]; then
    if ! command -v gtkgreet >/dev/null 2>&1 || ! command -v cage >/dev/null 2>&1 \
        || [ ! -f /etc/greetd/gtkgreet.css ] || [ ! -x /etc/greetd/launch-greeter ] \
        || ! cmp -s "$C/greetd/environments" /etc/greetd/environments \
        || ! cmp -s "$C/greetd/launch-greeter" /etc/greetd/launch-greeter \
        || ! cmp -s "$C/greetd/config.toml" /etc/greetd/config.toml \
        || ! cmp -s "$C/greetd/gtkgreet.css" /etc/greetd/gtkgreet.css; then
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

if [ -t 0 ]; then
    printf "Install firewall stack (gufw + OpenSnitch with compact floating prompts)? [Y/n] "
    read -r fw_ans || true
    case "${fw_ans:-Y}" in
        [Yy]*|"") "$HOME/.local/bin/apply-firewall" || echo "Firewall setup did not finish; run ~/.local/bin/apply-firewall anytime." ;;
        *) echo "Skipped firewall setup; run ~/.local/bin/apply-firewall anytime." ;;
    esac
else
    echo "Run ~/.local/bin/apply-firewall to install gufw + OpenSnitch."
fi

if [ -t 0 ]; then
    printf "Install optional silent boot & Catppuccin Mocha Plymouth splash (%s)? (edits GRUB/initramfs) [y/N] " "ring"
    read -r bs_ans || true
    case "${bs_ans:-N}" in
        [Yy]*) "$HOME/.local/bin/apply-bootsplash" || echo "Skipped boot splash setup; run ~/.local/bin/apply-bootsplash anytime." ;;
        *) echo "Skipped boot splash setup; run ~/.local/bin/apply-bootsplash anytime (STYLE=ring|dots|bar)." ;;
    esac
else
    echo "Optional: run ~/.local/bin/apply-bootsplash for silent boot + Catppuccin Mocha Plymouth splash."
fi

echo "Done. Now reboot: sudo reboot"
