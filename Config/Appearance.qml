pragma Singleton

import Quickshell
import QtQuick

// Central design tokens for the whole shell.
// Every widget reads colors / radii / spacing from here so the look stays cohesive.
Singleton {
    id: root

    // ── Color palette (dark, desaturated — Tokyo Night inspired) ──────────
    readonly property color background:  "#1A1B26"
    readonly property color surface:     "#24283B"
    readonly property color surfaceAlt:  "#2F334D"
    // Translucent fill for glass panels. Hyprland adds the real blur behind it.
    readonly property color glass:       Qt.rgba(0.10, 0.11, 0.16, 0.55)
    readonly property color border:      Qt.rgba(1, 1, 1, 0.08)

    readonly property color textPrimary: "#C0CAF5"
    readonly property color textMuted:   "#7A88CF"
    readonly property color accent:      "#7AA2F7"

    // ── Shape ─────────────────────────────────────────────────────────────
    readonly property int radius:      20
    readonly property int radiusSmall: 12
    readonly property int radiusFull:  999

    // ── Spacing ───────────────────────────────────────────────────────────
    readonly property int spacingS: 8
    readonly property int spacingM: 14
    readonly property int spacingL: 22

    // ── Motion ────────────────────────────────────────────────────────────
    readonly property int animFast: 150
    readonly property int animMed:  300
}
