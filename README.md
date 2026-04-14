# FABrinth

## Overview

**FABrinth** is a 2D retro arcade-style action game developed as a Portland State University Capstone project in Godot. The project combines pixel-art assets, character selection, local multiplayer support, score tracking, scene-based UI flow, and controller support into a playable desktop game.

From a computer science and software engineering perspective, the game is organized around a **scene graph architecture** using reusable `.tscn` scenes and modular GDScript components. Core gameplay systems include attract mode, start screen flow, player count selection, character selection, health and points management, pause handling, leaderboard integration, audio state changes, and scene transitions.

## Authors

Angel Kamysz (Team Lead), Juyoung Park, Dabirichi Anokwuru, Brian Cabrera-Diaz, Rowan Sheets, Dino Rahmanovich, Jay Lopez

## Technical Stack

- **Engine:** Godot
- **Language:** GDScript
- **Rendering Path:** OpenGL compatibility renderer (`gl_compatibility`)
- **Target Platforms:** Linux desktop and Windows desktop
- **Art Pipeline:** Aseprite and pixel-art asset workflow -- Done by Dino
- **Project Structure:** Scene-based architecture with scripts under `gdscripts/`, assets under `assets/`, audio under `sound/`, and playable scenes under `scenes/`

## Repository Layout

```text
FABrinth/
├── project.godot              # Engine configuration, input map, renderer settings
├── export_presets.cfg         # Export target configuration
├── gdscripts/                 # Gameplay and UI logic in GDScript
├── scenes/                    # Main scenes, menus, characters, level scenes
├── assets/                    # Sprites, tilemaps, UI art, and source art
├── sound/                     # Music loops and sound effects
└── README.md                  # Project documentation
```

---

# Running the Project in Godot

## Prerequisites

To run the source project directly, install a compatible version of **Godot** on either Linux or Windows. These can also be found
in the Google Drive that is shared with Lorenzo (Sponsor)

## Steps

1. Clone or download the repository.
2. Open **Godot**.
3. Select **Import** and choose the `project.godot` file.
4. Launch the main scene from the editor.

This project uses a **main scene entry point** configured in `project.godot`, so the runtime boot sequence is controlled through the engine configuration rather than manual scene loading each time.

---

# Running as an Executable

## Linux

The project already includes a Linux export preset with the executable configured as:

```text
FABrinth.x86_64
```

### If you downloaded the Linux build directly

1. Download the Linux build files.
2. Open a terminal in the folder containing the executable.
3. Mark it as executable:

```bash
chmod +x fabrinth.x86_64
```

4. Run it:

```bash
./fabrinth.x86_64
```

## Windows

### If you downloaded the Windows build

1. Download the exported Windows build.
2. Extract the archive if needed.
3. Double-click the `.exe` file to launch the game.

---

# Graphics / OpenGL Notes

One issue encountered during development was a **visual quality problem** that looked like a rendering or asset fidelity bug at first. In practice, the root cause was not corrupted sprites, low-resolution source art, or a broken export. It was a **runtime rendering/settings issue**.

## What was happening

During development, the game displayed lower-than-expected visual quality on some machines. The issue appeared to be an OpenGL or export problem, but the real cause was a configuration mismatch in rendering and display behavior.

## What fixed it

The project uses Godot's:

- **OpenGL compatibility renderer** via `gl_compatibility`
- **Canvas texture filtering disabled** for pixel clarity

These settings matter because pixel-art games rely on a stable rendering path and nearest-neighbor presentation. When the wrong display or filtering configuration is used, sprites can appear blurred, inconsistent, or visually degraded.

## Why this matters

This is a good example of the difference between a **content pipeline issue** and a **runtime configuration issue**:

- A content pipeline issue would mean the source art itself was wrong.
- A runtime configuration issue means the engine was displaying correct assets with incorrect settings.

For this project, the quality problem was the second case.

## Troubleshooting visual quality

If visuals look bad on a target machine, check:

- renderer configuration
- texture filtering behavior
- project stretch settings
- fullscreen versus windowed scaling behavior
- GPU compatibility with the selected rendering backend

---

# Input Mapping and Joystick Support

The project uses Godot's **Input Map abstraction**, which decouples gameplay actions from raw hardware input. This means player actions are bound to named commands such as movement, jump, pause, and selection, rather than hardcoding every control directly into gameplay logic.

## Current input design

The project defines action-based input names such as:

- `p1_left`, `p1_right`, `p1_up`, `p1_down`
- `p2_left`, `p2_right`, `p2_up`, `p2_down`
- `pause`
- `select`
- `ui_accept`
- `choose_p1`
- `choose_p2`

This abstraction is important for portability because it allows the same gameplay code to work across:

