#!/usr/bin/bash

FIFONAME="$HOME/.config/qutebrowser/bookmarks/android-tabs"
IP="192.168.0.112"

if [ -f $FIFONAME ]; then
    notify-send "Removing android-tabs fifo"
    rm $FIFONAME
    pkill -f $0
    exit 1
fi

if pgrep adb; then
    notify-send "Adb server already running"
else
    adb start-server
    adb tcpip 55555
    notify-send "Started adb server"
fi

if adb devices | grep $IP | grep "device" && [[ $(adb forward --list) ]]; then
    notify-send "Already connected"
else
    notify-send "Connecting to chrome"
    adb connect "$IP:$(nmap $IP -n -T4 -max-rtt-timeout 200ms -Pn -p 30000-49999 | grep '/tcp open' | sed 's/\/.*//')" || exit 1
    adb forward tcp:9222 localabstract:chrome_devtools_remote || exit 1
    notify-send "Connected to chrome"
fi

notify-send "Creating android-tabs fifo"
touch $FIFONAME

while true; do
    JSON="$(curl "http://localhost:9222/json/list")"
    if [ $? -ne 0 ]; then
        notify-send "Failed to get tabs from chrome"
        break
    fi

    echo $JSON | jq -r ".[] | \"\(.url) \(.title)\"" > $FIFONAME
    if [ $? -ne 0 ]; then
        notify-send "Failed to parse json"
        break
    fi

    echo Looped
    sleep 10s
done

rm $FIFONAME
notify-send "Disconnected"
