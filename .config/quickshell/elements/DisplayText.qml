import QtQuick
import qs.style
import qs.elements

CustomText {
	id: root
	property var onPressed: null;
	property string tooltipText: "";
	property bool hovered: false;

	Rectangle {
		id: activeBar
		anchors.left: parent.left
		anchors.right: parent.right
		anchors.bottom: parent.bottom
		implicitHeight: 2
		color: root.color
		opacity: 0

		Behavior on opacity {
			NumberAnimation {
				duration: 200
			}
		}
	}

	CustomTooltip {
		id: tooltip
		target: root
		text: root.tooltipText
	}
	
	MouseArea {
		anchors.fill: parent
		hoverEnabled: true
		cursorShape: root.onPressed != null ? Qt.PointingHandCursor : Qt.ArrowCursor
		acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
		onHoveredChanged: {
			if (containsMouse) {
				activeBar.opacity = 1
				if (root.tooltipText !== "") tooltip.show()
			} else {
				activeBar.opacity = 0
				tooltip.hide()
			}
			root.hovered = containsMouse
		}
		onPressed: if (root.onPressed != null) root.onPressed(pressedButtons)
	}
}
