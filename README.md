# 午夜马戏团 / Midnight Circus

Godot 4 playable demo scaffold for the chapter **空中飞人之夜**.

## Run

Open this folder in Godot 4.x and run `res://scenes/Main.tscn`.

The project targets `320x180` with viewport stretch and nearest texture filtering.

## Controls

- `Space`: advance prep dialogue
- `A / D`: move spotlight
- `Q / E`: cycle spotlight color
- `1`: light / spotlight cue / final choice 1
- `2`: music cue / final choice 2
- `3`: curtain or clown cue / final choice 3
- `4`: machine or wire cue
- `R`: restart the chapter after an ending

## Demo Shape

This prototype focuses on the intended core: controlling a decaying stage performance rather than RPG systems. It includes:

- Interactive black-screen intro and ending cards
- A complete first chapter structure: backstage, control room, main stage, high wire crisis, ending
- Stage control loop
- Audience emotion state
- Aerialist stress, panic, and trust
- Stage anomaly escalation
- CRT-like minimal HUD
- Procedural dark-cabaret background music that reacts to chapter phase and anomaly
- Three final choices
- Restart after ending
