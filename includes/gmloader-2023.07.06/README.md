# gmloader (32-bit), 6 July 2023

The first [gmloader](https://github.com/JohnnyonFlame/droidports), for GameMaker games whose Android program is 32-bit (`lib/armeabi-v7a`). For 64-bit ones, use
`gmloadernext-2026.06.26`.

```toml
include = ["gmloader-2023.07.06"]
```

That adds `gmloader`, the libraries it needs in `libs.armhf/`, and their licenses. The script has to add `$GAMEDIR/libs.armhf` to `LD_LIBRARY_PATH`.
