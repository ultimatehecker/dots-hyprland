#!/bin/sh

temp=""

for d in /sys/class/hwmon/hwmon*; do
    [ -r "$d/name" ] && [ -r "$d/temp1_input" ] || continue

    read -r name < "$d/name"

    case "$name" in
        coretemp|k10temp|zenpower)
            read -r value < "$d/temp1_input" || continue

            temp="$((value / 1000))°C"

            break
            ;;
    esac
done

awk -v t="$temp" '
    /^MemTotal:/ {
        total = $2
    }

    /^MemAvailable:/ {
        freeMem = $2
    }

    END {
        if (total)
            printf "%s|%.0f%%\n", t, 100 * (1 - freeMem / total)
    }
' /proc/meminfo
