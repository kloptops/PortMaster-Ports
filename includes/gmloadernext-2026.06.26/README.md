# gmloader-next, 26 June 2026

[gmloader-next](https://github.com/JohnnyonFlame/gmloader-next) runs GameMaker games made for Android. A port gets it with one line in its `build.toml`:

```toml
include = ["gmloadernext-2026.06.26"]
```

That adds `gmloadernext.aarch64` and `gmloadernext.armhf`, `lib/` with Android's own libraries, and its license to the port's folder, so the port doesn't carry its own copy.
