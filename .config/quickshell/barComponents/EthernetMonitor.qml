import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls
import qs.style
import qs.elements

DisplayText {
	id: root
	onPressed: (pressedButtons) => {if (pressedButtons & Qt.LeftButton) popup.show()}

	property var devices: []
	property var devicesLast: []

	Process {
		id: listDevicesProc
		command: ["sh", "-c", "ls --ignore=lo /sys/class/net/ | xargs -I{} sh -c 'echo {} $(cat /sys/class/net/{}/statistics/rx_bytes) $(cat /sys/class/net/{}/statistics/tx_bytes) $(cat /sys/class/net/{}/operstate)'"]
		stdout: SplitParser {
			onRead: data => {
				if (!data) return

				const values = data.trim().split(/\s+/)
				root.devices.push({name: values[0], download: parseInt(values[1]), upload: parseInt(values[2]), status: values[3]})
			}
		}
		onExited: {
			root.text = root.devices.find(d => d.status === "up") != [] ? "󰛳" : "󰲛"

			const dev = root.devices[0]
			const devLast = root.devicesLast.find(d => d.name === dev.name)

			root.tooltipText = ` ${root.speedText(dev?.upload - devLast?.upload)}  ${root.speedText(dev?.download - devLast?.download)}`
		}
	}

	Timer {
		interval: 2000
		running: true
		repeat: true
		onTriggered: {
			root.devicesLast = root.devices
			root.devices = []
			listDevicesProc.running = true
		}
		triggeredOnStart: true
	}



	function speedText(bytes: int): string {
		let label = "B"
		for (const l of ["Kb", "Mb", "Gb"]) {
			if (bytes < 1024) break
			bytes /= 1024
			label = l
		}
		return `${bytes.toFixed(2)}${label}/s`
	}



	// Tooltip
	CustomPopup {
		id: popup
		width: btLayout.childrenRect.width + 20
		height: btLayout.childrenRect.height + 20
		onVisibleChanged: {
				positionUnderItem(root)
				tailscaleProc.running = true
		}

		Process {
			id: tailscaleProc
			command: ["sh", "-c", "tailscale status"]
			running: true
			stdout: SplitParser {
				onRead: data => {
					if (!data) return

					const values = data.trim().split(/\s+/)
					tailscaleDevicesRep.model.push({ip: values[0], name: values[1], account: values[2], deviceType: values[3], online: values[4] !== "offline,"})
				}
			}
			onStarted: tailscaleDevicesRep.model = []
			onExited: (code, stt) => {
					isUp = code == 0
					if (!isUp) tailscaleDevicesRep.model = []
			}
			
			property bool isUp: false
		}

		Process {
			id: toggleTailscaleProc
			command: ["tailscale", tailscaleProc.isUp ? "down" : "up"]
			onExited: tailscaleProc.running = true
		}

		ColumnLayout {
			id: btLayout
			anchors.margins: 10
			anchors.centerIn: parent
			spacing: 10

			RowLayout {
				Layout.minimumWidth: 300

				CustomText { text: "Tailscale: " }
				Item {Layout.fillWidth: true}
				
				CustomButton {
					height: Style.fontSize + 5
					text: tailscaleProc.isUp ? "Set down" : "Set up"
					onClicked: {
						toggleTailscaleProc.running = true
					}
				}

				CustomButton {
					height: Style.fontSize + 5
					text: "Console"
					onClicked: {
							Quickshell.execDetached({
									command: ["xdg-open", "https://console.tailscale.com/admin/machines"]
						})
					}
				}
			}

			// Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Style.colFg}

			Repeater {
				id: tailscaleDevicesRep
				model: []

				delegate: RowLayout {
					id: itemLayout
					required property var modelData

					Rectangle {
						width: Style.fontSize / 2
						height: Style.fontSize / 2
						color: itemLayout.modelData.online ? Style.colConnected : Style.colMuted
						radius: Style.fontSize
					}

					CustomText { text: itemLayout.modelData.name }
					Item {Layout.fillWidth: true}

					DisplayText {
						text: itemLayout.modelData.ip
						onPressed: () => Quickshell.clipboardText = itemLayout.modelData.ip
					}
				}
			}
		}
	}
}