- keyboard input
- joystick buttons
- joystick axes
- different desktop operating systems

## Joystick notes

Joystick support was an important part of development because controller behavior was not always identical across Windows and Linux. In practice, that means a controller may be detected on both systems while still exposing different button mappings or different behavior for face buttons, axes, or menu navigation.

For that reason, the project relies on **action-based input mapping** rather than device-specific logic wherever possible.

## Why controller mapping can break across operating systems

Even when the same physical controller is used, the following can vary:

- button index assignments
- axis numbering
- driver interpretation
- SDL or system-level gamepad translation
- how Godot receives joypad events on each platform

This is why controller testing must be treated as a **cross-platform input validation problem**, not just a gameplay scripting problem.

## Recommended controller workflow

When validating a joystick build:

1. Confirm the controller is detected by the operating system.
2. Confirm Godot sees input events from the device.
3. Verify that the intended buttons are mapped to the correct Input Map actions.
4. Test menu navigation and in-game movement separately.
5. Re-test on both Linux and Windows, since identical hardware can behave differently between platforms.

---

# Gameplay Systems

## Pause Menu System

The pause menu is implemented as a **UI control state** that can continue processing input while the rest of the game is paused.

### Features

- Resume and Quit options with sprite-based selection
- Keyboard navigation for menu traversal
- Multiple confirmation and cancellation paths
- Centralized pause state handling through the game manager

### Implementation notes

The pause menu extends `Control` and uses `PROCESS_MODE_WHEN_PAUSED`, which allows the pause interface to keep receiving input events even when the main game simulation is frozen. Selection is handled through a texture swap strategy, where one visual indicator changes based on the selected menu index.

The input flow is conceptually:

1. pause key is pressed
2. menu is shown and gameplay is frozen
3. player navigates and confirms a selection
4. game either resumes or quits/reloads

### Debugging lesson

A major issue during development was **input conflict**. Multiple keys mapped to pause-related behavior caused menu interactions to bleed into gameplay. The solution was to isolate pause behavior to a dedicated action, add menu navigation incrementally, and mark handled inputs early so events would not propagate beyond the menu.

## Start Screen / Attract Mode

The game includes an **arcade-style attract mode** that runs before active gameplay begins.

### Features

- bot-driven attract/demo behavior on boot
- player count selection for 1P or 2P
- animated press start visuals
- background music during demo mode
- clean transition from demo mode into gameplay

### State model

The startup flow uses a two-mode design:

**Attract Mode**

- real player entities are hidden or disabled
- a demo bot is active
- start screen UI and animation are visible
- the game waits for player input

**Play Mode**

- attract mode flag is disabled
- demo bot is removed
- real player entities are restored
- character selection is shown

A scene reload is used as a **clean state transition**, rather than trying to patch all state in place. This reduces stale references and makes boot behavior easier to reason about.

## Leaderboard Pipeline

The project also explored a pipeline for persisting leaderboard scores outside the game runtime.

### File-based score output

A straightforward approach is to append scores from Godot into a text file such as `leaderboard.txt`, then use an external watcher script to process new entries.

### Real-time sync concept

A Linux watcher script can monitor the leaderboard file in real time and pipe newly appended scores into MariaDB. This is useful because it separates:

- **game runtime concerns** from
- **database persistence concerns**

That separation makes the system easier to debug and easier to extend later.

---

# Procedural Gameplay and Camera Behavior

## Looping tile mechanism

The game uses a **procedural looping mechanism** for stage progression. A new tile is instantiated from a randomly selected template when the player reaches the current segment, and the tile that moved off-screen is deleted.

This is effectively a lightweight **streaming world model**:

- instantiate next environment chunk
- keep only the currently relevant chunks in memory
- delete stale chunks to avoid unnecessary memory growth

An early implementation tried to use signals for tile deletion, but hierarchy-based management proved more reliable.

## Camera-driven pressure system

The camera continuously shifts its left limit forward, and a corresponding wall advances with it. This prevents players from moving backward indefinitely and creates forward pressure.

As the camera progresses, the game speed can increase. This ties into difficulty scaling and creates an arcade pacing loop where players must keep up with the stage.

## Audio integration with game speed

The project also connects music behavior to gameplay speed thresholds. When the camera speed reaches certain values, the corresponding music track can be triggered. This is an example of **state-coupled audio feedback**, where the soundtrack reinforces rising gameplay intensity.

---

# Art, Visual Assets, and UI Design

The visual side of FABrinth was built around a consistent pixel-art style and a clearly defined user interface language.

## Asset work included

- 32x32 pixel sprites
- 320x200 backgrounds
- menu and leaderboard visuals
- pause screen and character select assets
- scoreboard and other interface elements

## Design goals

The visual pipeline focused on:

