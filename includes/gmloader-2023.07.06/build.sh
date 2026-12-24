# The first gmloader, 32-bit only, for games whose program is armeabi-v7a. Newer games: gmloadernext.
cmake -S "$SRC/droidports" -B "$BUILD/gm" -G Ninja -DPLATFORM=linux -DPORT=gmloader -DARMHF=ON
cmake --build "$BUILD/gm"
$STRIP -o "$PORT/gmloader" "$BUILD/gm/gmloader"

ship_libs "$PORT/gmloader"
mkdir -p "$PORT/licenses"; cp "$SRC/droidports/LICENSE.md" "$PORT/licenses/LICENSE.gmloader.md"
