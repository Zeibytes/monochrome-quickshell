import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

ShellRoot {
    id: root

    property bool dashboardOpen: false

    property int volumeLevel: 0
    property string activeWindow: "Desktop"
    property string currentLayout: "Tiled"

    property string fontFamily: "Departure Mono Nerd Font"
    property int fontSize: 12

    property color colBg: "#050505"
    property color colFg: "#eeeeee"
    property color colActive: "#eeeeee"
    property color colAccent: "#aaaaaa"
    property color colMuted: "#555555"
    property color colBorder: "#444444"

    Process {
        id: volumeProcess

        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]

        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/Volume:\s*([\d.]+)/)

                if (match)
                    root.volumeLevel = Math.round(Number(match[1]) * 100)
            }
        }

        Component.onCompleted: running = true
    }

    Process {
        id: windowProcess

        command: [
            "sh", "-c",
            "hyprctl activewindow -j | jq -r '.title // empty'"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim()
                root.activeWindow = value || "Desktop"
            }
        }

        Component.onCompleted: running = true
    }

    Process {
        id: layoutProcess

        command: [
            "sh", "-c",
            "hyprctl activewindow -j | jq -r 'if .floating then \"Floating\" elif .fullscreen == 1 then \"Fullscreen\" else \"Tiled\" end'"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim()

                if (value)
                    root.currentLayout = value
            }
        }

        Component.onCompleted: running = true
    }

    Timer {
        interval: 2000
        running: true
        repeat: true

        onTriggered: {
            if (!volumeProcess.running)
                volumeProcess.running = true
        }
    }

    Timer {
        interval: 500
        running: true
        repeat: true

        onTriggered: {
            if (!windowProcess.running)
                windowProcess.running = true

            if (!layoutProcess.running)
                layoutProcess.running = true
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (!windowProcess.running)
                windowProcess.running = true

            if (!layoutProcess.running)
                layoutProcess.running = true
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar

            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            implicitHeight: 30
            color: root.colBg

            margins {
                top: 0
                bottom: 0
                left: 0
                right: 0
            }

            Rectangle {
                anchors.fill: parent
                color: root.colBg

                RowLayout {
                    anchors.fill: parent
                    spacing: 0

                    Item {
                        width: 6
                    }

                    Text {
                        text: "/zei"
                        color: root.colActive

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize
                        font.bold: true

                        Layout.preferredWidth: 34
                        Layout.alignment: Qt.AlignVCenter

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                root.dashboardOpen = !root.dashboardOpen
                            }
                        }
                    }

                    Item {
                        width: 6
                    }

                    Repeater {
                        model: 9

                        Rectangle {
                            required property int index

                            Layout.preferredWidth: 18
                            Layout.preferredHeight: bar.height

                            color: "transparent"

                            readonly property var workspace:
                                Hyprland.workspaces.values.find(
                                    ws => ws.id === index + 1
                                ) ?? null

                            readonly property bool isActive:
                                Hyprland.focusedWorkspace?.id === index + 1

                            readonly property bool hasWindows:
                                workspace !== null

                            Text {
                                anchors.centerIn: parent
                                text: parent.index + 1

                                color: parent.isActive
                                    ? root.colActive
                                    : parent.hasWindows
                                        ? root.colAccent
                                        : root.colMuted

                                font.family: root.fontFamily
                                font.pixelSize: root.fontSize
                                font.bold: parent.isActive
                            }

                            Rectangle {
                                width: 10
                                height: 2

                                anchors {
                                    horizontalCenter: parent.horizontalCenter
                                    bottom: parent.bottom
                                }

                                color: parent.isActive
                                    ? root.colActive
                                    : "transparent"
                            }

                            MouseArea {
                                anchors.fill: parent

                                onClicked: {
                                    Hyprland.dispatch(
                                        "workspace " + (parent.index + 1)
                                    )
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 13
                        Layout.leftMargin: 5
                        Layout.rightMargin: 5
                        Layout.alignment: Qt.AlignVCenter

                        color: root.colBorder
                    }

                    Text {
                        text: root.currentLayout
                        color: root.colAccent

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize

                        Layout.rightMargin: 8
                    }

                    Text {
                        text: root.activeWindow
                        color: root.colFg

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize

                        Layout.leftMargin: 4
                        Layout.fillWidth: true

                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }

                    Text {
                        text: "VOL:" + root.volumeLevel + "%"
                        color: root.colFg

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize
                        font.bold: true

                        Layout.leftMargin: 6
                        Layout.rightMargin: 8
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 13
                        Layout.rightMargin: 8
                        Layout.alignment: Qt.AlignVCenter

                        color: root.colBorder
                    }

                    Text {
                        id: clock

                        function update() {
                            text = Qt.formatDateTime(
                                new Date(),
                                "ddd, MMM dd - HH:mm"
                            )
                        }

                        Component.onCompleted: update()

                        color: root.colActive

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize
                        font.bold: true

                        Layout.rightMargin: 8

                        Timer {
                            interval: 1000
                            running: true
                            repeat: true
                            onTriggered: clock.update()
                        }
                    }

                    Item {
                        width: 5
                    }
                }
            }
        }
    }

    Dashboard {
        id: dashboard
        opened: root.dashboardOpen
    }
}
