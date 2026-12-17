pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Caelestia.Services
import qs.services

Item {
    id: root

    property bool active: true
    property real lowEnergy: 0
    property real midEnergy: 0
    property real highEnergy: 0
    property real overallEnergy: 0
    property real fluxBaseline: 0
    property var spectrumBaseline: []
    property real speedBurst: 0
    property real lastBeatAt: 0
    property var particles: []

    readonly property int particleCount: Math.max(140, Math.min(260, Math.round(width * height / 8500)))

    visible: active
    clip: false

    function resetParticles(): void {
        if (width <= 0 || height <= 0)
            return;

        const next = [];
        for (let i = 0; i < particleCount; ++i) {
            const angle = Math.random() * Math.PI * 2;
            const speed = 7 + Math.random() * 22;
            const isBright = Math.random() < 0.22;
            const colorIndex = Math.floor(Math.random() * 3);
            next.push({
                x: Math.random() * width,
                y: Math.random() * height,
                size: isBright ? 19 + Math.random() * 17 : 7 + Math.random() * 16,
                alpha: isBright ? 0.54 + Math.random() * 0.28 : 0.2 + Math.random() * 0.3,
                colorIndex: colorIndex,
                nextColorIndex: (colorIndex + 1 + Math.floor(Math.random() * 2)) % 3,
                colorBlend: 0.15 + Math.random() * 0.7,
                binaryDigit: Math.random() < 0.5 ? "0" : "1",
                binaryColor: Math.random() < 0.5 ? "#45ff75" : "#ff405a",
                binaryTimer: 0.2 + Math.random() * 0.9,
                heartTilt: Math.random() * 20 - 10,
                glowBoost: 0.75 + Math.random() * 1.35,
                twinklePhase: Math.random() * Math.PI * 2,
                twinkleRate: 0.55 + Math.random() * 3.2,
                twinkleDepth: 0.18 + Math.random() * 0.48,
                swayPhase: Math.random() * Math.PI * 2,
                swayRate: 0.45 + Math.random() * 1.4,
                swayAmount: 3 + Math.random() * 18,
                fallSpeed: 7 + Math.random() * 22,
                riseSpeed: 10 + Math.random() * 20,
                vx: Math.cos(angle) * speed,
                vy: Math.sin(angle) * speed,
                angle: angle * 180 / Math.PI
            });
        }

        particles = next;
        Qt.callLater(() => {
            for (let i = 0; i < particles.length; ++i)
                syncParticle(i);
        });
    }

    function particleTint(index: int): color {
        if (ParticleVisualizerSettings.particleAppearance === "binary")
            return particles[index]?.binaryColor ?? "#45ff75";

        const palette = [Colours.palette.m3primary, Colours.palette.m3secondary, Colours.palette.m3tertiary];
        const particle = particles[index];
        const first = palette[(particle?.colorIndex ?? index) % palette.length];
        const second = palette[(particle?.nextColorIndex ?? ((index + 1) % palette.length)) % palette.length];
        const mix = particle?.colorBlend ?? 0;
        return Qt.rgba(first.r + (second.r - first.r) * mix,
                       first.g + (second.g - first.g) * mix,
                       first.b + (second.b - first.b) * mix,
                       1);
    }

    function particleAssetName(index: int): string {
        const appearance = ParticleVisualizerSettings.particleAppearance;
        if (appearance === "binary")
            return "particle-binary-" + (particles[index]?.binaryDigit ?? "0") + ".svg";
        if (appearance === "snowflake")
            return "particle-snowflake.svg";
        if (appearance === "hearts")
            return "particle-heart.svg";
        if (appearance === "stars")
            return "particle-star.svg";
        return "particle-glow.svg";
    }

    function syncParticle(index: int): void {
        const particle = particles[index];
        const dot = particleRepeater.itemAt(index);
        if (!particle || !dot)
            return;

        const appearance = ParticleVisualizerSettings.particleAppearance;
        const visualSize = appearance === "binary" ? Math.max(13, Math.min(24, particle.size * 0.72)) : particle.size;
        dot.width = visualSize;
        dot.height = visualSize;
        dot.x = particle.x - dot.width / 2;
        dot.y = particle.y - dot.height / 2;
        const assetName = particleAssetName(index);
        if (dot.currentAsset !== assetName) {
            dot.source = Qt.resolvedUrl("assets/" + assetName);
            dot.currentAsset = assetName;
        }
        dot.rotation = appearance === "snowflake" || appearance === "stars" ? particle.angle
            : appearance === "hearts" ? particle.heartTilt : 0;
        const twinkle = ParticleVisualizerSettings.particleTwinkleEnabled
            ? 1 - particle.twinkleDepth * (0.5 - 0.5 * Math.cos(particle.twinklePhase)) : 1;
        const musicGlow = ParticleVisualizerSettings.particleBeatGlowEnabled
            ? overallEnergy * 0.7 + highEnergy * 0.45 + speedBurst * 2.4 : 0;
        dot.opacity = Math.min(1, particle.alpha * (1 + musicGlow * particle.glowBoost) * twinkle);
    }

    function advance(frameTime: real): void {
        const dt = Math.min(frameTime, 0.05);
        if (dt <= 0)
            return;

        speedBurst = Math.max(0, speedBurst - dt / 0.28);
        const movement = ParticleVisualizerSettings.particleMovement;
        const randomSpeed = 1 + overallEnergy * 1.4 + highEnergy * 0.55 + speedBurst * 25;

        for (let i = 0; i < particles.length; ++i) {
            const particle = particles[i];
            particle.twinklePhase += dt * particle.twinkleRate;
            particle.swayPhase += dt * particle.swayRate;

            if (ParticleVisualizerSettings.particleAppearance === "binary") {
                particle.binaryTimer -= dt;
                if (particle.binaryTimer <= 0) {
                    particle.binaryDigit = Math.random() < 0.5 ? "0" : "1";
                    particle.binaryTimer = 0.2 + Math.random() * 0.9;
                }
            }

            if (movement === "snow") {
                particle.x += (particle.vx * 0.12 + Math.sin(particle.swayPhase) * particle.swayAmount) * dt * randomSpeed;
                particle.y += particle.fallSpeed * dt * randomSpeed;
                if (particle.y > height + 36) {
                    particle.y = -24 - Math.random() * 80;
                    particle.x = Math.random() * width;
                }
                if (particle.x < -24)
                    particle.x = width + 24;
                else if (particle.x > width + 24)
                    particle.x = -24;
            } else if (movement === "fire") {
                const fireSwaySpeed = 1 + overallEnergy * 1.4 + highEnergy * 0.55 + speedBurst * 3;
                particle.x += (particle.vx * 0.12 + Math.sin(particle.swayPhase) * particle.swayAmount) * dt * fireSwaySpeed;
                particle.y -= particle.riseSpeed * dt * randomSpeed;
                if (particle.y < -36) {
                    particle.y = height + Math.random() * height * 0.2;
                    particle.x = Math.random() * width;
                }
                if (particle.x < -24)
                    particle.x = width + 24;
                else if (particle.x > width + 24)
                    particle.x = -24;
            } else {
                particle.x += particle.vx * dt * randomSpeed;
                particle.y += particle.vy * dt * randomSpeed;
                if (particle.x < -24)
                    particle.x = width + 24;
                else if (particle.x > width + 24)
                    particle.x = -24;
                if (particle.y < -24)
                    particle.y = height + 24;
                else if (particle.y > height + 24)
                    particle.y = -24;
            }

            syncParticle(i);
        }
    }

    function triggerBurst(strength: real): void {
        const now = Date.now();
        if (now - lastBeatAt < 90)
            return;

        lastBeatAt = now;
        speedBurst = Math.max(speedBurst, Math.min(1, 0.62 + strength * 0.55));
    }

    function onBeatDetected(): void {
        triggerBurst(Math.max(0.35, lowEnergy * 0.45 + overallEnergy * 0.35));
    }

    onWidthChanged: resetParticles()

    onHeightChanged: resetParticles()

    Connections {
        target: ParticleVisualizerSettings

        function onParticleMovementChanged(): void {
            root.resetParticles();
        }
    }

    Component.onCompleted: resetParticles()

    ServiceRef {
        service: Audio.cava
    }

    ServiceRef {
        service: Audio.beatTracker
    }

    Connections {
        target: Audio.cava

        function onValuesChanged(): void {
            const values = Audio.cava.values;
            const count = values.length;
            if (count === 0)
                return;

            let lowTotal = 0;
            let lowCount = 0;
            let midTotal = 0;
            let midCount = 0;
            let highTotal = 0;
            let highCount = 0;
            let weightedEnergy = 0;
            let weightedFlux = 0;
            let weightTotal = 0;
            const nextBaseline = [];

            for (let i = 0; i < count; ++i) {
                const value = Math.max(0, Math.min(1, Number(values[i]) || 0));
                const position = count > 1 ? i / (count - 1) : 0;
                const weight = position < 0.22 ? 1.65 : position < 0.62 ? 1.15 : 1.3;
                const oldBaseline = Number(root.spectrumBaseline[i]) || 0;
                const flux = Math.max(0, value - oldBaseline);
                const newBaseline = oldBaseline * (value > oldBaseline ? 0.88 : 0.965) + value * (value > oldBaseline ? 0.12 : 0.035);

                nextBaseline.push(newBaseline);
                weightedEnergy += value * weight;
                weightedFlux += flux * weight;
                weightTotal += weight;

                if (position < 0.22) {
                    lowTotal += value;
                    ++lowCount;
                } else if (position < 0.62) {
                    midTotal += value;
                    ++midCount;
                } else {
                    highTotal += value;
                    ++highCount;
                }
            }

            root.spectrumBaseline = nextBaseline;
            root.lowEnergy = lowCount > 0 ? lowTotal / lowCount : 0;
            root.midEnergy = midCount > 0 ? midTotal / midCount : 0;
            root.highEnergy = highCount > 0 ? highTotal / highCount : 0;
            root.overallEnergy = root.overallEnergy * 0.68 + (weightedEnergy / weightTotal) * 0.32;

            const spectralFlux = weightedFlux / weightTotal;
            const threshold = Math.max(0.006, root.fluxBaseline * 1.3);
            if (root.overallEnergy > 0.012 && spectralFlux > threshold)
                root.triggerBurst(Math.min(0.75, spectralFlux * 3.5 + root.lowEnergy * 0.2));

            root.fluxBaseline = root.fluxBaseline * 0.92 + spectralFlux * 0.08;
        }
    }

    Connections {
        target: Audio.beatTracker

        function onBeat(): void {
            root.onBeatDetected();
        }
    }

    Timer {
        interval: 16
        repeat: true
        running: root.active && root.particles.length > 0
        onTriggered: root.advance(interval / 1000)
    }

    Repeater {
        id: particleRepeater

        visible: root.active

        model: root.particles.length

        delegate: Image {
            required property int index

            property string currentAsset: ""

            sourceSize.width: 64
            sourceSize.height: 64
            fillMode: Image.Stretch
            smooth: true
            cache: true
            layer.enabled: true
            layer.effect: MultiEffect {
                colorization: ParticleVisualizerSettings.particleAppearance === "binary" || ParticleVisualizerSettings.particleColorsEnabled ? 1 : 0
                colorizationColor: root.particleTint(index)
            }

            Component.onCompleted: root.syncParticle(index)
        }
    }
}
