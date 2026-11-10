#!/usr/bin/env bash
# Rofi menu to pick the default audio output (sink) and input (source).

rofi_command="rofi -dmenu -i -theme $HOME/.config/rofi/launchers/type-3/style-5.rasi -p"

# Prints "name<TAB>label" lines; label is prefixed with ● for the default device.
list() { # $1 = sinks|sources, $2 = default name
    pactl -f json list "$1" | jq -r --arg def "$2" '
        .[] | select(.name | endswith(".monitor") | not)
        | "\(.name)\t\(if .name == $def then "● " else "  " end)\(.description)"'
}

show_menu() {
    def_sink=$(pactl get-default-sink)
    def_source=$(pactl get-default-source)
    sinks=$(list sinks "$def_sink")
    sources=$(list sources "$def_source")

    options="Outputs"
    while IFS=$'\t' read -r _ label; do [ -n "$label" ] && options+=$'\n'"$label"; done <<<"$sinks"
    options+=$'\n'"Inputs"
    while IFS=$'\t' read -r _ label; do [ -n "$label" ] && options+=$'\n'"$label"; done <<<"$sources"
    options+=$'\n'"Mixer"$'\n'"Exit"

    chosen=$(printf '%s\n' "$options" | $rofi_command "Audio")
    case "$chosen" in
        "" | "Outputs" | "Inputs" | "Exit") ;;
        "Mixer") pavucontrol & ;;
        *)
            name=$(awk -F'\t' -v c="$chosen" '$2 == c {print $1; exit}' <<<"$sinks")
            if [ -n "$name" ]; then
                pactl set-default-sink "$name"
                # Move running streams to the new output
                pactl list short sink-inputs | cut -f1 | while read -r id; do pactl move-sink-input "$id" "$name"; done
            else
                name=$(awk -F'\t' -v c="$chosen" '$2 == c {print $1; exit}' <<<"$sources")
                [ -n "$name" ] && pactl set-default-source "$name"
            fi
            ;;
    esac
}

show_menu
