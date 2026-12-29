# Stickman SDDM

a neon arcade **stick fight** theme for [SDDM] , built using QML and QtQuick.

your selected Linux user and desktop envirnment became fighers in a AI-Powered(small decision engine ) battle. Enter your password wile they fight , or click the arena and take control yourself.


   ![Stickman Game Gameplay](assets/stick-fight-gameplay.gif)
## About the Project 
- **project Idea:** so i use arch and i control every aspect of linux and initially i was uusing the sddm without any themeing , and its looks very bad so i decided to create my own so i will not get bored.
- **Concept:** this fight was between the user and the window manager that the person was using like me i use hyprland and niri , both looks cool , 


## Features 

- **AI Demo Mode:** continuous AI-controllled(decision engine) battles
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



## Tech Stack
- QML
- SDDM
- Linux

## Challenges
so the biggest challenge that i faced was to create the initial movement as i need to check for each pixel movement and when i was able to shotout that after around 1 hr through tutorials , then the next biggest problem that i was facing was the opponents decision engine how it will fight , how each move was defined , even though i was able to create a basic one with the help of ai but that was not that much good and hopefully i will try to made it better later .



## Installation

To install the theme to the sddm just copy and paste the blow command , 

install dependencies

- for arch 

```bash 
sudo pacman -S --needed sddm qt5-base qt5-declarative qt5-quickcontrols2 qt5-multimedia
```
- for dabian

```bash
sudo apt update
sudo apt install sddm qml-module-qtquick2 qml-module-qtquick-controls2 qml-module-qtquick-layouts qml-module-qtmultimedia
```
- for fedora

```bash
sudo dnf install sddm qt5-qtbase qt5-qtdeclarative qt5-qtquickcontrols2 qt5-qtmultimedia
```

to install/Test the sddm

```bash
git clone https://github.com/hrkDev1/stickman-sddm.git
cd stickman-sddm
chmod +x install-sddm.sh
./install-sddm.sh
```

## Testing

Preview without installing and also you can test it seeing the demo section too 

```bash
sddm-greeter --test-mode --theme path
```

## Rollback
Restore your previous theme:

```bash
./revert-sddm.sh
```


## Demo 
For Demo , you can run the wrapper that allow to play the game and test the auth config its a sddm command wrapper , so this allow to test the game in mac and linux both but both needs to install the dependencied first , 

- Arch:
```bash
sudo pacman -S --needed qt5-base qt5-declarative qt5-quickcontrols2 qt5-multimedia
```
- Debian/Ubuntu:
```bash
sudo apt install qml-module-qtquick2 qml-module-qtquick-controls2 qml-module-qtquick-layouts qml-module-qtmultimedia
```
- Fedora:
```bash
sudo dnf install qt5-qtbase qt5-qtdeclarative qt5-qtquickcontrols2 qt5-qtmultimedia
```

```bash
curl -LO https://github.com/hrkDev1/stickman-sddm/releases/latest/download/stickman-sddm-demo
chmod +x stickman-sddm-demo
./stickman-sddm-demo
```
 
just run the command and run it 

## AI Assistant 

so i have used ai in the end part of the project when i was trying to create a decision engine it was created with the ai assistant and , then there is one bug in the stickman moment that didnot allow it to move so i have solved that with it  , then the next issue is adding animations  , even though the movements were created by me only. and maybe some more small tweaks i dont remember.

## Credits

so this credit is for the opensource websites whose voices i have used in the case , even though its not needed but its better to acknowledge the persons hardwork 


- Hit sound variations adapted from **Punch, slap, n' kick.wav** by [CGEffex](https://freesound.org/people/CGEffex/sounds/98341/), licensed under [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/).