- consistent scale and proportions
- strong readability in motion
- recognizable interactive elements
- coherent style across gameplay, UI, and environment art
- organized asset naming and structure for team use

## Typical challenges

Key visual production challenges included:

- maintaining consistent scale across many assets
- aligning visuals to the intended grid system
- balancing color clarity with stylistic cohesion
- organizing assets so other teammates could find and integrate them quickly
- revising assets after seeing them in-engine rather than only in the art editor

---

# Multiplayer and Character Select Notes

The project includes local multiplayer-oriented logic and multiple fixes for input isolation.

## Character select responsibilities

One important requirement was that each player should only be able to control their own character selection. To support this, the system stores default UI controls, remaps the active player's controls into temporary UI actions, and restores the original mappings after selection is complete.

This is a practical example of **context-sensitive input remapping**.

## Multiplayer fixes and contributions

Development work in this area included:

- making each player able to adjust only their own selection
- fixing player 2 character select animations
- implementing death animation behavior for multiplayer
- preventing UI elements like the initials selector from being accessible too early
- fixing edge cases such as uncrouching into level geometry

---

# Developer Appendix: MariaDB and DBeaver Setup

This section documents the SQL environment setup explored for leaderboard persistence and local score management on Linux Mint.

## MariaDB installation

Install the server and client packages:

```bash
sudo apt update
sudo apt install mariadb-server mariadb-client
```

Verify the service:

```bash
sudo systemctl status mariadb
```

Then run the security hardening step:

```bash
sudo mysql_secure_installation
```

## DBeaver installation on Linux Mint

A Snap-based installation path can fail on Linux Mint because Snap may be blocked by default. A reliable alternative is to add the official DBeaver Debian repository and install from there.

Add the GPG key:

```bash
curl -fsSL https://dbeaver.io/debs/dbeaver.gpg.key | sudo gpg --dearmor -o /etc/apt/trusted.gpg.d/dbeaver.gpg
```

Add the repository:

```bash
echo "deb https://dbeaver.io/debs/dbeaver-ce /" | sudo tee /etc/apt/sources.list.d/dbeaver.list
```

Install DBeaver:

```bash
sudo apt update && sudo apt install dbeaver-ce
```

## Common MariaDB issues encountered

### Error 1046: No database selected

When configuring users and permissions inside MariaDB, `Error 1046` can occur if no active database context is selected. One fix is to explicitly switch to the `mysql` system database before creating users or granting privileges:

```sql
USE mysql;
```

### Root access denied in DBeaver

On Linux, MariaDB commonly uses `unix_socket` authentication for the root user. That means the root account may work from a privileged terminal session but fail inside a GUI client such as DBeaver.

The practical fix is to create a separate SQL user for password-based access:

```sql
CREATE USER 'admin'@'localhost' IDENTIFIED BY 'your_secure_password';
GRANT ALL PRIVILEGES ON *.* TO 'admin'@'localhost' WITH GRANT OPTION;
FLUSH PRIVILEGES;
```

Then connect through DBeaver with:

- host: `localhost`
- port: `3306`
- username: `admin`
- password: your chosen password

## Example leaderboard table

A simple leaderboard schema can be created with:

```sql
CREATE DATABASE IF NOT EXISTS godot_scores;
USE godot_scores;

CREATE TABLE leaderboard (
    id INT AUTO_INCREMENT PRIMARY KEY,
    player_name VARCHAR(10),
    score INT,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## Example file watcher approach

A Bash watcher can monitor a leaderboard text file and insert new entries into MariaDB as they are appended. This pattern is useful for prototypes because it avoids coupling database code directly into the game loop.

Core idea:

1. Godot appends `Initials,Score` lines to `leaderboard.txt`
2. `tail -F` detects new lines in real time
3. a shell script parses the line and inserts it into MariaDB

This design is simple, transparent, and easy to debug during development.

---

# Development Notes

This project uses several standard game development and computer science concepts:

- **finite state flow** for boot, character select, gameplay, game over, and leaderboard transitions
- **event-driven input handling** for keyboard and joystick actions
- **scene composition** to separate UI, gameplay, and reusable game objects
- **modular scripting** to isolate gameplay systems into maintainable components
- **cross-platform deployment** through export presets and target-specific executables
- **runtime debugging** through error inspection, input verification, and renderer configuration checks
- **stateful UI management** for pause and start-screen behavior
- **procedural streaming concepts** for tile spawning and cleanup
- **cross-platform input abstraction** for joystick support

---

# Known Areas to Expand Later

This README can still be expanded with:

- full gameplay controls table
- exact export instructions from inside Godot
- release packaging conventions
- screenshot section
- known issues list
- external libraries and asset credits
- build version history
- contributor-by-contributor breakdown
