#!/usr/bin/env bash

# Prevent multiple lock screens
if pgrep -x hyprlock > /dev/null; then
    exit 0
fi

# Configuration paths.
config="$HOME/.config/hypr/hyprlock.conf"

# Determine the preferred active monitor.
monitor=$(hyprctl -j monitors | jq -r '
    if any(.name == "HDMI-A-1") then
        "HDMI-A-1"
    elif any(.name == "eDP-1") then
        "eDP-1"
    else
        (map(select(.focused))[0].name // .[0].name // "")
    end
')

# Only allow ordinary monitor names.
if [[ ! "$monitor" =~ ^[a-zA-Z0-9_-]+$ ]]; then
    monitor=""
fi

# Create a temporary configuration.
runtime_config=$(mktemp "$XDG_RUNTIME_DIR/hyprlock-XXXXXX.conf") || {
    exec hyprlock --no-fade-in --config "$config"
}

# Remove the temporary configuration after unlocking.
trap 'rm -f "$runtime_config"' EXIT

# Replace the default monitor with the preferred monitor.
if ! sed -E \
    "s/^([[:space:]]*monitor[[:space:]]*=[[:space:]]*)eDP-1[[:space:]]*$/\1$monitor/" \
    "$config" > "$runtime_config"; then
    hyprlock --no-fade-in --config "$config"
    exit $?
fi

# Start the lock screen.
hyprlock --no-fade-in --config "$runtime_config"
