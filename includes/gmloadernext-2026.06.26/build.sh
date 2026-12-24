# Runs once for each architecture. What goes in $PORT ends up in the folder of every port that includes this.
cp -a "$SRC/gmloader" "$BUILD/gmloader"; cd "$BUILD/gmloader"

cxx=$(ls -d /opt/boatyard/gcc/*/"$BOATYARD_TRIPLET"/include/c++/* | grep "/$BOATYARD_TRIPLET/" | head -1)
# The date and commit go into the program (strings gmloadernext.aarch64 | grep GIT_), so they're the source's, not today's
make -f Makefile.gmloader ARCH="$BOATYARD_TRIPLET" PKG_CONFIG=pkg-config OPTM="$CFLAGS" STATIC_LIBSTDCXX=1 \
  LLVM_FILE="$(ls /usr/lib/llvm-*/lib/libclang*.so.1 | head -1)" \
  LLVM_INC="$cxx $cxx/$BOATYARD_TRIPLET $BOATYARD_SYSROOT/usr/include/$BOATYARD_TRIPLET $BOATYARD_SYSROOT/usr/include" \
  BUILD_DATE=20260626 GITHUB_SHA=522d964025e8ecb739c5aeb0f57afaf6f7927849 GITHUB_REF_NAME=master
$STRIP --strip-debug -o "$PORT/gmloadernext.$ARCH" "build/$BOATYARD_TRIPLET/gmloader/gmloadernext.$ARCH"

# Android's own libraries, which the game's program expects. Google makes these; gmloader-next ships them as they are.
mkdir -p "$PORT/lib" "$PORT/licenses"
case $ARCH in
  aarch64) cp -r lib/arm64-v8a "$PORT/lib/" ;;
  armhf) cp -r lib/armeabi-v7a lib/armeabi-v7a-r19 "$PORT/lib/" ;;  # r19 is for older 32-bit devices: see gmloader-next's lib/README
esac
cp LICENSE.md "$PORT/licenses/LICENSE.gmloader-next.md"
