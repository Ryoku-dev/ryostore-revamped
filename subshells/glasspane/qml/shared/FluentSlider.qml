import QtQuick
import QtQuick.Controls

Slider {
    id: slider
    required property var colors
    background: Rectangle {
        x: slider.leftPadding; y: slider.topPadding + (slider.availableHeight-height)/2
        width: slider.availableWidth; height: 4; radius: 2; color: slider.colors.border
        Rectangle { width: slider.visualPosition*parent.width; height: parent.height; radius: 2; color: slider.colors.accent }
    }
    handle: Rectangle {
        x: slider.leftPadding+slider.visualPosition*(slider.availableWidth-width); y: slider.topPadding+(slider.availableHeight-height)/2
        width: 20; height: 20; radius: 10; color: slider.colors.field; border.color: slider.colors.border
        Rectangle { anchors.centerIn: parent; width: slider.pressed ? 10 : 12; height: width; radius: width/2; color: slider.colors.accent }
    }
}
