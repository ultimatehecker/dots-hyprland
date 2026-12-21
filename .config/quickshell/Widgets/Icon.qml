import QtQuick
import QtQuick.Shapes
import "../Common"

Item {
	id: icon
	required property string name
	property color ink: Theme.text
	property int size: 18

	implicitHeight: size
	implicitWidth: size

	readonly property var paths: ({
		arch: "M12 1 L3 22 L9 19 Q9.3 13 12 13 Q14.7 13 15 19 L21 22 L16 11 L13 9 L15 9 Z",
        terminal: "M4 5 L11 12 L4 19 M13 19 H21",
        grid: "M4 4 H10 V10 H4 Z M14 4 H20 V10 H14 Z M4 14 H10 V20 H4 Z M14 14 H20 V20 H14 Z",
        globe: "M21 12 A9 9 0 1 1 3 12 A9 9 0 1 1 21 12 M3 12 H21 M12 3 Q4 12 12 21 Q20 12 12 3",
        code: "M7 7 L2 12 L7 17 M17 7 L22 12 L17 17 M14 3 L10 21",
        folder: "M2 5 H9 L12 8 H22 V20 H2 Z M3 11 H21",
        music: "M9 17 A3 3 0 1 1 6 14 H9 V5 L20 3 V15 A3 3 0 1 1 17 12 H20",
        pause: "M8 5 V19 M16 5 V19",
        play: "M7 4 L20 12 L7 20 Z",
        next: "M5 5 L15 12 L5 19 Z M19 5 V19",
        prev: "M19 5 L9 12 L19 19 Z M5 5 V19",
        lock: "M5 10 H19 V21 H5 Z M8 10 V7 A4 4 0 0 1 16 7 V10 M12 14 V17",
        power: "M12 2 V12 M7 5 A9 9 0 1 0 17 5",
        settings: "M2 8 H6 M10 8 H22 M2 16 H14 M18 16 H22 M10 8 A2 2 0 1 1 6 8 A2 2 0 1 1 10 8 M18 16 A2 2 0 1 1 14 16 A2 2 0 1 1 18 16",
        edit: "M4 16 L17 3 L21 7 L8 20 L3 21 Z M14 6 L18 10",
        speaker: "M3 9 H7 L12 5 V19 L7 15 H3 Z M16 9 Q19 12 16 15 M19 6 Q25 12 19 18",
        mute: "M3 9 H7 L12 5 V19 L7 15 H3 Z M16 10 L21 15 M21 10 L16 15",
        mic: "M9 6 A3 3 0 0 1 15 6 V12 A3 3 0 0 1 9 12 Z M5 11 A7 7 0 0 0 19 11 M12 18 V22 M8 22 H16",
        sun: "M17 12 A5 5 0 1 1 7 12 A5 5 0 1 1 17 12 M12 1 V3 M12 21 V23 M1 12 H3 M21 12 H23 M4 4 L5.5 5.5 M18.5 18.5 L20 20 M4 20 L5.5 18.5 M18.5 5.5 L20 4",
        moon: "M10 3 A9 9 0 1 0 21 14 A9 9 0 0 1 10 3 Z",
        theme: "M21 12 A9 9 0 1 1 3 12 A9 9 0 1 1 21 12 M12 3 V21 M15 6 V18 M18 8 V16",
        ethernet: "M3 3 H21 V17 H15 V21 H9 V17 H3 Z M7 6 V10 M10.3 6 V10 M13.7 6 V10 M17 6 V10",
        wifi: "M2 8 Q12 -1 22 8 M5 12 Q12 5 19 12 M8 16 Q12 12 16 16 M11.6 19.5 H12.4",
        fair: "M5 12 Q12 5 19 12 M8 16 Q12 12 16 16 M11.6 19.5 H12.4",
        weak: "M8 16 Q12 12 16 16 M11.6 19.5 H12.4",
        offline: "M2 8 Q5 5 7 5 M11 4 Q17 3 22 8 M5 12 Q9 9 11 10 M8 16 Q12 12 16 16 M11.6 19.5 H12.4 M3 2 L22 21",
        bluetooth: "M5 6 L18 17 L11 22 V2 L18 7 L5 18",
        battery: "M2 6 H20 V18 H2 Z M22 10 V14",
        charge: "M2 6 H20 V18 H2 Z M22 10 V14 M12 8 L9 12 H13 L10 16",
        bell: "M4 17 Q6 14 6 11 V9 A6 6 0 1 1 18 9 V11 Q18 14 20 17 Z M10 20 Q12 23 14 20",
        dnd: "M3 3 L21 21 M6 8 V12 L4 17 H16 M9 4 A6 6 0 0 1 18 9 V13 M10 20 Q12 23 14 20",
        chip: "M5 5 H19 V19 H5 Z M9 9 H15 V15 H9 Z M9 2 V5 M15 2 V5 M9 19 V22 M15 19 V22 M2 9 H5 M2 15 H5 M19 9 H22 M19 15 H22",
        memory: "M2 6 H22 V17 H2 Z M6 10 V13 M10 10 V13 M14 10 V13 M18 10 V13 M6 17 V20 M12 17 V20 M18 17 V20",
        back: "M14 5 L7 12 L14 19",
        refresh: "M20 10 A8 8 0 1 0 20 15 M20 4 V10 H14",
        check: "M4 12 L10 18 L21 6",
        plane: "M10 9 V4 Q12 0 14 4 V9 L22 14 V16 L14 14 V19 L17 21 V22 L12 21 L7 22 V21 L10 19 V14 L2 16 V14 Z",
        close: "M6 6 L18 18 M18 6 L6 18"
	})

	Shape {
		width: 24
		height: 24
		anchors.centerIn: parent
		scale: icon.size / 24

		ShapePath {
			strokeWidth: icon.name === "arch" ? 0 : 1.8
			strokeColor: icon.ink
			fillColor: icon.name == "arch" ? icon.ink : "transparent"
			capStyle: ShapePath.RoundCap
			joinStyle: ShapePath.RoundJoin

			PathSvg {
				path: icon.paths[icon.name] || icon.path.grid
			}
		}
	}
}
