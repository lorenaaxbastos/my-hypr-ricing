#!/bin/bash
echo $$ > /tmp/wp_script.pid

HORA=$(date +%H)

if [ "$HORA" -ge 06 ] && [ "$HORA" -lt 18 ]; then
    PERIOD="dia"
else
    PERIOD="noite"
fi

CURR_WS=$(hyprctl activeworkspace -j | jq '.id')

update_wp() {
	[ -z "$1" ] && return

	local active_ws_fmt=$(printf "%02d" "$1")
	local img_path="/home/lorena/WP/ws_${active_ws_fmt}_${2}.mp4"

	if [ -f "$img_path" ]; then
		pkill -9 mpvpaper
		mpvpaper ALL "$img_path" -o "--loop-file=inf hwdec=vaapi" &
	fi
}

trap 'PERIOD="dia"; update_wp "$CURR_WS" "dia"' SIGUSR1
trap 'PERIOD="noite"; update_wp "$CURR_WS" "noite"' SIGUSR2

update_wp "$CURR_WS" "$PERIOD"

while read -r line; do
	CURR_WS=${line#*>>}
	update_wp "$CURR_WS" "$PERIOD"
done < <(socat - UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock | grep --line-buffered "^workspace>>")

# listen_to_hyprland() {
#    while true; do
#	    while read -r line; do
#		    CURR_WS=${line#*>>}
#		    update_wp "$CURR_WS" "$PERIOD"
#	    done < <(socat - UNIX-CONNECT:$(echo $XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock) 2>/dev/null | grep --line-buffered "^workspace>>")
#	    sleep 1
#    done
#}

#listen_to_hyprland &

#wait
