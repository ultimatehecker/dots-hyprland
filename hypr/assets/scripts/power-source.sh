#!/usr/bin/env bash

state=$(busctl --system get-property org.freedesktop.UPower /org/freedesktop/UPower org.freedesktop.UPower OnBattery) || exit 1

case "$1" in battery)
    [[ "$state" == "b true" ]]
    ;;
ac)
    [[ "$state" == "b false" ]]
    ;;
*)
    echo "Usage: power-source.sh {battery|ac}" >&2
    exit 1
    ;;
esac
