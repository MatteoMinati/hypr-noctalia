import QtQuick
import "root:/Config"

// Reusable "frosted glass" container.
// It only draws the rounded translucent surface + hairline border;
// the actual background blur is applied by Hyprland via `layerrule = blur, <namespace>`.
Rectangle {
    radius: Appearance.radius
    color: Appearance.glass
    border.color: Appearance.border
    border.width: 1
    antialiasing: true
}
