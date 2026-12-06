import QtQuick
Item {
    id: root
    implicitWidth: 24
    implicitHeight: 24
    property color color: "#0078d4"
    // A separated three-pane Ryoku mark, not the Microsoft logo.
    Rectangle { x: 0; y: 0; width: root.width*0.44; height: root.height; radius: 2; color: root.color }
    Rectangle { x: root.width*0.53; y: 0; width: root.width*0.47; height: root.height*0.44; radius: 2; color: root.color }
    Rectangle { x: root.width*0.53; y: root.height*0.53; width: root.width*0.47; height: root.height*0.47; radius: 2; color: root.color }
}
