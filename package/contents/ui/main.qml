import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    property bool awake: false
    readonly property string script: Qt.resolvedUrl("../code/cocaine.sh").toString().replace("file://", "")

    preferredRepresentation: compactRepresentation
    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    Plasmoid.icon: awake ? "system-suspend-inhibited" : "system-suspend-uninhibited"
    toolTipMainText: awake ? "Awake: no sleep, screen stays on" : "Sleeps as usual"
    toolTipSubText: "Click to toggle"

    function run(arg) {
        // The timestamp comment makes every call a new source, so repeated commands still fire.
        exec.connectSource("bash '" + script + "' " + arg + " #" + Date.now());
    }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            root.awake = data["stdout"].trim() === "on";
            disconnectSource(source);
        }
    }

    // Picks up changes made from System Settings too.
    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.run("status")
    }

    // The default compact view draws Plasmoid.icon and toggles `expanded` on click;
    // that click is used as the toggle and the popup is closed straight away.
    fullRepresentation: Item {}
    onExpandedChanged: {
        if (expanded) {
            expanded = false;
            run("toggle");
        }
    }
}
