pragma Singleton

import QtCore

Settings {
    location: Qt.resolvedUrl("../../../caelestia/particle-visualizer-settings.ini")
    category: "ParticleVisualizer"

    property bool particleVisualizerEnabled: true
    property bool particleColorsEnabled: true
    property bool particleTwinkleEnabled: true
    property bool particleBeatGlowEnabled: true
    property string particleMovement: "random"
    property string particleAppearance: "dots"
}
