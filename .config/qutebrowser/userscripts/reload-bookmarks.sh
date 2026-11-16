#!/usr/bin/sh

BMPATH="$HOME/.config/qutebrowser/bookmarks"

selection="$(ls --ignore='urls' $BMPATH | rofi -dmenu -p 'Select bookmarks file')"
if [[ $? -eq 0 ]]; then
	touch "$BMPATH/$selection"
	ln -fs -T "$BMPATH/$selection" "$BMPATH/urls"
	echo "bookmarks-reload" >> $QUTE_FIFO
fi
