import QtQuick
import Quickshell
import Quickshell.Io
import qs.style
import qs.elements

DisplayText {
	id: root
	onPressed: () => Quickshell.execDetached({command: ["sh", "-c", "~/scripts/mount-partitions.sh"]})
	onHoveredChanged: () => mountpointsProc.running = root.hovered

	Process {
		id: mountpointsProc
		command: ["sh", "-c", "lsblk -o NAME,SIZE,FSUSED,FSUSE%,MOUNTPOINT | column -t -o '     '"]
		stdout: StdioCollector {
			onStreamFinished: root.tooltipText = text
		}
	}

	Process {
		id: proc
		command: ["lsblk", "-o", "FSUSE%", "--noheadings", "/dev/sdb2"]
		stdout: SplitParser {
			onRead: data => root.text = " " + data
		}
		Component.onCompleted: running = true
	}

	Timer {
		interval: 60000
		running: true
		repeat: true
		onTriggered: proc.running = true
		triggeredOnStart: true
	}
}
