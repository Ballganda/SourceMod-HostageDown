# SourceMod – HostageDown

## Overview

"Fork" of the work started by dalto from https://forums.alliedmods.net/showthread.php?t=60056

HostageDown is a lightweight SourceMod plugin for **Counter-Strike: Source** that announces when a player kills a hostage. The message is printed to chat with configurable colors, formatting, and visibility rules.

The plugin is designed to be **simple, performant, and highly configurable**, with all behavior controlled via ConVars.

All updates and testing have been done with **Counter-Strike: Source** specifically in mind; behavior in other Source engine games has not been evaluated.

---

## Features

* Chat notification when a hostage is killed
* Displays:

  * Team (`CT`, `T`, or `S`)
  * Player name
* Fully configurable colors using **MoreColors**:

  * CT player name color
  * Terrorist player name color
  * No-team / spectator color
  * `[HostageDown]` prefix color
  * Message text color
* Fully configurable message prefix and message body
* Optional **admin-only visibility** for messages
* Configurable admin flag requirement (supports multiple flags)
* Bots are **not ignored** (bot hostage kills are reported)
* Minimal performance impact (event-based only)

---

## Configuration Philosophy

This plugin **does not auto-generate a config file** by design.

All ConVars are intended to be placed manually in `server.cfg` (or a shared config file that you exec), which provides cleaner multi-server setups IMO.

This makes the plugin especially suitable for environments running **multiple servers with shared game files and separate sourcemod folders**.

---

## ConVars

### Core

```cfg
sm_hostagedown_enable "1"              // Enable or disable the plugin
```

---

### Message Formatting

```cfg
sm_hostagedown_prefix "HostageDown"    // Text used in the prefix
sm_hostagedown_color_prefix "{green}"  // Color of the [HostageDown] prefix

sm_hostagedown_message "killed a hostage!!!" // Message body text
sm_hostagedown_color_message "{default}"     // Color of the message text
```

---

### Team Colors

```cfg
sm_hostagedown_color_ct "{blue}"       // CT player name color
sm_hostagedown_color_t "{red}"          // Terrorist player name color
sm_hostagedown_color_none "{default}"   // Spectator / unassigned color
```

---

### Admin-Only Visibility (Optional)

```cfg
sm_hostagedown_admin_only "0"           // 0 = visible to everyone, 1 = admins only
sm_hostagedown_admin_flag "o"            // Required admin flag(s) (default: custom1)
```

* Supports multiple flags (example: `"bo"`)
* Empty flag string means allow all admins

---

## Notes

* Requires **MoreColors** (`morecolors.inc`) to be installed to compile
* No per-frame or per-tick hooks

---

## Compatibility

* Game: Counter-Strike: Source
* Compiled on SourceMod: 1.12
* Supports bots and human players
