import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root

    property bool opened: false

    property string cpu: "--"
    property string ram: "--"
    property string gpu: "--"
    property string uptime: "--"

    property real slide: 0

    visible: opened || anim.running

    implicitWidth: 420
    implicitHeight: 290

    anchors {
        top: true
        left: true
    }

    margins {
        top: 2
        left: 2
    }

    color: "#050505"

    NumberAnimation {
        id: anim
        target: root
        property: "slide"
        to: root.opened ? 1 : 0
        duration: 180
        easing.type: Easing.OutCubic
    }

    onOpenedChanged: {
        anim.to = opened ? 1 : 0
        anim.restart()

        if (opened && !stats.running)
            stats.running = true
    }

    Process {
        id: stats

        command: [
            "sh", "-c",
            "export LC_ALL=C; " +
            "cpu=$(top -bn1 | awk '/Cpu\\(s\\)/ {for(i=1;i<=NF;i++) if($i ~ /^id,?$/) {printf \"%.0f%%\",100-$(i-1); exit}}'); " +
            "ram=$(free -h | awk '/^Mem:/ {print $3 \" / \" $2}'); " +
            "gpu=; " +
            "for f in /sys/class/drm/card*/device/gpu_busy_percent; do " +
            "case \"$f\" in *-*) continue;; esac; " +
            "if [ -r \"$f\" ]; then gpu=$(cat \"$f\"); break; fi; done; " +
            "up=$(awk '{s=int($1); printf \"%dd %02dh %02dm\",s/86400,(s%86400)/3600,(s%3600)/60}' /proc/uptime); " +
            "if [ -n \"$gpu\" ]; then gpu=\"${gpu}%\"; else gpu=\"N/A\"; fi; " +
            "printf '%s\\n%s\\n%s\\n%s\\n' \"${cpu:---}\" \"${ram:---}\" \"$gpu\" \"$up\""
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                var values = text.trim().split("\n")

                if (values.length >= 4) {
                    root.cpu = values[0]
                    root.ram = values[1]
                    root.gpu = values[2]
                    root.uptime = values[3]
                }
            }
        }
    }

    Timer {
        interval: 3000
        running: root.opened
        repeat: true

        onTriggered: {
            if (!stats.running)
                stats.running = true
        }
    }

    Component.onCompleted: {
        stats.running = true
    }

    // Outer window frame
    Rectangle {
        anchors.fill: parent
        color: "#050505"
        border.width: 1
        border.color: "#444444"

        opacity: root.slide
        y: -12 * (1 - root.slide)

        // Inner subtle border
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            color: "transparent"
            border.width: 1
            border.color: "#171717"
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "zei."
                    color: "#ffffff"
                    font.family: "Departure Mono Nerd Font"
                    font.pixelSize: 17
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: Qt.formatDateTime(new Date(), "HH:mm")
                    color: "#aaaaaa"
                    font.family: "Departure Mono Nerd Font"
                    font.pixelSize: 11
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#333333"
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 6
                rowSpacing: 6

                Repeater {
                    model: [
                        { name: "cpu ", value: root.cpu },
                        { name: "memory ", value: root.ram },
                        { name: "gpu 󰢮", value: root.gpu },
                        { name: "uptime ", value: root.uptime }
                    ]

                    delegate: Rectangle {
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 88

                        color: "#0b0b0b"
                        border.width: 1
                        border.color: "#292929"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 8

                            Text {
                                text: modelData.name
                                color: "#888888"
                                font.family: "Departure Mono Nerd Font"
                                font.pixelSize: 11
                            }

                            Text {
                                text: modelData.value
                                color: "#eeeeee"
                                font.family: "Departure Mono Nerd Font"
                                font.pixelSize: 17
                                elide: Text.ElideRight

                                Layout.fillWidth: true
                            }
                        }
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "/Zei"
                    color: "#aaaaaa"
                    font.family: "Departure Mono Nerd Font"
                    font.pixelSize: 11
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "NixOS"
                    color: "#666666"
                    font.family: "Departure Mono Nerd Font"
                    font.pixelSize: 11
                }
            }
        }
    }
}
