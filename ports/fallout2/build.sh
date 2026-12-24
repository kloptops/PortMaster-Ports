# Runs once for each architecture. $SRC has the sources from build.toml with patches/ applied; what goes in $PORT ships.

# zlib goes inside the game, so the firmware's own is neither needed nor replaced
cp "$BOATYARD_SYSROOT/usr/lib/$BOATYARD_TRIPLET/libz.a" "$BOATYARD_PREFIX/lib/"

cmake -S "$SRC/fallout2-ce" -B "$BUILD/fallout2-ce" -G Ninja -DFALLOUT_VENDORED=OFF -DZLIB_LIBRARY="$BOATYARD_PREFIX/lib/libz.a"
cmake --build "$BUILD/fallout2-ce"
$STRIP -o "$PORT/fallout2-ce.$ARCH" "$BUILD/fallout2-ce/fallout2-ce"

# The engine's own data, packed with its tool: the same for both, so the PC build makes it
if [ "$ARCH" = x86_64 ]; then
  (cd "$SRC/fallout2-ce" && try_it "$BUILD/fallout2-ce/ce-dat-tool" create files/ce.dat "$PORT/ce.dat")
fi

# The on-screen keyboard
cmake -S "$SRC/omniosk" -B "$BUILD/omniosk" -G Ninja -DOMNI_BUILD_TESTS=OFF -DOMNI_BUILD_EVDEV=OFF
cmake --build "$BUILD/omniosk"
mkdir -p "$PORT/libs.$ARCH"
$STRIP -o "$PORT/libs.$ARCH/libomni_osk.so" "$BUILD/omniosk/lib/libomni_osk.so"
