#!/bin/bash

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls


GAMEDIR="/$directory/ports/fallout2"
BINARY="fallout2-ce.${DEVICE_ARCH}"

cd "$GAMEDIR"

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

# Unpack the GOG installer on the first run
if [ -z "$(find . -maxdepth 1 -iname master.dat)" ] || [ -z "$(find . -maxdepth 1 -iname critter.dat)" ]; then
  if [ ! -f "$controlfolder/utils/patcher.txt" ]; then
    pm_message "This port requires the latest PortMaster to run, please go to https://portmaster.games/ for more info."
    sleep 5
    pm_finish
    exit 1
  fi

  export controlfolder DEVICE_ARCH ESUDO
  export PATCHER_FILE="$GAMEDIR/tools/patchscript"
  export PATCHER_GAME="Fallout 2"
  export PATCHER_TIME="1 to 5 minutes"
  $ESUDO chmod a+x "$PATCHER_FILE"
  source "$controlfolder/utils/patcher.txt"

  # Still no game: the patcher failed or had nothing to unpack
  if [ -z "$(find . -maxdepth 1 -iname master.dat)" ]; then
    pm_message "Fallout 2 is not installed yet: copy the GOG installer to ports/fallout2 and start again (log: patchlog.txt)."
    sleep 5
    pm_finish
    exit 1
  fi
fi

# The game needs at least 640x480, so render that high (or wide) in the shape of the screen
WIDTH=$((480 * DISPLAY_WIDTH / DISPLAY_HEIGHT / 2 * 2))
HEIGHT=480
if [ $WIDTH -lt 640 ]; then
  WIDTH=640
  # Square and tall screens: keep the width and add height
  HEIGHT=$((640 * DISPLAY_HEIGHT / DISPLAY_WIDTH / 2 * 2))
fi
# First start: our default settings
[ -f fallout2.cfg ] || cp fallout2.cfg.default fallout2.cfg
# Settings from this port's old version have no [screen] section
grep -q '^\[screen\]' fallout2.cfg || printf '\n[screen]\n' >> fallout2.cfg
# Put the screen size in the [screen] section; the player's other settings stay as they are
sed -i -E -e '/^(resolution_x|resolution_y|scale|windowed)=/d' \
  -e "s/^\[screen\].*/[screen]\nresolution_x=$WIDTH\nresolution_y=$HEIGHT\nscale=1\nwindowed=0/" fallout2.cfg

# Larger text for small screens. Without the fonts folder, the game's own font is used.
DATA="$(find . -maxdepth 1 -type d -iname data | head -n 1)"
DATA="${DATA:-./data}"
mkdir -p "$DATA"
rm -f "$DATA/font6.aaf" "$DATA/font7.aaf"
# The game looks for fonts in its data folder
[ -d fonts ] && cp fonts/*.aaf "$DATA/"

# merge FROM TO: moves a folder's contents into another. Windows doesn't care about capitals, Linux does: Text goes into
# TEXT if that's there.
merge() {
  local item name there
  mkdir -p "$2"
  for item in "$1"/*; do
    name="${item##*/}"
    # The same name in the other folder, in any capitals (nocaseglob below), or nothing (nullglob)
    there=("$2"/["${name:0:1}"]"${name:1}")
    if [ -d "$item" ]; then
      merge "$item" "${there[0]:-$2/$name}"
    else
      mv -f "$item" "${there[0]:-$2/$name}"
    fi
  done
}

# The Unofficial Patch and the Korean translation, if the player put their archives here (see README.md). They go to
# installed/ afterwards.
UPU="$(find . -maxdepth 1 -iname 'upu*.zip' | head -n 1)"
KOREAN="$(find . -maxdepth 1 -iname '*.7z' | head -n 1)"
if [ -n "$UPU$KOREAN" ]; then
  # For merge; and start without leftovers of an install that was cut off
  shopt -s nullglob nocaseglob
  rm -rf addon
  mkdir -p installed
  $ESUDO chmod a+x "$controlfolder/7zzs.$DEVICE_ARCH"
fi

if [ -n "$UPU" ]; then
  pm_message "Installing the Unofficial Patch..."
  "$controlfolder/7zzs.$DEVICE_ARCH" x -y -bd -oaddon "$UPU" > /dev/null
  if [ -f addon/mods/upu.dat ] && [ -f addon/mods_order.txt ]; then
    # The patch itself, and the list of what to load
    merge addon/mods mods
    mv -f addon/mods_order.txt mods/
    # Its scripts read settings from this
    mv -f addon/ddraw.ini .
    # Then its loose files; the zip goes out of the way, so that the next start doesn't do it again
    merge addon/data "$DATA"
    mv -f "$UPU" installed/
  else
    pm_message "$UPU isn't the Unofficial Patch, or not all of it was copied."
    sleep 5
  fi
  rm -rf addon
fi

if [ -n "$KOREAN" ] && [ ! -f mods/upu.dat ]; then
  pm_message "The Korean translation needs the Unofficial Patch: put upu_v35.zip in ports/fallout2 too."
  sleep 5
