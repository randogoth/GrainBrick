#!/bin/sh
# HELP: GrainBrick granular sampler
# ICON: grainbrick
# GRID: GrainBrick

# muOS launcher for GrainBrick (upstream targets KNULLI ports).
# Layout inside MUOS/application/GrainBrick:
#   grainbrick/  upstream app folder (user samples/projects/recordings/settings live here too)
#   defaults/    upstream's demo samples, demo projects and default settings, seeded on launch
#   pylib/       pygame 2.6.1, relinked against the muOS system SDL2 libraries

. /opt/muos/script/var/retro.sh

# keep_cursor: don't LD_PRELOAD muOS's libmucursor.so. It wraps SDL_Init/SDL_InitSubSystem
# and finds the real functions with RTLD_NEXT, which fails when SDL is loaded later by
# Python's dlopen (RTLD_LOCAL): every SDL subsystem then fails with an empty error.
SETUP_APP "python3" "keep_cursor"

APP_DIR="$(cd "$(dirname "$0")" && pwd)"
APP="$APP_DIR/grainbrick"
DEFAULTS="$APP_DIR/defaults"
LOG="$APP/gb_launch.log"

cd "$APP" || exit 1
mkdir -p "$APP/samples" "$APP/projects" "$APP/recordings" "$APP/logs" || exit 1

# Seed demo content and default settings without overwriting user data
for SRC in "$DEFAULTS"/samples/* "$DEFAULTS"/projects/* "$DEFAULTS"/*.json; do
	[ -f "$SRC" ] || continue
	DST="$APP/${SRC#"$DEFAULTS"/}"
	if [ ! -e "$DST" ] && [ ! -L "$DST" ]; then
		cp "$SRC" "$DST" || exit 1
	fi
done

export GRAINBRICK_DISPLAY_FILTER=smooth
export PYTHONUNBUFFERED=1
export PYGAME_HIDE_SUPPORT_PROMPT=1
export PYTHONPATH="$APP_DIR/pylib:$APP/_vendor:$APP${PYTHONPATH:+:$PYTHONPATH}"

printf '\n=== GrainBrick Beta 2.0 (muOS package) %s ===\n' "$(date '+%F %T')" >>"$LOG"
/usr/bin/python3 "$APP/main.py" >>"$LOG" 2>&1
RESULT=$?
printf 'GrainBrick exit: %s\n' "$RESULT" >>"$LOG"
exit "$RESULT"
