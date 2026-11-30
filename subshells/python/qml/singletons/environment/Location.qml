pragma Singleton
import QtQuick
import Quickshell
import shell.services as Host
import Ryoku.Ui.Singletons as RyokuUi

// Ryoku owns the location: its weather daemon resolves the place typed in
// Ryoku's settings, or falls back on its own lookup when none is set. Python
// names that result and writes the place back to the same Ryoku setting; it no
// longer geolocates by IP itself as upstream's location.sh did.
Singleton {
    id: root

    readonly property string place: Host.Config.weatherLocation || ""
    readonly property string city: Host.Weather.city || ""
    readonly property bool isDetecting: Host.Weather.status === "loading"

    readonly property var locationData: ({
        city: root.city,
        location: Host.Weather.location,
        setting: root.place !== "" ? root.place : "auto",
        updated: Host.Weather.updatedAt
    })

    signal locationUpdated()
    onLocationDataChanged: root.locationUpdated()

    // An empty place hands the lookup back to the daemon.
    function setPlace(query) {
        RyokuUi.ShellSettings.patch("weatherLocation", String(query || "").trim());
    }

    function detectAuto() {
        root.setPlace("");
    }
}
