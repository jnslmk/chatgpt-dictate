import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root

    property string mode: "idle"
    property real level: 0
    property real phase: 0
    readonly property int barCount: 7
    readonly property int maxBar: 14
    readonly property int progressWidth: 28
    readonly property int iconWidth: 14
    readonly property int recordWidth: barCount * 3 + (barCount - 1) * 2
    readonly property int pillWidth: mode === "recording" ? recordWidth : mode === "transcribing" ? progressWidth : mode === "idle" ? 0 : iconWidth
    readonly property string meterFile: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/chatgpt-dictate/meter"

    _visibilityOverride: true
    _visibilityOverrideValue: root.mode !== "idle"

    function updateMeter() {
        const raw = meter.text().trim();
        if (!raw) {
            root.mode = "idle";
            return;
        }
        const parts = raw.split(/\s+/);
        const now = Date.now();
        switch (parts[0]) {
        case "recording":
            if (parts.length >= 3 && now - Number(parts[2]) < 2500) {
                root.mode = "recording";
                root.level = Math.max(0, Math.min(1, Number(parts[1]) || 0));
                return;
            }
            break;
        case "transcribing":
            if (parts.length >= 2 && now - Number(parts[1]) < 120000) {
                root.mode = "transcribing";
                return;
            }
            break;
        case "done":
            if (parts.length >= 2 && now - Number(parts[1]) < 2500) {
                root.mode = "done";
                return;
            }
            break;
        case "empty":
            if (parts.length >= 2 && now - Number(parts[1]) < 2500) {
                root.mode = "empty";
                return;
            }
            break;
        case "error":
            if (parts.length >= 3 && now - Number(parts[2]) < 5000) {
                root.mode = "error";
                return;
            }
            break;
        }
        root.mode = "idle";
    }

    function barSize(index) {
        if (root.mode !== "recording")
            return 2;
        const amplified = Math.min(1, Math.pow(root.level, 0.55) * 1.7);
        const wobble = 0.45 + 0.55 * Math.abs(Math.sin(root.phase * 0.16 + index * 0.95));
        return Math.max(2, Math.round(amplified * root.maxBar * wobble));
    }

    FileView {
        id: meter
        path: root.meterFile
        watchChanges: true
        onFileChanged: meter.reload()
        onLoaded: root.updateMeter()
        onLoadFailed: root.mode = "idle"
    }

    Timer {
        interval: 2000
        running: !meter.loaded
        repeat: true
        onTriggered: meter.reload()
    }

    Timer {
        interval: 250
        running: root.mode !== "idle"
        repeat: true
        onTriggered: root.updateMeter()
    }

    Timer {
        interval: 80
        running: root.mode === "recording"
        repeat: true
        onTriggered: root.phase += 1
    }

    horizontalBarPill: Component {
        Item {
            implicitWidth: root.pillWidth
            implicitHeight: root.maxBar

            Row {
                visible: root.mode === "recording"
                spacing: 2
                anchors.verticalCenter: parent.verticalCenter

                Repeater {
                    model: root.barCount

                    Item {
                        width: 3
                        height: root.maxBar

                        Rectangle {
                            width: 3
                            height: root.barSize(index)
                            radius: 1.5
                            color: Theme.primary
                            anchors.bottom: parent.bottom
                        }
                    }
                }
            }

            Item {
                visible: root.mode === "transcribing"
                width: root.progressWidth
                height: 5
                anchors.centerIn: parent

                Rectangle {
                    anchors.fill: parent
                    radius: 2.5
                    color: Theme.surfaceText
                    opacity: 0.18
                }

                Item {
                    anchors.fill: parent
                    clip: true

                    Rectangle {
                        id: sweep
                        width: 11
                        height: parent.height
                        radius: 2.5
                        color: Theme.primary

                        SequentialAnimation on x {
                            running: root.mode === "transcribing"
                            loops: Animation.Infinite
                            NumberAnimation {
                                from: -11
                                to: root.progressWidth
                                duration: 850
                                easing.type: Easing.InOutQuad
                            }
                        }
                    }
                }
            }

            DankIcon {
                visible: root.mode === "done"
                name: "check"
                size: root.iconWidth
                color: Theme.success
                anchors.centerIn: parent
            }

            DankIcon {
                visible: root.mode === "empty"
                name: "mic_off"
                size: root.iconWidth
                color: Theme.surfaceText
                opacity: 0.6
                anchors.centerIn: parent
            }

            DankIcon {
                visible: root.mode === "error"
                name: "error"
                size: root.iconWidth
                color: Theme.error
                anchors.centerIn: parent
            }
        }
    }

    verticalBarPill: Component {
        Item {
            implicitWidth: root.maxBar
            implicitHeight: root.pillWidth

            Column {
                visible: root.mode === "recording"
                spacing: 2
                anchors.horizontalCenter: parent.horizontalCenter

                Repeater {
                    model: root.barCount

                    Item {
                        width: root.maxBar
                        height: 3

                        Rectangle {
                            width: root.barSize(index)
                            height: 3
                            radius: 1.5
                            color: Theme.primary
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                }
            }

            Item {
                visible: root.mode === "transcribing"
                width: 5
                height: root.progressWidth
                anchors.centerIn: parent

                Rectangle {
                    anchors.fill: parent
                    radius: 2.5
                    color: Theme.surfaceText
                    opacity: 0.18
                }

                Item {
                    anchors.fill: parent
                    clip: true

                    Rectangle {
                        id: sweepVertical
                        width: parent.width
                        height: 11
                        radius: 2.5
                        color: Theme.primary

                        SequentialAnimation on y {
                            running: root.mode === "transcribing"
                            loops: Animation.Infinite
                            NumberAnimation {
                                from: -11
                                to: root.progressWidth
                                duration: 850
                                easing.type: Easing.InOutQuad
                            }
                        }
                    }
                }
            }

            DankIcon {
                visible: root.mode === "done"
                name: "check"
                size: root.iconWidth
                color: Theme.success
                anchors.centerIn: parent
            }

            DankIcon {
                visible: root.mode === "empty"
                name: "mic_off"
                size: root.iconWidth
                color: Theme.surfaceText
                opacity: 0.6
                anchors.centerIn: parent
            }

            DankIcon {
                visible: root.mode === "error"
                name: "error"
                size: root.iconWidth
                color: Theme.error
                anchors.centerIn: parent
            }
        }
    }
}
