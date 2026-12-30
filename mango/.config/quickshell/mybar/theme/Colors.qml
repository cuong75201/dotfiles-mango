pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property color primary: adapter.primary
    readonly property color secondary: adapter.secondary
    readonly property color background: adapter.background
    readonly property color surface: adapter.surface
    readonly property color textOnSurface: adapter.textOnSurface

    FileView {
        path: Quickshell.env("HOME")
              + "/.local/state/quickshell/colors.json"

        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: adapter

            property string primary: "#b4c5ff"
            property string secondary: "#bbc4dc"
            property string background: "#111318"
            property string surface: "#111318"
            property string textOnSurface: "#e2e2e9"
        }
    }
}
