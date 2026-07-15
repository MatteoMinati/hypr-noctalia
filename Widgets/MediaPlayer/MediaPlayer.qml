import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import "root:/Config"
import "root:/Components"

// Floating media-player widget (bottom-right of the screen).
// Reads track metadata + playback state from any MPRIS player (Spotify, MPD, browser, …)
// through Quickshell's built-in Mpris service — no playerctl polling needed.
PanelWindow {
    id: root

    // ── Active player selection ───────────────────────────────────────────
    // Prefer a player that is currently playing, otherwise fall back to the first one.
    readonly property MprisPlayer player: {
        const list = Mpris.players.values;
        if (!list || list.length === 0)
            return null;
        for (const p of list)
            if (p.playbackState === MprisPlaybackState.Playing)
                return p;
        return list[0];
    }
    readonly property bool hasPlayer: player !== null

    // ── Window: floating layer-shell surface, bottom-right ────────────────
    anchors { bottom: true; right: true }
    margins { bottom: 24; right: 24 }
    implicitWidth: 380
    implicitHeight: 148
    color: "transparent"
    exclusiveZone: 0                              // don't push tiled windows
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "noctalia-mediaplayer"   // ← matched by Hyprland's blur layerrule

    // Hide the whole widget when nothing is playable
    visible: hasPlayer

    // Keep `position` fresh while playing (MPRIS position is pull-based).
    Timer {
        interval: 1000
        running: root.hasPlayer && root.player.playbackState === MprisPlaybackState.Playing
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    GlassPanel {
        anchors.fill: parent

        RowLayout {
            anchors.fill: parent
            anchors.margins: Appearance.spacingM
            spacing: Appearance.spacingM

            // ── Album art (rounded via OpacityMask) ───────────────────────
            Rectangle {
                Layout.preferredWidth: 96
                Layout.preferredHeight: 96
                radius: Appearance.radiusSmall
                color: Appearance.surface

                Image {
                    id: art
                    anchors.fill: parent
                    source: root.hasPlayer ? root.player.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    cache: false
                    visible: false                // shown through the mask below
                }
                OpacityMask {
                    anchors.fill: art
                    source: art
                    visible: art.status === Image.Ready
                    maskSource: Rectangle {
                        width: art.width; height: art.height
                        radius: Appearance.radiusSmall
                        visible: false
                    }
                }
                Text {                            // fallback when there's no cover
                    anchors.centerIn: parent
                    visible: art.status !== Image.Ready
                    text: "♪"                // ♪
                    font.pixelSize: 34
                    color: Appearance.textMuted
                }
            }

            // ── Metadata + progress + controls ────────────────────────────
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Appearance.spacingS

                Text {
                    Layout.fillWidth: true
                    text: root.hasPlayer && root.player.trackTitle ? root.player.trackTitle : "Nothing playing"
                    color: Appearance.textPrimary
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: root.hasPlayer ? root.player.trackArtist : ""
                    color: Appearance.textMuted
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }

                Item { Layout.fillHeight: true }   // spacer

                // Progress bar (click to seek)
                Rectangle {
                    id: track
                    Layout.fillWidth: true
                    height: 4
                    radius: 2
                    color: Appearance.surfaceAlt

                    readonly property real progress:
                        root.hasPlayer && root.player.length > 0
                            ? Math.min(1, root.player.position / root.player.length)
                            : 0

                    Rectangle {
                        width: parent.width * parent.progress
                        height: parent.height
                        radius: parent.radius
                        color: Appearance.accent
                        Behavior on width { NumberAnimation { duration: Appearance.animFast } }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: root.hasPlayer && root.player.canSeek
                        onClicked: (m) => root.player.position = (m.x / width) * root.player.length
                    }
                }

                // Transport controls
                RowLayout {
                    Layout.alignment: Qt.AlignRight
                    spacing: Appearance.spacingS

                    Repeater {
                        model: [
                            { glyph: "⏮", act: "prev",   on: root.hasPlayer && root.player.canGoPrevious },
                            { glyph: root.hasPlayer && root.player.playbackState === MprisPlaybackState.Playing ? "⏸" : "▶",
                                     act: "toggle", on: root.hasPlayer && root.player.canTogglePlaying },
                            { glyph: "⏭", act: "next",   on: root.hasPlayer && root.player.canGoNext }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            width: 34; height: 34
                            radius: Appearance.radiusFull
                            color: hover.containsMouse ? Appearance.surfaceAlt : "transparent"
                            opacity: modelData.on ? 1 : 0.35
                            Behavior on color { ColorAnimation { duration: Appearance.animFast } }

                            Text {
                                anchors.centerIn: parent
                                text: modelData.glyph
                                font.pixelSize: modelData.act === "toggle" ? 18 : 14
                                color: Appearance.textPrimary
                            }
                            MouseArea {
                                id: hover
                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: modelData.on
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (modelData.act === "prev")   root.player.previous();
                                    else if (modelData.act === "next")   root.player.next();
                                    else                                 root.player.togglePlaying();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
