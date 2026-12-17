# Caelestia Beat Particle Visualizer

A music reactive particle layer for the Caelestia desktop shell. It covers the desktop background and keeps the particles as glowing shapes while they respond to the audio spectrum and beat events.

## Features

- **Looks:** dots, snowflakes, hearts, stars, or green and red `0`/`1` symbols
- **Movement:** random drift, snowfall, or fire rise
- **Controls:** turn the particles on or off; toggle wallpaper colors, random twinkle, and beat glow
- **Audio response:** CAVA spectrum energy and Caelestia's beat tracker drive the movement and glow
- **Saved choices:** appearance, movement, and toggles persist between shell restarts

## Requirements

- Linux running a Wayland desktop with **Caelestia Shell 2.5.0**
- An editable Caelestia config at `~/.config/quickshell/caelestia`
- Caelestia's normal Quickshell, CAVA/libcava, Aubio, PipeWire, and audio dependencies working
- The shell's desktop visualizer enabled in Caelestia settings

This is an add-on for Caelestia, not a standalone desktop app. The included integration patch targets the upstream [v2.5.0 release](https://github.com/caelestia-dots/shell/releases/tag/v2.5.0). A later Caelestia version may have changed the files the patch edits.

## Install

1. Install and start Caelestia Shell using the [official instructions](https://github.com/caelestia-dots/shell#installation).
2. Make sure the editable Caelestia config is at `~/.config/quickshell/caelestia`. For a fresh setup based on the supported version, the upstream project documents keeping an editable shell checkout there:

   ```bash
   git clone --branch v2.5.0 --depth 1 https://github.com/caelestia-dots/shell.git ~/.config/quickshell/caelestia
   ```

   If that folder already contains the editable Caelestia config, keep it and continue. Don't clone over an existing folder. A packaged Caelestia installation still needs its normal runtime dependencies; this checkout provides the editable QML config.

3. Download or clone this project, open a terminal in its folder, and run:

   ```bash
   chmod +x install.sh
   ./install.sh
   caelestia shell -r
   ```

   To install into a config folder at another location, pass its path:

   ```bash
   ./install.sh /path/to/quickshell/caelestia
   ```

The installer checks that the Caelestia files match the patch, saves backups under `~/.local/state/particle-beat-visualizer/backups/`, and stops without changing anything if the patch doesn't match. By default, it changes only the user config and doesn't install packages.

Each install starts with the visualizer defaults. The original computer's saved choices aren't included in the bundle.

## Use it

Open Caelestia **Settings → Wallpaper & style → Music particles**. Turn on **Particle visualizer**, choose **Movement** and **Appearance**, then press **Apply**. The other switches control wallpaper coloring, random twinkle, and beat glow.

For `0 and 1`, the symbols use green and red regardless of the wallpaper palette toggle. Every appearance can be combined with any movement.

## Uninstall

Run the included restore script. It restores the original files from the most recent installer backup:

```bash
./uninstall.sh
```

Or select a particular backup:

```bash
./uninstall.sh ~/.local/state/particle-beat-visualizer/backups/BACKUP_FOLDER
```

Then restart Caelestia:

```bash
caelestia shell -r
```

## Files

```text
files/
  modules/background/ParticleField.qml
  modules/background/assets/       # particle shapes
  services/ParticleVisualizerSettings.qml
patches/caelestia-2.5.0.patch       # connects the layer and adds its settings UI
install.sh
uninstall.sh
```

The installer adds the particle layer to Caelestia's existing desktop visualizer and adds the controls to the existing Wallpaper & style page. It doesn't replace the entire shell or wallpaper configuration.

## Compatibility and attribution

This is an unofficial Caelestia Shell modification. Its integration patch is based on Caelestia Shell v2.5.0. Use a Quickshell build that works with the installed Caelestia/Qt version. The project is licensed under GPL-3.0; see [LICENSE](LICENSE). Caelestia Shell is maintained by [caelestia-dots](https://github.com/caelestia-dots/shell) and is not affiliated with this add-on.
