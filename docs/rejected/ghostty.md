# Ghostty

Replaced by [Rex](https://www.superlogical.com/rex) on 2026-12-07. Rex keeps
theme, font and padding in its own Settings, not in `init.lua`, so none of this
carries over automatically. Kept as a record of what the terminal looked like.

```ini
# ~/.config/ghostty/config

# ── Theme ────────────────────────────────────
theme = Catppuccin Macchiato

# ── Font ────────────────────────────────────────────────────────────────────
# OpenMono Nerd = OpenMono + Nerd Font icons (starship's prompt needs them).
# Installed by .chezmoiscripts/run_onchange_before_15-openmono.sh.
font-family = "OpenMono Nerd"
font-style = Regular
font-size = 14
font-thicken = true

# ── Window (Omarchy: padding 14, no rounding, flat) ─────────────────────────
window-padding-x = 14
window-padding-y = 14
window-decoration = true
macos-titlebar-style = tabs
confirm-close-surface = false
resize-overlay = never
window-save-state = never

# ── Cursor (Omarchy: solid block, no blink) ─────────────────────────────────
cursor-style = block
cursor-style-blink = false
shell-integration-features = no-cursor,ssh-env

# ── macOS specifics Omarchy doesn't need ────────────────────────────────────
# Left Option = Alt (so tmux/nvim M- bindings work); right Option keeps
# composing accented characters, which you want on a Belgian layout.
macos-option-as-alt = left
macos-non-native-fullscreen = true

mouse-scroll-multiplier = 0.95
```
