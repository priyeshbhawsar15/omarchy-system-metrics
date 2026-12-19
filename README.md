# System Metrics HUD for Omarchy

Live CPU, GPU and network graphs, memory and graphics-memory rings, and temperatures, as a glass desktop card on monitor DP-4.

## Features

- A glass card titled "System" at the foot of the left column of the DP-4 widget grid (photo frame, Weather, System), 16px below Weather. `Glass.qml` is the token file shared with the other desktop widgets: Aether background at 58% alpha over compositor blur (a Hyprland layer rule installed by arch-setup), 1.2× body text, every colour from the live palette.
- Memory and graphics memory as rings (share used inside, used / total beneath), in the same style as the AI quota cards.
- CPU, GPU and network rows, each with its value (usage and temperature, or download and upload) and a sparkline.
- Usage at or above 90% turns a ring or sparkline to the warning colour; a temperature at or above 90°C turns its value to the warning colour.
- Auto-Hide (left edge, 14px reveal strip, 6×80 handle, 700ms delay) and Pin (Overlay layer); both persist in `~/.local/state/omarchy/system-metrics/settings.json`. Motion follows Omarchy's animation setting.
- CLI helper: `system-metrics-collector once`.

## License

MIT
# Monitor selection

Set `targetScreen` in `~/.config/omarchy/system-metrics.json` to the desired
Hyprland connector name, for example `{"targetScreen": "HDMI-A-1"}`. Changes
reload automatically. When the target is absent or no target is configured,
the HUD uses the second connected screen, then the first. Zero screens creates
no window. Pin and auto-hide preferences remain in the existing state file.
Screen selection regression tests: `node tests/screen-target.test.cjs`.

## Staying clickable over a video wallpaper

While a video wallpaper plays, Omarchy shows a transparent full-screen `omarchy-background` window on the same bottom layer as the desktop widgets, to catch desktop double-clicks. Hyprland stacks windows in a layer by the order they appear, so whenever that catcher appears after the widget it sits on top and swallows every click. `StayClickable.qml` watches Hyprland's `openlayer>>omarchy-background` event and, 150ms later, moves the widget to the background layer for 80ms and back, which puts it on top of the bottom layer again. Pinned widgets are on the overlay layer and are unaffected. `StayClickable.qml` is identical in all six desktop widgets.
