# Third Xbox One controller not recognized — diagnosis & fix plan

Date: 2026-12-21 · Setup: Sunshine (server) → Moonlight (Shield) → RetroArch + Mupen64Plus-Next.
Two controllers work ("slots 1 and 3"), third is invisible to the game.

## Verdict

The third controller **does reach the server** — `sunshine.log 13:17:48`:
`Gamepad 2 will be Sunshine (libvirtualhid) X-Box Series Controller`.
The failure is downstream, in RetroArch's player-port assignment:

1. Each virtual pad registers **two** evdev joypad nodes:
   - `045e:0b13` "Sunshine (libvirtualhid) X-Box Series Controller" — the only device
     Sunshine creates, one per pad (`sunshine.log` + libvirtualhid source confirm).
   - `28de:11ff` "Microsoft X-Box 360 pad 0/1/2" — created by **Steam Input** (28de = Valve;
     string found in `steamclient.so`/`steamui.so`), mirroring each Sunshine pad as an
     X360-compatible device. No autoconfig profile matches it, but RetroArch still counts it.
2. RetroArch assigns player ports **sequentially per node**, not per physical pad
   (`retroarch.log`: "First unconfigured player is 1..6" alternating between node types;
   ends with *"Sunshine Virtual Xbox Controller disconnected from port 5"* +
   *"Microsoft X-Box 360 pad 2 disconnected from port 6"*).

   | physical pad | Sunshine node (045e:0b13) | duplicate node (28de:11ff) |
   |---|---|---|
   | 1 | port 1 | port 2 |
   | 2 | port 3 | port 4 |
   | 3 | **port 5** | **port 6** |

3. Mupen64Plus-Next only reads ports **1–4** → the third pad never reaches the game.
   "Slots 1 and 3" = ports 1 and 3, the two pads that fit under the limit.

Secondary smell: `ControllerNumber already allocated [0]/[1]` at session start suggests
stale slot state from the previous session (old `event4` node persisted). Harmless today;
a Sunshine restart clears it if controllers act flaky.

## Fix (implemented 2026-12-21)

**Kill Steam before RetroArch starts** — `modules/retroarch/default.nix` installs a
wrapper at `~/.local/bin/retroarch` (same pattern as `pegasus-wrapper.sh`):

1. Skip if a Steam game is running (`pgrep -f 'steam.*AppId'`).
2. Otherwise `pkill -TERM -x steam` (KILL fallback after 10 s).
3. Wait until no `28de` vendor nodes remain in `/sys/class/input/*/device/id/vendor`,
   so RetroArch enumerates exactly one node per controller → ports 1–3.
4. `exec` the wrapped RetroArch (`config.programs.retroarch.finalPackage` — the
   `package` option is `retroarch-bare`, which lacks the declarative `--appendconfig`).

All 9 RetroArch launch lines in `modules/pegasus/metadata/*.txt` now use the absolute
wrapper path. Direct terminal launches are shadowed by the same name.

Steam is unaffected otherwise: manual launches work; `pegasus-wrapper.sh` restarts it
on the next Pegasus launch (the next RetroArch launch kills it again).

### Fallbacks (if the wrapper misbehaves)
- udev rule hiding `28de:11ff` (`ID_INPUT_JOYSTICK=0`-style tagging; `MODE`/chmod alone
  does not remove a node from libudev enumeration — verify before relying on it).
- `input_joypad_driver = "sdl2"` instead of `"udev"` in retroarch.cfg.
- Manual per-port binding (tedious: identical node names).

## Verification protocol (after any change)
1. RetroArch UI: bindings on ports 1/2/3 only (no port 5/6 entries).
2. Mupen64: Controller → plug #1/#2/#3 all respond.
3. `sunshine.log`: clean gamepad allocation on next connect.

## Status
- [x] Diagnosis — duplicate creator identified: Steam Input, not libvirtualhid
- [x] Fix implemented: retroarch wrapper kills Steam (`modules/retroarch/default.nix`)
- [x] Pegasus metadata launch lines updated (`modules/pegasus/metadata/*.txt`)
- [ ] User: home-manager switch + live test (3 controllers on Mupen64 plugs 1–3)