elif [ -n "$KOREAN" ]; then
  pm_message "Installing the Korean translation..."
  "$controlfolder/7zzs.$DEVICE_ARCH" x -y -bd -oaddon "$KOREAN" > /dev/null
  # Some of its files are read-only, and couldn't be replaced later
  chmod -R u+w addon 2> /dev/null
  # Only this game's translation has this file
  FILES="$(find addon -type d -iname data 2> /dev/null | head -n 1)"
  if [ -d "$FILES" ] && [ -n "$(find addon -iname fallout2font.dll)" ]; then
    # Its main and game menu have the words in the picture. The game draws them itself: save, load, preferences, quit, done
    find "$FILES" \( -iname mainmenu.frm -o -iname opbase.frm -o -iname opbtnoff.frm -o -iname opbtnon.frm \) -delete
    LC_ALL=C sed -i -e 's/^{0}{}{ *}/{0}{}{\xc0\xfa\xc0\xe5\xc7\xcf\xb1\xe2}/' \
      -e 's/^{1}{}{ *}/{1}{}{\xba\xd2\xb7\xaf\xbf\xc0\xb1\xe2}/' -e 's/^{2}{}{ *}/{2}{}{\xc8\xaf\xb0\xe6\xbc\xb3\xc1\xa4}/' \
      -e 's/^{3}{}{ *}/{3}{}{\xb0\xd4\xc0\xd3\xc1\xbe\xb7\xe1}/' -e 's/^{4}{}{ *}/{4}{}{\xbf\xcf\xb7\xe1}/' \
      "$(find "$FILES" -iname options.msg | head -n 1)"
    # The translated text and pictures
    merge "$FILES" "$DATA"
    # Switches the game to Korean letters
    cp tools/korean.fnt "$DATA/"
    # Choose the Korean text in the settings
    sed -i '/^language=/d' fallout2.cfg
    grep -q '^\[system\]' fallout2.cfg || printf '\n[system]\n' >> fallout2.cfg
    # The wide inventory and barter windows have English pictures, the normal ones have the translators'
    sed -i -e 's/^\[system\].*/[system]\nlanguage=korean/' -e 's/^inventory_columns=.*/inventory_columns=1/' \
      -e 's/^expand_barter_window=.*/expand_barter_window=0/' fallout2.cfg
    # Done, so not again on the next start
    mv -f "$KOREAN" installed/
  else
    pm_message "$KOREAN isn't a Korean translation for Fallout 2, or not all of it was copied."
    sleep 5
  fi
  rm -rf addon
fi
# Back to normal file name matching
shopt -u nullglob nocaseglob
# With this in the port's folder (build 19), the game takes every language for Korean
rm -f korean.fnt

# Pointer speed follows the screen; without sticks, the d-pad moves the pointer
sed -i -E "s/^(deadzone_scale|dpad_mouse_step) = .*/\1 = $((5 * WIDTH / 480))/" "$GAMEDIR/fallout2.ini"
# nosticks.ini goes on top of the normal controls
[ "$ANALOG_STICKS" = "0" ] && NOSTICKS="-c $GAMEDIR/nosticks.ini"

export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

# On-screen keyboard: opens with any text field. The keys are the ones fallout2.ini gives the d-pad, X, Y and Start.
# Not the system's too, which SDL opens on a Steam Deck
export SDL_ENABLE_SCREEN_KEYBOARD=0
export OMNI_AUTO_OPEN=1 OMNI_POINTER=1 OMNI_MODE=instant OMNI_EVENT_MODE=key OMNI_LAYOUT=phone OMNI_HEIGHT=0.45
export OMNI_UP_KEY=s OMNI_DOWN_KEY=p OMNI_LEFT_KEY=b OMNI_RIGHT_KEY=n OMNI_CHARSET_KEY=i OMNI_SHIFT_KEY=c OMNI_DISMISS_KEY=Escape
export OMNI_PANEL_COLOR=332C26 OMNI_KEY_COLOR=51483C OMNI_CLOSE_COLOR=51483C OMNI_FOCUS_COLOR=D09A2C OMNI_TEXT_COLOR=D8B04A OMNI_FOCUS_TEXT_COLOR=1E1608
# Raised keys in the game's style, with its own font
export OMNI_BEVEL=1.0 OMNI_WINDOW_ROUNDING=3 OMNI_KEY_ROUNDING=2 OMNI_OPACITY=1 OMNI_FONT="$GAMEDIR/keyboard.ttf" OMNI_FONT_SIZE=$((DISPLAY_HEIGHT / 22))

$ESUDO chmod a+x "$GAMEDIR/$BINARY"
# Process names are cut at 15 characters, so quitting needs the name without the architecture
$GPTOKEYB2 "fallout2-ce" -c "$GAMEDIR/fallout2.ini" $NOSTICKS &
pm_platform_helper "$GAMEDIR/$BINARY"
LD_PRELOAD="$GAMEDIR/libs.${DEVICE_ARCH}/libomni_osk.so${LD_PRELOAD:+:$LD_PRELOAD}" "./$BINARY"

pm_finish
