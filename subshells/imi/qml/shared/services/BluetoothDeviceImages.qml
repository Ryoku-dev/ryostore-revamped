pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import shell.services as Host

Singleton {
    readonly property bool enabled: true
    function sourceFor(device) { return Host.BluetoothDeviceImages.sourceFor(device); }
    function sourceForPhone(name) { return Host.BluetoothDeviceImages.sourceForPhone(name); }
    function customImageForPhone(name) { return Host.BluetoothDeviceImages.customImageForPhone(name); }
    function phoneImageFor(name, model) { return Host.BluetoothDeviceImages.phoneImageFor(name, model); }
}
