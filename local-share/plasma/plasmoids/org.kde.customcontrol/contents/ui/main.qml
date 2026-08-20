import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.private.brightnesscontrolplugin

PlasmoidItem {
    id: root

    ScreenBrightnessControl {
        id: screenBrightnessControl
        isSilent: true
    }

    Component.onCompleted: {
        plasmoid.backgroundHints = 0
    }

    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => {
            disconnectSource(sourceName);
        }
    }

    function systemAction(action) {
        if (action === "shutdown") executable.connectSource("qdbus6 org.kde.Shutdown /Shutdown logoutAndShutdown");
        else if (action === "reboot") executable.connectSource("qdbus6 org.kde.Shutdown /Shutdown logoutAndReboot");
        else if (action === "suspend") executable.connectSource("qdbus6 org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager.Suspend true");
    }

    compactRepresentation: Kirigami.Icon {
        source: "preferences-system-power"
        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    fullRepresentation: Item {
        id: container

        implicitWidth: 320
        implicitHeight: 400

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 35

            // --- BOTÕES DE ENERGIA ---
            RowLayout {
                Layout.alignment: Qt.AlignLeft
                spacing: 25

                Kirigami.Icon {
                    source: "system-shutdown"
                    implicitWidth: 36; implicitHeight: 36
                    opacity: mousePower.containsMouse ? 1.0 : 0.85
                    MouseArea {
                        id: mousePower; anchors.fill: parent; hoverEnabled: true
                        onClicked: systemAction("shutdown")
                    }
                }

                Kirigami.Icon {
                    source: "system-reboot"
                    implicitWidth: 36; implicitHeight: 36
                    opacity: mouseReboot.containsMouse ? 1.0 : 0.85
                    MouseArea {
                        id: mouseReboot; anchors.fill: parent; hoverEnabled: true
                        onClicked: systemAction("reboot")
                    }
                }

                Kirigami.Icon {
                    source: "system-suspend"
                    implicitWidth: 36; implicitHeight: 36
                    opacity: mouseSuspend.containsMouse ? 1.0 : 0.85
                    MouseArea {
                        id: mouseSuspend; anchors.fill: parent; hoverEnabled: true
                        onClicked: systemAction("suspend")
                    }
                }
            }

            // --- SEÇÃO DE BRILHO ---
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: screenBrightnessControl.displays

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        required property string displayName
                        required property string label
                        required property int brightness
                        required property int maxBrightness

                        RowLayout {
                            Layout.fillWidth: true
                            PlasmaComponents3.Label {
                                text: label
                                font.bold: true; font.pointSize: 11; color: "#FFFFFF"
                            }
                            Item { Layout.fillWidth: true }
                            PlasmaComponents3.Label {
                                text: Math.round((brightnessSlider.value / maxBrightness) * 100) + "%"
                                font.bold: true; font.pointSize: 11; color: "#FFFFFF"
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Kirigami.Icon { source: "brightness-high"; implicitWidth: 18; implicitHeight: 18 }

                            PlasmaComponents3.Slider {
                                id: brightnessSlider
                                Layout.fillWidth: true
                                from: 0
                                to: maxBrightness
                                value: brightness
                                stepSize: maxBrightness / 100

                                background: Rectangle {
                                    x: brightnessSlider.leftPadding
                                    y: brightnessSlider.topPadding + brightnessSlider.availableHeight / 2 - height / 2
                                    width: brightnessSlider.availableWidth
                                    height: 24
                                    radius: 12
                                    color: Qt.rgba(255, 255, 255, 0.1)

                                    Rectangle {
                                        width: (brightnessSlider.visualPosition * (parent.width - 20)) + 20
                                        height: parent.height
                                        color: "#009688"
                                        radius: 12
                                    }
                                }

                                handle: Rectangle {
                                    id: brightnessSliderHandle
                                    x: brightnessSlider.leftPadding + brightnessSlider.visualPosition * (brightnessSlider.availableWidth - width)
                                    y: brightnessSlider.topPadding + brightnessSlider.availableHeight / 2 - height / 2
                                    implicitWidth: 20
                                    implicitHeight: 20
                                    radius: 10
                                    color: "#FFFFFF"
                                }

                                onMoved: screenBrightnessControl.setBrightness(displayName, value)
                            }
                        }
                    }
                }
            }

            // --- SEÇÃO DE VOLUME ---
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    PlasmaComponents3.Label {
                        text: "Volume"
                        font.bold: true; font.pointSize: 11; color: "#FFFFFF"
                    }
                    Item { Layout.fillWidth: true }
                    PlasmaComponents3.Label {
                        text: Math.round(volumeSlider.value) + "%"
                        font.bold: true; font.pointSize: 11; color: "#FFFFFF"
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Kirigami.Icon { source: "audio-volume-high"; implicitWidth: 18; implicitHeight: 18 }

                    PlasmaComponents3.Slider {
                        id: volumeSlider
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        value: 40

                        background: Rectangle {
                            x: volumeSlider.leftPadding
                            y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                            width: volumeSlider.availableWidth
                            height: 24
                            radius: 12
                            color: Qt.rgba(255, 255, 255, 0.1)

                            Rectangle {
                                width: (volumeSlider.visualPosition * (parent.width - 20)) + 20
                                height: parent.height
                                color: "#009688"
                                radius: 12
                            }
                        }

                        handle: Rectangle {
                            id: volumeSliderHandle
                            x: volumeSlider.leftPadding + volumeSlider.visualPosition * (volumeSlider.availableWidth - width)
                            y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                            implicitWidth: 20
                            implicitHeight: 20
                            radius: 10
                            color: "#FFFFFF"
                        }

                        onMoved: {
                            var volumePercent = (value / 100).toFixed(2);
                            executable.connectSource("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + volumePercent);
                        }
                    }
                    Kirigami.Icon { source: "go-next"; implicitWidth: 16; implicitHeight: 16 }
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
