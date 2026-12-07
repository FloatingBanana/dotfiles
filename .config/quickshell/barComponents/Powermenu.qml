import Quickshell
import QtQuick
import qs.style
import qs.elements

DisplayText {
	id: root
	text: " 󰐥 "
	onPressed: () => Quickshell.execDetached({
		command: ["sh", "-c", "$HOME/scripts/powermenu.sh"]
	})
}
