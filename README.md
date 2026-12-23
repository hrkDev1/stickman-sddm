# Stickman SDDM

a neon arcade **stick fight** theme for [SDDM] , built using QML and QtQuick.

your selected Linux user and desktop envirnment became fighers in a AI-Powered battle. Enter your password wile they fight , or click the arena and take control yourself.


## Features 

- **AI Demo Mode:** continuous AI-controllled battles
- **Playable Combat:** Movement , jumping , crounching block, punch and kicks
- **Session-Based Fighter:** Desktop nv get unique combat stats and ai fight style 
- **Match System:** best of 3 , 60 sec timer , k.o and draw detection.
- **AI Difficulty:** Easy , Medium , and Hard.

- **Supported Sessions:** currently tested on hyprland and niri only , but should support any wayland based wm.


## Controls

| Key | Action |
|---|---|
| `A/D` or `←/→` | Move |
| `W` / `Space` | Jump |
| `S` | Crouch |
| `J` | Punch |
| `K` | Kick |
| `L` | Block |
| `Shift` | Dash |
| `Esc` | Toggle game controls |


## Requirements

- SDDM
- QtQuick 2.15
- QtQuick.Controls 2.15
- QtQuick.Layouts 1.15
- QtMultimedia 5.15

## Installation

```bash
git clone https://github.com/hrDev1/stickman-sddm.git
cd stickman-sddm
./install-sddm.sh
```

## Testing
Preview without installing 

```bash
sddm-greeter --test-mode --theme path
```

## Rollback
Restore your previous theme:

```bash
./revert-sddm.sh
```
baba black bhoo bhooo , hmm yayayay , 
## Credits

- Hit sound variations adapted from **Punch, slap, n' kick.wav** by [CGEffex](https://freesound.org/people/CGEffex/sounds/98341/), licensed under [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/).