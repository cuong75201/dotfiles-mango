import QtQuick
import Quickshell.Services.Pipewire

Pill {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null
    readonly property int volume: audio ? Math.round(audio.volume * 100) : 0
    readonly property bool muted: audio ? audio.muted : false

    icon: muted ? "󰝟" : ""
    label: muted ? "Muted" : volume + "%"
    tone: "subtle"
    clickable: true

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }
}
