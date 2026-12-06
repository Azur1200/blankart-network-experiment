# BlanKart Network Experiment — Server & Gameplay Commands Reference

Complete console variable (CVar) and command reference for this build, verified directly against the source tree and separated into three clear parts:

1. **[New Netcode Commands & Options](#1-new-netcode-commands--options)** — added or updated specifically by this network experiment.
2. **[BlanKart Unique Commands & Options](#2-blankart-unique-commands--options)** — native BlanKart features not present in original SRB2Kart / SRB2Kart-Saturn.
3. **[Original SRB2Kart Commands & Options](#3-original-srb2kart-commands--options)** — classic server, gameplay, admin, and console commands inherited from SRB2Kart and SRB2Kart-Saturn.

← Back to [README.md](README.md)

### How to Use This Reference

- Type `option value` in the in-game console or place it in your server config (`kartserv.cfg`). Quote values that contain spaces, e.g. `kartbumpspark "Reset to Blue"`.
- Type an option's name with no value to inspect its current setting.
- **Synchronized rules (`CV_NETVAR`)** apply to everyone in the lobby; in multiplayer, only the server host or a logged-in remote admin can change them. **Host-local** options only configure the server host, and **Client** options only affect your own screen/controls.
- **Flags:**
  - **C** = `CV_CHEAT`: changing it away from its default flags the session as modified/cheats-enabled.
  - **G** = `CV_GUARD`: locked to default in restricted single-player modes such as Record Attack.
  - **—** = neither flag.
- Local graphics, audio volume, color-profile, and internal menu variables are omitted unless they relate to server rules, gameplay, or the new netcode. Addon/Lua commands are outside this list.

### Contents

- [1. New Netcode Commands & Options](#1-new-netcode-commands--options)
  - [1.1 Server-Synced Netcode Rules](#11-server-synced-netcode-rules)
  - [1.2 Client-Side Prediction, Smoothing & Extrapolation](#12-client-side-prediction-smoothing--extrapolation)
  - [1.3 Netcode Diagnostics, Status Command & Updated HUD Option](#13-netcode-diagnostics-status-command--updated-hud-option)
- [2. BlanKart Unique Commands & Options](#2-blankart-unique-commands--options)
  - [2.1 Driving and Collision Rules](#21-driving-and-collision-rules)
  - [2.2 Rings](#22-rings)
  - [2.3 Boost Stacking](#23-boost-stacking)
  - [2.4 Boost Strength and Source Controls](#24-boost-strength-and-source-controls)
  - [2.5 Item Rules, Odds and Balance](#25-item-rules-odds-and-balance)
  - [2.6 Bots, Ratings and Solo Battle](#26-bots-ratings-and-solo-battle)
  - [2.7 Race Ranks and Scoring](#27-race-ranks-and-scoring)
  - [2.8 Server Configuration, Map Voting and Intermissions](#28-server-configuration-map-voting-and-intermissions)
  - [2.9 Host-Local and Sync Diagnostic Options](#29-host-local-and-sync-diagnostic-options)
  - [2.10 BlanKart Server, Map and Admin Commands](#210-blankart-server-map-and-admin-commands)
  - [2.11 Per-Player Gameplay Preferences and Commands](#211-per-player-gameplay-preferences-and-commands)
  - [2.12 BlanKart Testing, Debug and Cheat Options & Commands](#212-blankart-testing-debug-and-cheat-options--commands)
  - [2.13 Dynamically Registered SOC Item Settings](#213-dynamically-registered-soc-item-settings)
- [3. Original SRB2Kart Commands & Options](#3-original-srb2kart-commands--options)
  - [3.1 Match, Race and Battle Rules](#31-match-race-and-battle-rules)
  - [3.2 Host, Networking, Downloads and Master Server Options](#32-host-networking-downloads-and-master-server-options)
  - [3.3 Server Administration and Moderation Commands](#33-server-administration-and-moderation-commands)
  - [3.4 Player, Chat and Server Inspection Commands](#34-player-chat-and-server-inspection-commands)
  - [3.5 Console and Config Scripting Commands](#35-console-and-config-scripting-commands)
  - [3.6 Original Testing, Cheat and Debug Options & Commands](#36-original-testing-cheat-and-debug-options--commands)

---

## 1. New Netcode Commands & Options

These variables and commands were added (or expanded) specifically for this network experiment's client-side movement prediction, packet-loss recovery, visual smoothing, and softer online kart collision.

Sources: [src/cl_predict.c](src/cl_predict.c), [src/d_netcmd.c](src/d_netcmd.c), [src/k_collide.c](src/k_collide.c).

### 1.1 Server-Synced Netcode Rules

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `cl_newcollision` | `On` | `Off`, `On` | Server rule (`CV_NETVAR`). Replaces harsh classic kart-to-kart bounce-teleports with a gentler side-by-side push when racers overlap, keeping close online racing smooth under client-side prediction. | — |
| `cl_newcollision_hardness` | `400` | `0`–`800` | Server rule (`CV_NETVAR`). Tunes the kart-to-kart push strength when `cl_newcollision` is `On`: `0` = pure ghost/pass-through (no pushing; item/invincibility/grow hits still work), `100` = soft smooth push, `400` = default classic SRB2Kart bump strength, `800` = maximum aggressive bumper-car shove. Shared deterministically by both server and client prediction. | — |

### 1.2 Client-Side Prediction, Smoothing & Extrapolation

These are per-client settings (saved in your client config). They do not need to be set on the server.

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `cl_movement` | `On` | `Off`, `On` | Master switch for client-side local kart prediction. When `On`, your kart, camera, HUD, and feedback react immediately to your buttons without waiting on ping; when `Off`, falls back to classic server-delayed movement. | — |
| `cl_movement_maxtics` | `12` | `0`–`16` | Maximum number of 35 Hz game tics your client will predict ahead of the server (`12` tics ≈ 343 ms). Setting `0` disables ahead-of-server prediction. | — |
| `cl_movement_smooth` | `On` | `Off`, `On` | Smoothly glides away small position differences when the server confirms an older tic instead of snapping your kart instantly. | — |
| `cl_movement_smoothrate` | `35` | `1`–`100` | How quickly visual smoothing corrects a mismatch with the server. Higher values snap back faster; lower values blend more gently. | — |
| `cl_netrepeatinput` | `2` | `0`–`3` | Number of extra recent backup inputs packed into every outgoing packet (up to 4 total inputs per packet). Protects against Wi-Fi/internet packet loss so dropped packets don't stall your kart. | — |
| `cl_movement_extrapitems` | `On` | `Off`, `On` | Visually steps nearby thrown/moving items (Orbinauts, Jawz, Ballhogs, etc.) forward along their path so dodging and hits line up with your predicted kart. | — |
| `cl_movement_extrapplayers` | `On` | `Off`, `On` | Visually projects nearby rival karts forward using their last known speed and steering so side-by-side racing, bumping, and passing stay aligned on your screen. | — |

### 1.3 Netcode Diagnostics, Status Command & Updated HUD Option

| Option / Command | Default / Who | Values / Usage | Effect | Flags |
| --- | --- | --- | --- | --- |
| `cl_movement_debug` | `0` (Client) | `0`–`2` | `0` = off; `1` = show live on-screen prediction stats (in-flight tics, correction error, smoothing); `2` = on-screen HUD plus periodic console logs. | — |
| `cl_movement_selftest` | `0` (Client) | `0`–`12` | Offline physics accuracy test. Replays inputs from `N` tics ago through the shadow simulator and checks for exact bit-for-bit agreement with real kart physics (`0` = off). | — |
| `cl_movement_status` | Server or Client (Command) | `cl_movement_status` | Prints a live snapshot of netcode health: on a server, lists every connected node's input queue, packet-loss recoveries, and underruns; on a client, prints sequence numbers, predicted tics, correction errors, and smoothing counters. | — |
| `pingmeasurement` *(updated)* | `Frames` (Client) | `Frames`, `Milliseconds`, **`Both`** | Controls the units shown by `showping`. This fork adds **`Both`**, which displays frame delay and milliseconds (`ms`) stacked together on the HUD. | — |

> **Interaction with existing server options:** When a single-player client connects with prediction enabled, the client drives locally at 0-ping feel without waiting on `lagless` input delay (though `lagless` still controls server delay policy for split-screen or non-predicting clients, and `maxdelay` / `maxdelaytimeout` still guard the server against extreme-ping connections).

---

## 2. BlanKart Unique Commands & Options

These options and commands belong to **BlanKart** itself and do not exist in original SRB2Kart or SRB2Kart-Saturn. This section updates BlanKart's original `SERVCONF.md` defaults/descriptions and adds newer BlanKart commands and variables that were missing from it.

### 2.1 Driving and Collision Rules

† These rules can update the active value before `starttime`; changing them mid-race queues the change for the next round.

Sources: [src/d_netcmd.c](src/d_netcmd.c), [src/k_kart.c](src/k_kart.c), [src/k_collide.c](src/k_collide.c), [src/p_map.c](src/p_map.c), [src/p_inter.c](src/p_inter.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `kartbattlespeed` | `Auto` | `Auto`, `Easy`, `Normal`, `Hard`, `Expert` | Separate speed class selection for Battle mode. Applies before start when allowed; otherwise next round. | — |
| `kartpurpledrift` | `No` | `No`, `Yes` | Enable the fourth (purple) drift-boost charge tier. † | G |
| `kartchaining` | `No` | `No`, `Yes` | Enable boost chaining. † | G |
| `kartchaining_chainoffroad` | `No` | `No`, `Yes` | Allow chained Sneaker time to keep its offroad protection. | — |
| `kartslipdash` | `No` | `No`, `Yes` | Enable the native sliptide/slipdash handling and release mechanic. † | G |
| `kartslopeboost` | `No` | `No`, `Yes` | Enable speed accumulation from slopes. † | — |
| `kartdrafting` | `No` | `No`, `Yes` | Enable slipstream drafting behind other racers. † | G |
| `kartdrafting_closedraft` | `Off` | `Off`, `On` | Allow drafting inside the close-distance dead zone. | — |
| `kartdrafting_closedeadzone` | `640` | Nonnegative integer | Base minimum drafting separation in map units before scaling. | C |
| `kartdrafting_basedistance` | `2560` | Nonnegative integer | Base maximum drafting range; weight, speed, and rules can scale the effective distance. | C |
| `kartairdrop` | `Off` | `Off`, `Light`, `Heavy`, `Fusion` | Air-brake descent mode: `Light` adds downward pull; `Heavy` adds a stronger drop and landing acceleration assist; `Fusion` picks based on accelerator input. † | G |
| `kartairthrust` | `Off` | `Off`, `Burst`, `Flash` | Forward thrust when releasing a charged drift in midair (`Burst` and `Flash` use different strength and decay curves). † | G |
| `kartairthrust_reductionrate` | `0.5` | Nonnegative decimal | Air-drag decay rate for excess airborne momentum in `Burst` mode. | C G |
| `kartairthrust_reductionrate_flash` | `1.5` | Nonnegative decimal | Air-drag decay rate for excess airborne momentum in `Flash` mode. | C G |
| `kartairthrust_power1` | `0.2` | Nonnegative decimal | Base air-thrust strength for drift tier 1. | C G |
| `kartairthrust_power2` | `0.35` | Nonnegative decimal | Base air-thrust strength for drift tier 2. | C G |
| `kartairthrust_power3` | `0.5` | Nonnegative decimal | Base air-thrust strength for drift tier 3. | C G |
| `kartairthrust_power4` | `0.75` | Nonnegative decimal | Base air-thrust strength for drift tier 4. | C G |
| `kartairsuperring_reductionrate` | `0.6` | Nonnegative decimal | Air-drag decay rate for airborne momentum gained from Super Ring use. | C G |
| `karthandleboostsliptide` | `Off` | `Off`, `On` | Allow a strong handling boost to satisfy the sliptide condition. | — |
| `kartrecoverydash` | `No` | `No`, `Yes` | Enable the native recovery spin and charged recovery dash after taking damage. † | G |
| `kartrecoverydash_spinspeed` | `24.0` | Nonnegative decimal | Recovery-spin movement speed parameter (the engine adds 8 to this for its forced top speed). | C G |
| `kartwaterskiplock` | `Yes` | `No`, `Yes` | Require accelerator input to lock out water skipping; heavy air drop bypasses this lockout. † | G |
| `panel_collidemode` | `Hitbox` | `Center`, `Hitbox`, `Graze` | Controls how karts trigger floor sneaker/water/spring panels: `Center` checks only the kart's exact center point (classic behavior), `Hitbox` triggers whenever the kart's hitbox overlaps the panel, and `Graze` grants brief graze forgiveness when brushing a panel edge. | G |
| `trailslow` | `Yes` | `No`, `Yes` | Enable the movement speed penalty while holding/trailing items behind your kart. † | G |
| `playerbump` | `Standard` | `Standard`, `"Only on Ground"`, `None` | Choose standard kart-to-kart bumping, ground-only bumping, or no player bumping. † | G |
| `kart_softbump` | `Off` | `Off`, `On` | Use softer classic player bumps when neither player has a Bubble Shield (independent of `cl_newcollision`). | — |
| `kartbumpspark` | `Remove Charge Only` | `Off`, `"Remove Charge Only"`, `"Reset to Blue"`, `On` | Wall-bounce drift behavior: `Off` clears drift and charge; `Remove Charge Only` drops charge while staying in drift; `Reset to Blue` caps charge at tier 1; `On` keeps drift and charge. † | G |
| `kartbumpspring` | `Yes` | `No`, `Yes` | Keep an active pogo/spring state when bouncing off a wall (`No` clears it). | — |
| `kartantibump` | `0` | Nonnegative integer (seconds) | Disable player-to-player collisions for this many seconds after the race starts. † | — |
| `kartairsquish` | `None` | `Squish`, `Flip-over`, `None` | Damage inflicted when a grown kart collides with a smaller kart in midair. | — |
| `kartfloatysquish` | `Off` | `Off`, `On` | Makes players who get squished by a grown kart pop upward slightly with a tumbling tilt instead of staying glued to the floor. | — |
| `rockshove` | `On` | `Off`, `On` | Allow the rock collision shove mechanic. | G |
| `deathbounces` | `Infinite` | `Infinite` (-1), `None` (0), `5`–`100` (steps) | Maximum number of bounces a dead kart makes during its death animation (`-1` = unlimited). | — |

### 2.2 Rings

Sources: [src/d_netcmd.c](src/d_netcmd.c), [src/p_setup.c](src/p_setup.c), [src/k_kart.c](src/k_kart.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `kartrings` | `No` | `No`, `Yes` | Enable retooled Ring collection and Ring boosting in supported gametypes. Takes effect next round (even if changed during countdown). | G |
| `kartringsmin` | `-20` | `-128`–`0` | Minimum ring balance (maximum ring debt). | — |
| `kartringsmax` | `20` | `0`–`127` | Maximum ring balance a racer can carry. | — |
| `kartringsstart` | `5` | `-128`–`127` | Starting ring count at race initialization when rings are active. | — |

### 2.3 Boost Stacking

Sources: [src/d_netcmd.c](src/d_netcmd.c), [src/k_kart.h](src/k_kart.h), [src/k_kart.c](src/k_kart.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `kartstacking` | `No` | `No`, `Yes` | Combine multiple active speed boosts with diminishing returns instead of only using the single strongest boost. Applies before start or next round. | G |
| `kartstacking_diminishparam` | `0.32` | Nonnegative decimal | Curve parameter used by `sqrt(total + param) - sqrt(param)` for stacked speed boosts. | C G |
| `kartstacking_maxvanillaboost` | `0.375` | Nonnegative decimal | Boost level retained during braking/sliptiding decay (not a global cap on all boosts). | C G |
| `kartstacking_speedboostdropoff` | `0.01` | Nonnegative decimal | Speed-boost decay step during normal stacking decay. | C G |
| `kartstacking_speedboostdropoff_brake` | `0.05` | Nonnegative decimal | Speed-boost decay step while braking or sliptiding. | C G |
| `kartstacking_accelstack` | `Off` | `Off`, `On` | Add acceleration boosts together while stacking instead of taking only the highest one. | G |
| `kartstacking_metabolism` | `Off` | `Off`, `On` | Apply weight-based metabolism scaling to stacked speed and acceleration boosts. | G |

### 2.4 Boost Strength and Source Controls

Despite the `vanillaboost_` prefix, all of these are **BlanKart-unique** tuning controls. They work even with `kartstacking No`; each `*_stackable` toggle decides whether that source joins stacking when `kartstacking Yes` is active. A speed contribution of `0.5` means +50% base speed contribution (not a final 50% multiplier).

Sources: [src/d_netcmd.c](src/d_netcmd.c), [src/k_kart.h](src/k_kart.h), [src/k_kart.c](src/k_kart.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `vanillaboost_sneaker_easyspeedboost` | `0.8317` | Nonnegative decimal | Sneaker speed contribution at Easy speed. | C G |
| `vanillaboost_sneaker_normalspeedboost` | `0.5` | Nonnegative decimal | Sneaker speed contribution at Normal speed. | C G |
| `vanillaboost_sneaker_hardspeedboost` | `0.2756` | Nonnegative decimal | Sneaker speed contribution at Hard speed. | C G |
| `vanillaboost_sneaker_expertspeedboost` | `0.25` | Nonnegative decimal | Sneaker speed contribution at Expert speed. | C G |
| `vanillaboost_sneaker_accelboost` | `8.0` | Nonnegative decimal | Sneaker acceleration contribution. | C G |
| `vanillaboost_sneaker_handleboost` | `0` | Nonnegative decimal | Sneaker handling contribution. | C G |
| `vanillaboost_sneaker_maxgrade` | `3` | Positive integer | Maximum sneaker stack grade/count. | C G |
| `vanillaboost_sneaker_stackable` | `On` | `Off`, `On` | Allow Sneaker boosts to stack when `kartstacking` is enabled. | G |
| `vanillaboost_panel_separate` | `Off` | `Off`, `On` | Track dash-panel boost stacks separately from Sneaker stacks. | G |
| `vanillaboost_panel_maxgrade` | `2` | Positive integer | Maximum separate dash-panel stack grade/count. | C G |
| `vanillaboost_invincibility_speedboost` | `0.375` | Nonnegative decimal | Invincibility speed contribution. | C G |
| `vanillaboost_invincibility_accelboost` | `3.0` | Nonnegative decimal | Invincibility acceleration contribution. | C G |
| `vanillaboost_invincibility_handleboost` | `0` | Nonnegative decimal | Invincibility handling contribution. | C G |
| `vanillaboost_invincibility_stackable` | `On` | `Off`, `On` | Allow Invincibility to stack when `kartstacking` is enabled. | G |
| `vanillaboost_smonitor_speedboost` | `0.75` | Nonnegative decimal | S-Monitor speed contribution. | C G |
| `vanillaboost_smonitor_fastestspeed` | `80` | Nonnegative decimal | Minimum reference for fastest-racer speed used by S-Monitor magnet scaling. | C G |
| `vanillaboost_smonitor_accelboost` | `3.8` | Nonnegative decimal | S-Monitor acceleration contribution. | C G |
| `vanillaboost_smonitor_handleboost` | `0` | Nonnegative decimal | S-Monitor handling contribution. | C G |
| `vanillaboost_smonitor_gripboost_min` | `0` | Nonnegative integer | Minimum lateral-friction easing parameter for S-Monitor. | C G |
| `vanillaboost_smonitor_gripboost_max` | `1500` | Nonnegative integer | Maximum lateral-friction easing parameter for S-Monitor. | C G |
| `vanillaboost_smonitor_stackable` | `On` | `Off`, `On` | Allow S-Monitor to stack when `kartstacking` is enabled. | G |
| `vanillaboost_grow_speedboost` | `0.2` | Nonnegative decimal | Grow speed contribution. | C G |
| `vanillaboost_grow_accelboost` | `0` | Nonnegative decimal | Grow acceleration contribution. | C G |
| `vanillaboost_grow_handleboost` | `0` | Nonnegative decimal | Grow handling contribution. | C G |
| `vanillaboost_grow_stackable` | `Off` | `Off`, `On` | Allow Grow to stack when `kartstacking` is enabled. | G |
| `vanillaboost_altshrink_speedboost` | `0.50` | Nonnegative decimal | Alternative Shrink speed contribution. | C G |
| `vanillaboost_altshrink_accelboost` | `0.15` | Nonnegative decimal | Alternative Shrink acceleration contribution. | C G |
| `vanillaboost_altshrink_handleboost` | `0.45` | Nonnegative decimal | Alternative Shrink handling contribution. | C G |
| `vanillaboost_altshrink_stackable` | `On` | `Off`, `On` | Allow Alternative Shrink to stack when `kartstacking` is enabled. | G |
| `vanillaboost_bubble_speedboost` | `0.35` | Nonnegative decimal | Bubble Shield dash speed contribution. | C G |
| `vanillaboost_bubble_accelboost` | `8.0` | Nonnegative decimal | Bubble Shield dash acceleration contribution. | C G |
| `vanillaboost_bubble_handleboost` | `0` | Nonnegative decimal | Bubble Shield dash handling contribution. | C G |
| `vanillaboost_bubble_stackable` | `Off` | `Off`, `On` | Allow Bubble Shield dash to stack when `kartstacking` is enabled. | G |
| `vanillaboost_flame_speedval` | `0.20` | Nonnegative decimal | Base Flame Shield speed contribution before its variable dash boost. | C G |
| `vanillaboost_flame_accelboost` | `8.0` | Nonnegative decimal | Flame Shield acceleration contribution. | C G |
| `vanillaboost_flame_handleboost` | `0` | Nonnegative decimal | Flame Shield handling contribution. | C G |
| `vanillaboost_flame_stackable` | `On` | `Off`, `On` | Allow Flame Shield to stack when `kartstacking` is enabled. | G |
| `vanillaboost_attraction_speedboost_himin` | `0.42` | Nonnegative decimal | Attraction Shield minimum speed boost at high charge. | C G |
| `vanillaboost_attraction_speedboost_himax` | `0.50` | Nonnegative decimal | Attraction Shield maximum speed boost at high charge. | C G |
| `vanillaboost_attraction_speedboost_normmin` | `0.24` | Nonnegative decimal | Attraction Shield minimum speed boost at normal charge. | C G |
| `vanillaboost_attraction_speedboost_normmax` | `0.32` | Nonnegative decimal | Attraction Shield maximum speed boost at normal charge. | C G |
| `vanillaboost_attraction_accelboost_hi` | `16.0` | Nonnegative decimal | Attraction Shield acceleration contribution at high charge. | C G |
| `vanillaboost_attraction_accelboost_norm` | `8.0` | Nonnegative decimal | Attraction Shield acceleration contribution at normal charge. | C G |
| `vanillaboost_attraction_handleboost` | `0` | Nonnegative decimal | Attraction Shield handling contribution. | C G |
| `vanillaboost_attraction_stackable` | `On` | `Off`, `On` | Allow Attraction Shield to stack when `kartstacking` is enabled. | G |
| `vanillaboost_start_speedboost` | `0.25` | Nonnegative decimal | Starting boost speed contribution. | C G |
| `vanillaboost_start_accelboost` | `6.0` | Nonnegative decimal | Starting boost acceleration contribution. | C G |
| `vanillaboost_start_handleboost` | `0` | Nonnegative decimal | Starting boost handling contribution. | C G |
| `vanillaboost_start_stackable` | `On` | `Off`, `On` | Allow starting boost to stack when `kartstacking` is enabled. | G |
| `vanillaboost_walltransfer_speedboost` | `0.12` | Nonnegative decimal | Wall-transfer boost speed contribution. | C G |
| `vanillaboost_walltransfer_accelboost` | `12.0` | Nonnegative decimal | Wall-transfer boost acceleration contribution. | C G |
| `vanillaboost_walltransfer_handleboost` | `0` | Nonnegative decimal | Wall-transfer boost handling contribution. | C G |
| `vanillaboost_walltransfer_stackable` | `On` | `Off`, `On` | Allow wall-transfer boost to stack when `kartstacking` is enabled. | G |
| `vanillaboost_drift_speedboost` | `0.25` | Nonnegative decimal | Drift mini-turbo speed contribution. | C G |
| `vanillaboost_drift_accelboost` | `4.0` | Nonnegative decimal | Drift mini-turbo acceleration contribution. | C G |
| `vanillaboost_drift_handleboost` | `0` | Nonnegative decimal | Drift mini-turbo handling contribution. | C G |
| `vanillaboost_drift_stackable` | `On` | `Off`, `On` | Allow drift boost to stack when `kartstacking` is enabled. | G |
| `vanillaboost_ring_speedboost` | `0.2` | Nonnegative decimal | Ring boost speed contribution. | C G |
| `vanillaboost_ring_accelboost` | `4.0` | Nonnegative decimal | Ring boost acceleration contribution. | C G |
| `vanillaboost_ring_handleboost` | `0` | Nonnegative decimal | Ring boost handling contribution. | C G |
| `vanillaboost_ring_stackable` | `On` | `Off`, `On` | Allow Ring boost to stack when `kartstacking` is enabled. | G |
| `vanillaboost_heavydrop_speedboost` | `0` | Nonnegative decimal | Heavy air-drop landing assist speed contribution. | C G |
| `vanillaboost_heavydrop_accelboost` | `8.0` | Nonnegative decimal | Heavy air-drop landing assist acceleration contribution. | C G |
| `vanillaboost_heavydrop_handleboost` | `0` | Nonnegative decimal | Heavy air-drop landing assist handling contribution. | C G |
| `vanillaboost_heavydrop_stackable` | `On` | `Off`, `On` | Allow heavy air-drop assist to stack when `kartstacking` is enabled. | G |
| `vanillaboost_heavydrop_uniform` | `No` | `No`, `Yes` | Apply heavy-drop landing assist uniformly instead of scaling by movement direction. | C G |
| `vanillaboost_ssmt_speedboost` | `0` | Nonnegative decimal | Stand-still mini-turbo speed contribution. | C G |
| `vanillaboost_ssmt_accelboost` | `10.0` | Nonnegative decimal | Stand-still mini-turbo acceleration contribution. | C G |
| `vanillaboost_ssmt_handleboost` | `0.01` | Nonnegative decimal | Stand-still mini-turbo handling contribution. | C G |
| `vanillaboost_recspin_accelboost_lo` | `0.5` | Nonnegative decimal | Low-charge recovery-spin acceleration contribution. | C G |
| `vanillaboost_recspin_handleboost_lo` | `0.25` | Nonnegative decimal | Low-charge recovery-spin handling contribution. | C G |
| `vanillaboost_recspin_accelboost_hi` | `8.0` | Nonnegative decimal | High-charge recovery-spin acceleration contribution. | C G |
| `vanillaboost_recspin_handleboost_hi` | `0.5` | Nonnegative decimal | High-charge recovery-spin handling contribution. | C G |
| `vanillaboost_slope_decay` | `0.004` | Nonnegative decimal | Base decay rate of stored slope boost. | C G |
| `vanillaboost_slope_brakemod` | `0.01` | Nonnegative decimal | Extra slope-boost decay while braking. | C G |
| `vanillaboost_slope_speedboost_max` | `3.0` | Nonnegative decimal | Strength multiplier for slope-speed buildup before clamping. | C G |
| `vanillaboost_slope_speedboost_cap` | `1.0` | Nonnegative decimal | Per-update cap on added slope-speed contribution. | C G |
| `vanillaboost_slope_accelboost` | `3.0` | Nonnegative decimal | Slope boost acceleration contribution. | C G |
| `vanillaboost_slope_stackable` | `On` | `Off`, `On` | Allow slope boost to stack when `kartstacking` is enabled. | G |
| `vanillaboost_draft_minspeed` | `0.16` | Nonnegative decimal | Drafting speed contribution at higher racing speeds. | C G |
| `vanillaboost_draft_maxspeed` | `0.26` | Nonnegative decimal | Drafting speed contribution at lower racing speeds. | C G |

### 2.5 Item Rules, Odds and Balance

Sources: [src/d_netcmd.c](src/d_netcmd.c), [src/k_items.c](src/k_items.c), [src/k_kart.c](src/k_kart.c), [src/k_collide.c](src/k_collide.c), [src/p_map.c](src/p_map.c), [src/p_mobj.c](src/p_mobj.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `kartkeepstuff` | `No` | `No`, `Yes` | Keep supported active item/status effects through damage via BlanKart's Keep Stuff system. Before start or next round. | G |
| `kartitemlitter` | `On` | `Off`, `On` | Enable item litter/drop behavior when hit. Before start or next round. | — |
| `kartitempush` | `Off` | `Off`, `On` | Enable native item pushing. Before start or next round. | — |
| `kartitemlist` | `On` | `Off`, `On` | Record item rolls and show the intermission item-roll summary. Before start or next round. | — |
| `kartforcelegacyodds` | `Off` | `Off`, `On` | Force legacy-distance item odds even on waypoint maps. | — |
| `kartoddsdist` | `1675` | `1`–`16383` | Distance scale for the newer waypoint-based item odds calculation. | C G |
| `kartlegacyoddsdist` | `1500` | `1`–`16383` | Separate distance scale for legacy/conga-line item odds. | C G |
| `kartspbrush` | `On` | `Off`, `On` | Enable more aggressive pressure odds while an SPB is active. | — |
| `kartoddscale` | `Regular` | `Regular`, `Custom` | Choose built-in player-count odds scaling or the custom factors below. | — |
| `kartoddscale_custom_regular` | `0.5` | Positive decimal | Custom player-count scaling factor for normal item odds (`Custom` mode). | — |
| `kartoddscale_custom_spb` | `1.4` | Positive decimal | Custom player-count scaling factor during SPB rush (`Custom` mode). | — |
| `kartinvindamage` | `Wipe-out` | `None`, `Wipe-out`, `Flip-over` | Damage type inflicted when colliding with an invincible player. | C G |
| `orbijawzdamage` | `Auto` | `Auto`, `Wipe-out`, `Crash` | Damage type for direct Orbinaut/Jawz hits (`Auto` scales with player count). | C G |
| `orbijawzsoftdamage` | `Crash` | `Wipe-out`, `Flip-over`, `Crash` | Damage type for softer Orbinaut/Jawz collisions (e.g., low-impact/trailing hits). | C G |
| `karthyudorostealbehind` | `On` | `Off`, `On` | Allow Hyudoro in Race mode to steal items from racers behind the user as well as ahead. | — |
| `kartexplosion_limitlifetime` | `Off` | `Off`, `On` | Cap how long mine-explosion objects linger. | — |
| `kartexplosion_limitlifetime_cap` | `12` | Positive integer (tics) | Maximum lifetime of mine explosions when `kartexplosion_limitlifetime` is `On`. | — |
| `karteggmine_slotlock` | `Off` | `Off`, `On` | Egg Mine/Land Mine item stripping also locks the victim's item slot for 1 second. | C G |
| `karteggmine_slotbrick` | `On` | `Off`, `On` | Egg Mine/Land Mine item stripping gives the victim an Egg Brick. | C G |
| `kartthunder_radius` | `320` | Positive integer | Thunder Shield shockwave radius. | C G |
| `smonitor_startdist` | `11000` | `1`–`32000` | Distance threshold for rolling S-Monitor (alternative Invincibility) under newer odds. | C G |
| `smonitor_startdist_conga` | `10500` | `1`–`32000` | Distance threshold for S-Monitor under legacy/conga-line odds. | C G |
| `smonitor_decaydist` | `3800` | `1`–`32000` | Distance decay parameter for S-Monitor duration. *(Updated default in this BlanKart version: `3800`.)* | C G |
| `smonitor_decaytime` | `2` | `1`–`6` | Time decay parameter for S-Monitor. | C G |
| `smonitor_intangible` | `On` | `Off`, `On` | Allow S-Monitor intangibility behavior. | C G |
| `kartbubble_defense_canidle` | `On` | `Off`, `On` | Allow Bubble Shield defense to maintain/recover charge while idle. | — |
| `kartbubble_defense_damagerate` | `0.8` | `0.0`–`1.0` | Scales how much Bubble Shield charge is drained when absorbing hits. | — |
| `kartbubble_pierceshield` | `On` | `Off`, `On` | Allow heavy/piercing hazards to plow straight through a Bubble Shield instead of reflecting. | — |
| `kartbubble_killonreflect` | `On` | `Off`, `On` | Destroy supported projectiles immediately when reflected by a Bubble Shield rather than letting them bounce away intact. | — |
| `kartbubble_pvp` | `None` | `Standard`, `"Only on Ground"`, `None` | Controls whether a Bubble Shield object can bump rival karts directly (`None` disables shield-to-player bumping unless a strong bump overrides it). | — |
| `kartbubble_boost_allow` | `On` | `Off`, `On` | Allow the Bubble Shield release dash. | — |
| `kartbubble_boost_offroadignore` | `On` | `Off`, `On` | Allow the Bubble Shield dash to ignore offroad slowdowns. | — |
| `kartflame_fastfuel` | `On` | `Off`, `On` | Enable faster Flame Shield fuel charging under valid conditions. | — |
| `kartflame_offroadburn` | `On` | `Off`, `On` | Enable special Flame Shield overheat/burn behavior when driving offroad. | — |
| `kartflame_shove` | `On` | `Off`, `On` | Allow Flame Shield player-shove interaction. | — |
| `kartattraction_assistpower` | `0.2` | Nonnegative decimal | Steering/target-angle pull assist strength for Attraction Shield (alternative Thunder Shield). | — |
| `kartattraction_aoedmg` | `None` | `None`, `Wipe-out`, `Flip-over`, `Explode`, `Crash` | Damage type dealt by Attraction Shield's area pulse. | C G |
| `kartattraction_aoeemp` | `0` | Nonnegative integer | EMP duration applied by Attraction Shield's area pulse. | C G |
| `kartattraction_aoeshove` | `5.0` | Nonnegative decimal | Shove strength applied by Attraction Shield's area pulse. | C G |
| `kartaltshrinktime` | `14` | `0`–`936` (seconds) | Base duration of Alternative Shrink. | C G |
| `kart_altshrink_arrowbullet` | `On` | `Off`, `On` | Enable Alternative Shrink's protective arrow-bullet state above its speed threshold. | — |
| `kart_altshrink_arrowbullet_threshold` | `1.45` | `0.0`–`2.0` | Speed ratio needed to trigger Alternative Shrink arrow-bullet (`1.45` = 145% of reference speed). | — |
| `kart_altshrink_runneranger` | `Off` | `Off`, `On` | Make runner-augment items trigger at shorter distances while Alternative Shrink is active. | — |
| `kart_altshrink_rouletteonuse` | `Off` | `Off`, `On` | Start a new item roulette immediately after spending Alternative Shrink. | — |
| `kart_startboost_runnerbonus` | `Off` | `Off`, `On` | Grant the starting-boost bonus treatment to the top three positions. | — |

### 2.6 Bots, Ratings and Solo Battle

Sources: [src/d_netcmd.c](src/d_netcmd.c), [src/k_bot.cpp](src/k_bot.cpp), [src/blan/internal/b_soc.c](src/blan/internal/b_soc.c), [src/k_pwrlv.c](src/k_pwrlv.c), [src/k_battle.c](src/k_battle.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `kartbot` | `0` | `Off` (`0`), `Lv.1`–`Lv.12`, `Lv.MAX` (`13`) | Bot difficulty level. `Off` disables normal bot filling. Bots require a supported gametype and waypointed map. | — |
| `kartbot_cap` | `0` | `0`–`32` | Target total racer count (humans + bots), capped by server slots. `0` disables automatic bot filling. | — |
| `kartbot_modifiermax` | `1.0` | Nonnegative decimal | Overrides the map's maximum bot difficulty modifier when changed from default. | — |
| `kartbot_basetrackcomplexity` | `-7000` | Signed integer | Overrides the map's base track-complexity tuning for bots when changed from default. | — |
| `kartbot_finish` | `Off` | `Off`, `On` | Let bots keep driving after all human racers finish instead of ending the race immediately. | — |
| `kartbot_canvote` | `Off` | `Off`, `On` | Allow bots to cast votes on the map vote screen. | — |
| `kartbot_force` | `Off` | `Off`, `On` | Testing override allowing bots even where rules or missing waypoints normally disable them. | C |
| `kartbot_control` | `On` | `Off`, `On` | Enable bot driving AI (`Off` leaves bots parked/defanged for testing). | C |
| `kartbot_forcerival` | `Off` | `Off`, `On` | Force rival-bot behavior for testing. | C |
| `kartbot_drift` | `Off` | `Off`, `On` | Enable waypoint-guided bot drifting (depends on map drift settings). | C |
| `kartusepwrlv` | `Yes` | `No`, `Yes` | Enable the Power Level rating system where supported. | — |
| `kartitembreaker` | `No` | `No`, `Yes` | Enable solo Item Breaker mode in multiplayer Battle when only one racer is present (takes effect next round). | — |

### 2.7 Race Ranks and Scoring

Sources: [src/d_netcmd.c](src/d_netcmd.c), [src/k_kart.c](src/k_kart.c), [src/y_inter.c](src/y_inter.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `raceranks` | `Off` | `Off`, `On` | Enable the end-of-race performance rank system. Before start or next round. | — |
| `racerankpenalties` | `Off` | `Off`, `On` | Enable rank score deductions. Before start or next round. | — |
| `rank_driftbonus` | `Off` | `Off`, `On` | Award bonus rank points for drift boosts. Before start or next round. | — |
| `rank_hitbonus` | `Off` | `Off`, `On` | Award bonus rank points for hitting rivals. Before start or next round. | — |
| `rank_lowestscore` | `0` | `-16383`–`16383` | Minimum clamp for final race rank score. | C G |
| `rank_highestscore` | `150` | `-16383`–`16383` | Maximum clamp for final race rank score. | C G |
| `rank_progressionpoints` | `153.0` | Nonnegative decimal | Map-progression/leader score multiplier. | C G |
| `rank_genericpartime` | `235.0` | Nonnegative decimal (seconds) | Fallback par time on maps without waypoint par data. | C G |
| `rank_finishbonus` | `2.2` | Nonnegative decimal | Finish bonus multiplier. | C G |
| `rank_finishpenalty` | `25.0` | Nonnegative decimal | Registered finishing-penalty parameter (currently unused by engine scoring). | C G |
| `rank_leadertimepoints` | `400.0` | Nonnegative decimal | Registered leader-time bonus parameter (currently unused by engine scoring). | C G |
| `rank_spbtimepoints` | `15.0` | Nonnegative decimal | Bonus points for surviving while targeted by an SPB. | C G |
| `rank_driftboostpoints` | `2` | `0`–`16383` | Base reward per drift boost (scaled by drift tier). | C G |
| `rank_hitconfirmpoints` | `3` | `0`–`16383` | Points awarded for landing a hit on another racer. | C G |
| `rank_offroad_divisor` | `40` | `1`–`256` | Divisor converting offroad driving time into a rank deduction. | C G |
| `rank_lawnmowerthreshold` | `4.0` | Positive decimal (seconds) | Seconds spent offroad before the full lawnmower penalty triggers. | C G |
| `rank_wallbonkpenalty` | `3` | `0`–`16383` | Points deducted per wall bonk. | C G |
| `rank_hazardmercy` | `5` | `0`–`32767` | Mercy count before hazard penalties apply. | C G |
| `rank_hazardpenalty` | `5` | `0`–`16383` | Points deducted per hazard hit. | C G |
| `rank_respawnmercy` | `5` | `0`–`32767` | Mercy count before respawn penalties apply. | C G |
| `rank_respawnpenalty` | `40` | `0`–`16383` | Points deducted per respawn. | C G |
| `rank_maxpotentialprogress` | `43.33` | Positive decimal (up to `90`) | Upper bound for potential-progress rank scoring. | C G |
| `rank_minprogress` | `20.0` | Positive decimal (up to `90`) | Minimum progress threshold for rank calculation. | C G |

### 2.8 Server Configuration, Map Voting and Intermissions

Sources: [src/d_netcmd.c](src/d_netcmd.c), [src/g_game.c](src/g_game.c), [src/d_clisrv.c](src/d_clisrv.c), [src/y_inter.c](src/y_inter.c), [src/p_setup.c](src/p_setup.c), [src/hardware/hw_main.c](src/hardware/hw_main.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `votemaxrows` | `2` | `1`–`3` | Maximum number of rows on the map vote screen. | — |
| `kartencorevotes` | `One` | `One`, `"Except One"` | Decides which vote cards get Encore mode when Encore is enabled (`One` = only one option, `"Except One"` = all primary options except one). | — |
| `rolltime` | `10` | `0`–`3600` (seconds) | Extra intermission time spent showing item-roll stats when enabled. | — |
| `graphtime` | `6.5` | `0`–`3600` (decimal seconds) | Duration of the performance-rank graph display. | — |
| `rankscoretime` | `7.0` | `0`–`3600` (decimal seconds) | Duration of the performance-rank score breakdown. | — |
| `lagless` | `Lagless` | `Worst`, `Best`, `Lagless` | Server input-delay policy (`Worst` matches the slowest player, `Best` uses the lowest delay, `Lagless` uses independent per-player delay). *Note: predicting clients in this fork drive locally without waiting on `lagless` input delay.* | — |
| `allowrestat` | `Yes` | `No`, `Yes` | Allow players to use the `restat` command to choose custom speed/weight stats. | — |
| `notifyrestat` | `Yes` | `No`, `Yes` | Announce in chat when players change their stats with `restat`. | — |
| `schedule` | `On` | `Off`, `On` | Enable recurring server tasks added with `schedule_add` (`Off` pauses and resets timers). | — |
| `automate` | `On` | `Off`, `On` | Enable event-driven server commands set with `automate_set`. | — |
| `shout_name` | `SERVER` | Text | Sender display name for `shout` announcements. | — |
| `shout_color` | `Red` | Named chat color or `"Player color"` | Chat color used for `shout` announcements. | — |
| `autoshout` | `Off` | `Off`, `On` | Automatically broadcast server/admin chat messages as `shout` announcements. | — |
| `allowmismatchmappatch` | `No` | `No`, `Yes` | Allow loading map patches even if their map hash does not match. | — |
| `gr_allowclientshaders` | `On` | `Off`, `On` | Server policy allowing clients to use custom OpenGL shaders. | — |

### 2.9 Host-Local and Sync Diagnostic Options

These are local host/client settings (not synchronized `CV_NETVAR` rules).

Sources: [src/d_clisrv.c](src/d_clisrv.c), [src/d_netcmd.c](src/d_netcmd.c), [src/command.c](src/command.c), [src/g_demo.c](src/g_demo.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `joindelay` | `10` | `Off` (`0`), or `1`–`3600` (seconds) | Join-flood limiter: each accepted join adds this many seconds to a decaying counter; excessive rapid joins are temporarily blocked. | — |
| `prevent_duplicate_pubkey` | `On` | `Off`, `On` | Reject joining clients whose public key matches an already-connected player. | — |
| `logconsistency` | `Off` | `Off`, `On` | Write extra network consistency/desync diagnostic information to the log. | — |
| `netdemo_size` | `6` | Positive integer (MiB) | Buffer size in MiB for replay/netdemo recording (works on dedicated servers too). | — |
| `resetnetvars` | `Off` | `Off`, `On` | Client-side option: automatically restore your local netvar values back to what they were before joining a multiplayer server or watching a replay. | — |
| `debugmappatch` | `""` | Text (path/name) | Debug helper specifying a map patch file to test/inspect while loading maps. | — |
| `democonsistency` | `On` | `Off`, `On` | Enables consistency checking during demo/replay playback (`Off` ignores consistency mismatches when playing back demos). | — |

### 2.10 BlanKart Server, Map and Admin Commands

Automation events for `automate_set` are `RoundStart`, `IntermissionStart`, `VoteStart`, `QueueStart`, `QueueEnd`, and `LevelStart` (case-insensitive).

Sources: [src/d_netcmd.c](src/d_netcmd.c), [src/d_netfil.c](src/d_netfil.c), [src/hu_stuff.c](src/hu_stuff.c), [src/command.c](src/command.c), [src/mserv.c](src/mserv.c).

| Command | Who | Effect |
| --- | --- | --- |
| `clearpassword` | Server console | Clear the configured remote-admin password. |
| `masterserver_update` | Host console | Manually push an immediate listing update to the master server. |
| `restartlevel` | Server / admin | Restart the current map with the current gametype and Encore setting. |
| `randommap` | Server / admin | Deprecated alias that jumps to a random map (same as `map -random`). |
| `queuemap <map> [-gametype <type>] [-encore] [-force]` | Server / admin | Add a map to the round queue. Also supports `queuemap -random`, `queuemap -show`, and `queuemap -clear`. |
| `hidemap <map name/code/num> [-hide]` | Server / admin | Hide a map from appearing in online map voting (Live-SOC). Pass `-hide` to suppress the chat/console notice. |
| `unhidemap <map name/code/num> [-hide]` | Server / admin | Allow a previously hidden map to appear in online map voting again. |
| `hellmap <map name/code/num> [-hide]` | Server / admin | Hide a map from menus as well ("send to hell" via Live-SOC `LF2_HIDEINMENU`). Pass `-hide` to suppress the notice. |
| `unhellmap <map name/code/num> [-hide]` | Server / admin | Restore a map previously hidden with `hellmap`. |
| `downloads` | Host console | Print all nodes currently downloading addons from the server along with each transfer's filename and progress. |
| `maphash` | Anyone (in a level) | Print the current map's name and cryptographic hash (useful when creating map patches). |
| `schedule_add <seconds> "<commands>"` | Server / admin | Add a recurring server command task (`1`–`32767` seconds). Quote commands that include spaces. |
| `schedule_clear` | Server / admin | Remove all scheduled recurring tasks. |
| `schedule_list` | Server / admin | List all scheduled tasks and their remaining countdown timers. |
| `automate_set <event> "<commands>"` | Server / admin | Run `<commands>` automatically whenever `<event>` fires. Use `""` to clear that event. |
| `shout <message>` | Server / admin | Send a highlighted server announcement using `shout_name`, `shout_color`, and the alert sound. |
| `playsound <sound name/number>` | Server / admin | Play a sound effect globally for all connected players. |
| `scoreboard_addline <text>` | Server console | Append a line of custom description text to the server's scoreboard/info panel. |
| `scoreboard_clear` | Server console | Clear all custom lines added with `scoreboard_addline`. |
| `reset <cvar> [more cvars]` | Console user | Reset one or more variables back to their default values (subject to normal permissions). |
| `choose "<cmd 1>" "<cmd 2>" [...]` | Console user | Pick and run one of the quoted commands at random (great for `automate_set` / `schedule_add`). |
| `chooseweighted "<cmd 1>" <w1> "<cmd 2>" <w2> [...]` | Console user | Weighted random command picker (positive weights, up to 40 command/weight pairs). |
| `eval <math expression>` | Console user | Evaluate a Lua fixed-point math expression and print both decimal and raw fixed-point values. |
| `writetextmap <map> [map2...]` | Offline (title screen) | Convert up to `ROUNDQUEUE_MAX` maps to the latest UDMF `TEXTMAP` format and save them to disk. |

### 2.11 Per-Player Gameplay Preferences and Commands

These are local player preferences/commands, not server-wide rules. Suffixes `2`, `3`, and `4` apply to split-screen players 2–4.

Sources: [src/g_game.c](src/g_game.c), [src/g_input.c](src/g_input.c), [src/d_netcmd.c](src/d_netcmd.c), [src/k_kart.c](src/k_kart.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `kickstartaccel` (`2`–`4`) | `Off` | `Off`, `On` | Latch accelerator automatically (kickstart accel) for local player 1–4. | — |
| `shrinkme` (`2`–`4`) | `Off` | `Off`, `On` | Request voluntary shrunk-kart handicap when eligible for local player 1–4. | — |
| `driftjitter` (`2`–`4`) | `Ring Racers` | `SRB2Kart`, `"Ring Racers"` | Select SRB2Kart or Ring Racers drift-jitter feel for local player 1–4. | — |
| `driftmode` (`2`–`4`) | `Classic` | `Classic`, `Snapshot`, `Instant` | Select drift initiation style (`Classic`, `Snapshot`, or `Instant`) for local player 1–4. | — |
| `litesteer` (`2`–`4`) | `Off` | `Off`, `On` | Enable alternative lite-steering adjustment for local player 1–4. | — |
| `turnsmoothing` (`2`–`4`) | `Off` | `Off`, `Fast`, `Slow` | Ramp initial keyboard steering smoothly for local player 1–4. | — |

| Command | Who | Effect |
| --- | --- | --- |
| `restat <speed 1–9> <weight 1–9>` (`restat2`–`4`) | Player (if `allowrestat Yes`) | Queue custom stats for next round. Also supports `restat random` and `restat off`. |
| `respawn2`, `respawn3`, `respawn4` | Split-screen players 2–4 | Respawn local player 2, 3, or 4 under normal respawn rules. |
| `invite <player>` | Player | Invite another player into an online split-screen/spectating party. |
| `cancelinvite <player>` | Player | Cancel a pending party invite. |
| `acceptinvite` / `rejectinvite` | Player | Accept or decline an incoming party invite. |
| `leaveparty` | Player | Leave your current online party. |
| `clantag_set <text>` (`clantag2_set`–`4`) | Player (in level/vote/intermission) | Set a short custom clan tag next to your player name (reserved staff tags are blocked). |
| `clantag_clear` (`clantag2_clear`–`4`) | Player | Clear your custom clan tag. |
| `voice <voice/dub>` (`voice2`–`4`) | Player | Choose a custom character voice pack/dub preference for local player 1–4. |
| `listvoices [player/skin] [page]` | Anyone | List available voice packs for a skin, or list all skins that have dubs when called with no arguments. |
| `listvoiceprefs` | Anyone | Show your saved per-character voice preferences. |

### 2.12 BlanKart Testing, Debug and Cheat Options & Commands

Sources: [src/d_netcmd.c](src/d_netcmd.c), [src/m_cheat.c](src/m_cheat.c), [src/r_bbox.c](src/r_bbox.c), [src/p_test.cpp](src/p_test.cpp), [src/d_clisrv.c](src/d_clisrv.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `gptest` | `Off` | `Off`, `On` | `CV_NETVAR`. Forces 1-lap races in Grand Prix for testing. | C |
| `kartdebugwaypoints` | `Off` | `Off`, `Forwards`, `Backwards` | `CV_NETVAR`. Visualizes map waypoints and race direction for debugging tracks/bots. | C |
| `kartdebuglap` | `Off` | `Off`, `Forwards`, `Backwards` | `CV_NETVAR`. Displays lap-progression debug info and lets you test lap counting. | C |
| `kartdebugbot` | `Off` | `Off`, `On` | `CV_NETVAR`. Draws bot AI target lines and decision diagnostics for the viewed bot. | C |
| `kartdebugcluster` | `Off` | `Off`, `On` | `CV_NETVAR`. Shows racer-cluster distance debug info used by item odds. | C |
| `kartdebugrings` | `Off` | `Off`, `On` | `CV_NETVAR`. Shows ring/item debug info on the HUD and map. | C |
| `kartdebugprogress` | `Off` | `Off`, `On` | `CV_NETVAR`. Shows detailed track progress percentages on the HUD. | C |
| `partimehelper` | `Off` | `Off`, `On` | Local overlay showing par-time measurement helpers for mapmakers. | — |
| `renderhitbox` | `Off` | `Off`, `Tangible`, `All`, `Intangible`, `Rings` | Local 3D wireframe overlay displaying object hitboxes. | — |
| `showgremlins` | `Off` | `Off`, `On` | Local map-testing visualization helper. | — |

| Command | Who | Effect |
| --- | --- | --- |
| `kartgiveitem <item name/num> [amount]` | Server / admin (with local player) | Give yourself a specific item (default amount `1`, or `0` for `NONE`). |
| `setscore <amount>` | Server / admin (in a level) | Set your score through the native cheat path. |
| `ateleport -x <x> -y <y> -z <z> [-ang <a>] [-aim <a>]` | Single-player, `devmode`, in level | Teleport to exact coordinates, or use `ateleport -sp <checkpoint> <placement>`. |

*(In `_DEBUG` builds only, BlanKart also registers server authentication fault-injection variables `badip`, `badjoin`, `badresponse`, `badresults`, `badtime`, `badtraffic`, `nochallenge`, `noresponse`, and `noresults`, plus crash-test commands `assert` and `crash`.)*

### 2.13 Dynamically Registered SOC Item Settings

Some item toggles and thresholds are created automatically when loading BlanKart's SOC item definitions, so their exact names depend on the loaded assets/addons. Use `find altitem_` or `find runnerdist` in the console after startup to see every active name.

Sources: [src/k_items.c](src/k_items.c), [src/deh_soc.c](src/deh_soc.c).

| Pattern | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `<kartresult name>` (lowercased) | `On` | `Off`, `On` | Enable or disable a custom/new SOC `KARTRESULT` item roll (`CV_NETVAR`). | C |
| `altitem_<item name>` | `Legacy` | `Legacy`, `Alternative` | Switch between Legacy and Alternative item variants (e.g., Invincibility/S-Monitor, Shrink/Mini, Thunder/Attraction Shield) (`CV_NETVAR`). | — |
| `runnerdist_<result name>` | SOC `RunnerDistance` | `0`–`30000` | Runner-augment distance threshold for the normal variant under newer odds (`CV_NETVAR`). | C |
| `runnerdist_<result name>_legacy` | SOC `RunnerDistanceLegacy` | `0`–`30000` | Same threshold under legacy/conga-line odds (`CV_NETVAR`). | C |
| `runnerdistalt_<result name>` | Alternate SOC `RunnerDistance` | `0`–`30000` | Runner-augment threshold for the alternate variant under newer odds (`CV_NETVAR`). | C |
| `runnerdistalt_<result name>_legacy` | Alternate SOC `RunnerDistanceLegacy` | `0`–`30000` | Same alternate threshold under legacy odds (`CV_NETVAR`). | C |

---

## 3. Original SRB2Kart Commands & Options

These variables and commands come from original **SRB2Kart** and **SRB2Kart-Saturn** and remain supported in this build. Defaults and value ranges below reflect how they are registered in this codebase (for example, `MAXPLAYERS` is `32` in BlanKart vs `16` in vanilla v1.6, and `masterserver` defaults to BlanKart's master server). Items originally introduced in SRB2Kart-Saturn are marked *(Saturn)*.

### 3.1 Match, Race and Battle Rules

Synchronized server gameplay rules (`CV_NETVAR`, except `gravity` which uses `CV_RESTRICT`).

Sources: [src/d_netcmd.c](src/d_netcmd.c), [src/d_clisrv.c](src/d_clisrv.c), [src/p_mobj.c](src/p_mobj.c), [src/i_time.c](src/i_time.c), [src/r_main.cpp](src/r_main.cpp), [src/mserv.c](src/mserv.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `kartspeed` | `Auto` | `Auto`, `Easy`, `Normal`, `Hard`, `Expert` | Race speed class (`Auto` picks based on player count / unlocks; `Expert` requires unlock). | — |
| `kartencore` | `Auto` | `Auto`, `Off`, `On` | Controls mirrored/inverted Encore Mode tracks (`Auto` lets the vote decide). | — |
| `kartfrantic` | `Off` | `Off`, `On` | Enables Frantic Items mode (stronger, more chaotic item rolls). | C |
| `kartcomeback` | `On` | `Off`, `On` | Allows eliminated Battle players to come back as bombs/karma-comeback hazards. | C |
| `kartbumpers` | `3` | `1`–`12` | Number of bumpers (hit points) each player starts with in Battle mode. | C |
| `karteliminatelast` | `Yes` | `No`, `Yes` | Eliminates the last-place finisher in applicable race rules. | — |
| `kartgametypepreference` | `None` | `None`, `Race`, `Battle` | Biases the map vote toward Race maps, Battle arenas, or no preference. | — |
| `kartvoterulechanges` | `Frequent` | `Never`, `Sometimes`, `Frequent`, `Always` | How often the map vote offers rule/gametype variations. | — |
| `advancemap` | `Vote` | `Same`, `Next`, `Random`, `Vote` | How the server picks the next map after intermission. | — |
| `votetime` | `20` | `0`–`3600` (seconds) | Time limit for the multiplayer map voting screen. | — |
| `inttime` | `10` | `0`–`3600` (seconds) | Duration of the post-race intermission scoreboard. | — |
| `timelimit` | `2` | `None` (`0`), or `1`–`99999` (minutes) | Round time limit for timed modes such as Battle. | — |
| `pointlimit` | `None` | `None` (`0`), or `1`–`MAXSCORE` | Score target needed to win a timed/score-based round. | — |
| `numlaps` | `Map default` | `Map default` (`-1`), or `0`–`MAX_LAPS` | Overrides the lap count for races (`Map default` uses each map's header value). | C |
| `countdowntime` | `30` | `15`–`9999` (seconds) | Finish countdown timer after the first racers cross the finish line. | C |
| `overtime` | `Yes` | `No`, `Yes` | Enables overtime when Battle mode is tied at time-up. | C |
| `startinglives` | `3` | `1`–`99` | Starting lives count where applicable. | C |
| `respawndelay` | `1` | `Off` (`0`), or `1`–`30` (seconds) | Delay before a player can respawn after dying or using `respawn`. | C |
| `respawnitem` | `On` | `Off`, `On` | Whether picked-up map items/item boxes respawn. | — |
| `respawnitemtime` | `2` | `1`–`300` (seconds) | Respawn time for map items when `respawnitem` is `On`. | C |
| `antigrief` | `30` | `Off` (`0`), or `20`–`60` (seconds) | Automatically moves inactive/idle racers to spectator after this many seconds. | — |
| `ingamecap` | `0` | `0`–`31` | Caps the maximum number of active racers in a round (`0` = no extra cap beyond `maxplayers`). | — |
| `spectatorreentry` | `0` | `0`–`600` (seconds) | Cooldown before a player who became a spectator can re-enter a race. | — |
| `allowexitlevel` | `No` | `No`, `Yes` | Allows players to end/exit levels via level exits where supported. | — |
| `allowmlook` | `Yes` | `No`, `Yes` | Allows vertical mouse-look where supported. | — |
| `allowteamchange` | `Yes` | `No`, `Yes` | Allows players to switch teams themselves in team modes. | — |
| `autobalance` | `Off` | `Off`, `On` | Automatically balances team sizes in team modes. | — |
| `teamscramble` | `Off` | `Off`, `Random`, `Points` | Scrambles teams manually or by points at the next opportunity. | — |
| `scrambleonchange` | `Off` | `Off`, `Random`, `Points` | Automatically scrambles teams on every map change. | — |
| `friendlyfire` | `Off` | `Off`, `On` | Allows teammates to damage each other in team modes. | — |
| `forceskin` | `None` | `None` or skin name | Forces every player in the lobby to drive as the named character skin. | C |
| `restrictskinchange` | `No` | `No`, `Yes` | Prevents players from changing their character skin during a match. | C |
| `mute` | `Off` | `Off`, `On` | Mutes regular player chat across the server (admins can still speak). | — |
| `pausepermission` | `Server` | `Server`, `All` | Controls whether only the server/admins or any player can pause a netgame. | — |
| `timescale` | `1.0` | `0.05`–`20.0` | Scales overall simulation speed (`1.0` = normal speed). | C |
| `gravity` | `0.8` | Decimal | Global gravity strength (`CV_RESTRICT`; server/admin controlled). | — |
| `advertise` | `No` | `No`, `Yes` | Lists your server publicly on the Master Server browser. | — |
| `joinnextround` | `Off` | `Off`, `On` | *(Compile-gated: `VANILLAJOINNEXTROUND`)* Forces newly joining players to spectate until the next round. | — |
| `dumpconsistency` | `Off` | `Off`, `On` | *(Compile-gated: `DUMPCONSISTENCY`)* Dumps diagnostic files whenever a consistency failure occurs. | — |

### 3.2 Host, Networking, Downloads and Master Server Options

Host-local server configuration and client networking preferences (not synchronized gameplay rules).

Sources: [src/d_clisrv.c](src/d_clisrv.c), [src/d_netcmd.c](src/d_netcmd.c), [src/mserv.c](src/mserv.c), [src/http-mserv.c](src/http-mserv.c), [src/stun.c](src/stun.c), [src/g_game.c](src/g_game.c), [src/g_demo.c](src/g_demo.c).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `servername` | `"BlanKart server"` | Text | Server name displayed in the server browser and join screen. | — |
| `server_contact` | `""` | Text | Contact info (Discord/URL/email) advertised to the Master Server. | — |
| `maxplayers` | `8` | `2`–`32` | Maximum number of players allowed on the server (BlanKart raises the cap to 32). | — |
| `allowjoin` | `On` | `Off`, `On` | Allows or blocks new players from joining the server. | — |
| `discordinvites` | `Everyone` | `Admins Only`, `Everyone` | Controls who can send Discord Rich Presence join invites for the server. | — |
| `masterserver` | `https://ms.blankart.cc/MS/1` | URL | Master server API endpoint used for browsing and advertising servers. | — |
| `masterserver_update_rate` | `15` | `2`–`60` (minutes) | How often the host refreshes its listing on the Master Server. | — |
| `masterserver_timeout` | `5` | Nonnegative integer (seconds) | HTTP timeout when talking to the Master Server. | — |
| `masterserver_debug` | `Off` | `Off`, `On` | Prints verbose Master Server HTTP debug logs to the console. | — |
| `masterserver_token` | `""` | Text | Optional authentication token for the Master Server. | — |
| `holepunchserver` | `relay.kartkrew.org` | Hostname | NAT hole-punch rendezvous server address. | — |
| `stunserver` | `stun.l.google.com:19302` | Host:port | STUN server used for NAT/public-address discovery. | — |
| `http_source` | `""` | URL | External HTTP base URL where clients can fast-download server addons/PK3s. | — |
| `downloading` | `On` | `Off`, `On` | Allows the server to send loaded addons directly to joining clients (and allows clients to download them). | — |
| `downloadspeed` | `32` | `1`–`300` (packets/tic) | Maximum direct in-game addon download rate in packets per tic. | — |
| `maxsend` | `204800` | `-1` or bytes | Maximum file size in bytes allowed for direct in-game file transfer (`-1` = unlimited). | — |
| `noticedownload` | `Off` | `Off`, `On` | Prints console messages when clients start/finish downloading files. | — |
| `nettimeout` | `210` | `5`–`2100` (tics) | Tics without packets before an active network connection times out (`210` tics = 6 seconds). | — |
| `jointimeout` | `210` | `5`–`2100` (tics) | Tics allowed for a new client to complete the join handshake before timing out. | — |
| `maxdelay` | `20` | `0` or positive integer (tics) | Maximum allowed ping delay in tics (`0` disables high-ping kicking). Players staying above this longer than `maxdelaytimeout` are kicked for breaking ping delay. | — |
| `maxdelaytimeout` | `10` | `8`–`120` (seconds) | Grace period in seconds before a player exceeding `maxdelay` is kicked. | — |
| `kicktime` | `10` | Nonnegative integer (seconds) | Cooldown/reconnect delay after kicking a player. | — |
| `netticbuffer` | `1` | `0`–`3` (tics) | Extra network input buffer tics on the server to absorb minor packet jitter. | — |
| `resynchattempts` | `5` | `No` (`0`), or `1`–`20` | Maximum automatic resync retries before disconnecting a desynced client. | — |
| `blamecfail` | `Off` | `Off`, `On` | Logs which player/node triggered a consistency failure. | — |
| `showjoinaddress` | `Off` | `Off`, `On` | Displays joining players' IP addresses in the host console. | — |
| `showipinnodelist` *(Saturn)* | `Off` | `Off`, `On` | Displays IP addresses in the host's `nodes` command output. | — |
| `connectawaittime` *(Saturn)* | `5` | `Inf` (`0`), or `1`–`60` (seconds) | Seconds a client waits on the server info screen before entering a server (`0` = wait for button press). | — |
| `serverinfoscreen` *(Saturn)* | `On` | `Off`, `On` | Client toggle to show or skip the server info/MOTD screen when joining. | — |
| `mindelay` *(Saturn)* | `0` | `0`–`30` (tics) | Client preference for minimum input delay (interacts with `lagless` for non-predicting/splitscreen play). | — |
| `skipmapcheck` | `Off` | `Off`, `On` | Skips map-existence validation checks when switching maps. | — |
| `runscripts` | `Yes` | `No`, `Yes` | Allows map SOC/Lua/level scripts to run. | — |
| `cpusleep` | `1` | `0`–`28` (ms) | Milliseconds to yield CPU while waiting between frames/tics (`0` = busy-wait). | — |
| `chatspamprotection` | `On` | `Off`, `On` | Throttles rapid chat messages to prevent chat flooding. | — |
| `netdemo_record` | `Manual Save` | `Disabled`, `"Manual Save"`, `"Auto Save Online"`, `"Auto Save All"` | Controls multiplayer/local replay recording mode. | — |
| `netdemo_syncquality` | `1` | `1`–`35` | Frequency of sync checkpoints stored in recorded replays. | — |
| `netdemo_dateformat` *(Saturn)* | `Automatic` | `Automatic`, `EU`, `US` | Date format used when naming saved replay files. | — |
| `showping` | `Always` | `Off`, `Always`, `Warning` | Client HUD option showing your ping (`Warning` only shows it when exceeding `maxdelay`). See `pingmeasurement` in [Section 1.3](#13-netcode-diagnostics-status-command--updated-hud-option). | — |

### 3.3 Server Administration and Moderation Commands

Sources: [src/d_clisrv.c](src/d_clisrv.c), [src/d_netcmd.c](src/d_netcmd.c).

| Command | Who | Effect |
| --- | --- | --- |
| `password <text>` | Server console | Set the remote-administration password so trusted players can `login`. |
| `login <password>` | Client (in netgame) | Authenticate as a remote server admin using the host's configured password. |
| `promote <player name/num>` | Server console | Grant remote admin permissions directly to a connected player. |
| `demote <player name/num>` | Server console | Revoke remote admin permissions from a player. |
| `kick <player name/num> [reason]` | Server / admin | Disconnect a player from the server with an optional reason message. |
| `ban <player name/num> [reason]` | Server / admin | Kick a player and add their IP address to the ban list (`ban.txt`). |
| `banip <ip> [reason]` | Server / admin | Ban an IP address directly (even if the player is not currently connected). |
| `showbanlist` | Server / admin | Print all currently active bans. |
| `clearbans` | Server / admin | Clear all entries from the ban list. |
| `reloadbans` | Server / admin | Reload the ban list from disk (`ban.txt`). |
| `motd <message>` | Server / admin | Set the Message of the Day shown to clients when they join. |
| `map <map> [-gametype <type>] [-encore] [-random] [-force] [-noresetplayers]` | Server / admin | Change to a specific map (by name, code, or number) or a random map (`-random`). `-noresetplayers` requires `devmode`. |
| `exitlevel` | Server / admin (in level) | Immediately finish the current round and advance to intermission/voting. |
| `clearscores` | Server / admin | Reset all players' scores to zero. |
| `serverchangeteam <player> <team>` | Server / admin | Move a player to a specific team or spectator. |
| `pause` | Server / admin (or anyone if `pausepermission All`) | Pause or unpause the current game. |
| `addfile [-c\|-n] <file1> [file2...]` | Server / offline | Load `.pk3`, `.wad`, `.lua`, or `.soc` addons at runtime (`-c` forces v1.6 compat mode, `-n` disables it). |
| `addfilelocal [-c\|-n] <file>` *(Saturn)* | Client | Load a local client-side visual/audio addon without requiring it on the server. |
| `runsoc <file.soc / lumpname>` | Server / offline | Execute a SOC script file or lump at runtime (marks game modified). |
| `set_http_login <URL> [user:password]` | Host / client | Set or remove HTTP authentication credentials for a fast-download URL. |
| `list_http_logins` | Host / client | List all configured HTTP download credentials. |
| `resendgamestate <player name/num>` *(Saturn)* | Server console | Force a fresh gamestate transfer to a connected player (useful if someone desyncs). |

### 3.4 Player, Chat and Server Inspection Commands

Sources: [src/d_clisrv.c](src/d_clisrv.c), [src/d_netcmd.c](src/d_netcmd.c), [src/hu_stuff.c](src/hu_stuff.c), [src/mserv.c](src/mserv.c), [src/m_emotes.cpp](src/m_emotes.cpp).

| Command | Who | Effect |
| --- | --- | --- |
| `connect <address[:port] \| ANY>` | Client | Connect to a server by IP/hostname (or `connect ANY` to join the first LAN server found). |
| `exitgame` | Client (non-dedicated) | Leave the current match or disconnect back to the title screen. |
| `retry` | Client (in level) | Retry/restart the current single-player stage. |
| `quit` | Anyone | Shut down the client or dedicated server cleanly. |
| `respawn` | Player | Respawn your kart back onto the track (subject to `respawndelay`). |
| `changeteam <team>` (`changeteam2`–`4`) | Player | Switch teams or toggle spectator mode (when `allowteamchange Yes`). |
| `say <message>` | Anyone (in netgame) | Send a public chat message to everyone in the server. |
| `sayto <player name/num> <message>` | Anyone (in netgame) | Send a private chat message to one player. |
| `sayteam <message>` | Player (in team mode) | Send a chat message visible only to your team. |
| `csay <message>` | Server / admin | Display a centered announcement banner across every player's screen. |
| `ping` | Anyone (in netgame) | Print every connected player's current ping in the console. |
| `nodes` | Anyone (in netgame) | List all connected network nodes and their players (includes IPs on host if `showipinnodelist On`). |
| `numnodes` | Anyone (in netgame) | Print the total count of connected network nodes. |
| `getplayernum` | Anyone (in netgame) | Print every active player's player number, node number, and name. |
| `listplayers` *(Saturn)* | Anyone (in netgame) | Print connected player IDs, names, and status in a compact list. |
| `listserv` | Anyone | Query and print the current Master Server list in the console. |
| `listwad` | Anyone | List all currently loaded WAD/PK3/addon files. |
| `locatelump <lump1> [lump2...]` *(Saturn)* | Anyone | Show which loaded archive/addon provides each named lump. |
| `listmapthings [start] [end]` *(Saturn)* | Anyone | List registered map thing numbers (doomednums) and their names. |
| `listskins [page]` *(Saturn)* | Anyone | List installed character skins. |
| `skinsearch <text>` *(Saturn)* | Anyone | Search installed character skins by name. |
| `listemotes` *(Saturn)* | Anyone | List available chat emotes. |
| `gametype` | Anyone | Print the currently active gametype name. |
| `showmap` | Anyone | Print the current map's title and internal map code. |
| `showscores` | Anyone (in netgame) | Print the current player scoreboard to the console. |
| `showtime` | Anyone (in netgame) | Print elapsed round/level time to the console. |
| `version` | Anyone | Print engine version, git branch/commit, and build date. |
| `replaymarker` *(Saturn)* | Player (in level) | Drop a timestamp marker inside an active replay recording. |

### 3.5 Console and Config Scripting Commands

Sources: [src/command.c](src/command.c), [src/console.c](src/console.c), [src/d_netcmd.c](src/d_netcmd.c).

| Command | Who | Effect |
| --- | --- | --- |
| `exec <filename.cfg>` | Console user | Execute every command inside a `.cfg` script file. |
| `saveconfig [filename]` | Console user | Save current saved settings to `kartconfig.cfg` (or a named file). |
| `loadconfig [filename]` | Console user | Load settings from a config file. |
| `changeconfig <filename>` | Console user | Switch the active config file used for future saves. |
| `alias <name> "<commands>"` | Console user | Create a custom shortcut command that runs one or more commands. |
| `bind <key> "<command>"` | Client | Bind a keyboard key to run a console command. |
| `echo <text>` | Console user | Print a line of text locally to your console. |
| `cecho <text>` | Console user | Display centered text locally on your screen. |
| `cechoflags <hex>` / `cechoduration <sec>` | Console user | Configure display flags and duration for `cecho`. |
| `toggle <cvar> [val1 val2]` | Console user | Flip an On/Off variable (or alternate between two values). |
| `add <cvar> <amount>` | Console user | Add (or subtract) a numeric offset to a CVar. |
| `wait <tics>` | Console user | Pause command-buffer execution for `<tics>` game tics. |
| `help [cvar]` | Console user | Print usage info and valid values for a CVar (or general help). |
| `find <text>` *(Saturn)* | Console user | Search all registered CVars, commands, and aliases containing `<text>`. |
| `cls` | Console user | Clear the console scrollback text. |

### 3.6 Original Testing, Cheat and Debug Options & Commands

Sources: [src/d_netcmd.c](src/d_netcmd.c), [src/d_clisrv.c](src/d_clisrv.c), [src/k_items.c](src/k_items.c), [src/z_zone.cpp](src/z_zone.cpp).

| Option | Default | Values | Effect | Flags |
| --- | --- | --- | --- | --- |
| `kartdebugitem` | `NONE` | Item result name | `CV_NETVAR`. Forces every item box roulette to roll this exact item. | C |
| `kartdebugamount` | `1` | `1`–`255` | `CV_NETVAR`. Forces the item count rolled by `kartdebugitem`. | C |
| `kartdebugdistribution` | `Off` | `Off`, `On` | `CV_NETVAR`. Displays live item-odds distribution probabilities on screen. | C |
| `kartdebughuddrop` | `Off` | `Off`, `On` | `CV_NETVAR`. Forces HUD drop/testing visualization. | C |
| `kartdebugshrink` | `Off` | `Off`, `On` | `CV_NETVAR`. Forces shrink-state testing behavior. | C |
| `kartdebugcheckpoint` | `Off` | `Off`, `On` | Local overlay visualizing map checkpoints. | — |
| `kartdebugnodes` | `Off` | `Off`, `On` | Local overlay showing network node debug data. | — |
| `kartdebugcolorize` | `Off` | `Off`, `On` | Local debug colorization helper. | — |
| `netstat` | `Off` | `Off`, `On` | Displays real-time incoming/outgoing network bandwidth and packet stats on screen. | — |
| `playbackspeed` | `1` | `1`–`10` | Fast-forward multiplier during demo/replay playback. | — |
| `perfstats` *(Saturn)* | `Off` | `Off`, `Rendering`, `Logic`, `Bots`, `ThinkFrame`, `PreThinkFrame`, `PostThinkFrame` | Shows live frame/tic CPU timing profiler on screen. | — |
| `lua_profile` *(Saturn)* | `0` | `0` or positive integer | Controls Lua hook profiling output. | — |

| Command | Who | Effect |
| --- | --- | --- |
| `cheats` | Server / admin | Enable or inspect cheat status in the current session. |
| `devmode [flags]` | Single-player / local | Toggle developer debug mode flags (unlocks map/coordinate cheats and overlays). |
| `isgamemodified` | Anyone | Report whether the current session is flagged as modified/cheated. |
| `god` / `noclip` | Single-player / cheat | Toggle invulnerability or wall-clipping cheat. |
| `setrings <amount>` / `setlives <amount>` | Server / admin (in level) | Set your rings or lives via the cheat path. |
| `angle <degrees>` | Server / admin (in level) | Set your kart's facing angle. |
| `scale <decimal>` | Single-player / cheat | Change your kart's scale factor. |
| `gravflip` | Single-player / cheat | Flip your kart's gravity upside down. |
| `hurtme <damage>` | Single-player / cheat | Inflict test damage on yourself. |
| `teleport -x <x> -y <y> [-z <z>]` / `rteleport` | Single-player / cheat | Teleport to absolute or relative coordinates. |
| `savecheckpoint` | Single-player / cheat | Save a temporary checkpoint at your current spot. |
| `skynum <num>` / `weather <num>` | Single-player / cheat | Change the current map's sky texture or weather effect. |
| `objectplace` | Single-player / devmode | Enter interactive in-level map-object placement mode. |
| `numthinkers` / `countmobjs` | Anyone | Print total active thinker or mobj counts in the current level. |
| `memfree` / `memdump` | Anyone | Print zone-memory usage or dump memory allocations. |
| `drop <count>` / `droprate <percent>` | Debug build (`PACKETDROP`) | Intentionally drop outgoing packets to test packet-loss resilience (great for testing `cl_netrepeatinput`). |
| `causecfail` | Debug build (`_DEBUG`) | Intentionally trigger a consistency failure to test resync handling. |
| `togglemodified` / `archivetest` | Debug build (`_DEBUG`) | Toggle modified-game flag or run internal archive tests. |
| `dumplua` | Build with `LUA_ALLOW_BYTECODE` | Dump loaded Lua bytecode diagnostics. |
