# My PortMaster ports

The whole ports, recipes included. PortMaster lists them from [PortMaster-Core](https://github.com/kloptops/PortMaster-Core).

**Want one of these for your own ports?** Press **Use this template** above, then follow
[Your first port](https://github.com/kloptops/PortMaster-Core/blob/main/CONTRIBUTING.md). You don't need to know git.

```
ports/mygame/        a port: its script, what PortMaster shows, and mygame/ with the game
runtimes/NAME/       a runtime: something several ports share, installed once on the device
includes/NAME-VER/   an include: something ports carry their own copy of, like gmloader, built once
port                 ./port shows what it can do
```

- **Change something and push it (or `./port share`),** and a few minutes later there's a test zip on the [Releases](../../releases) page, with its own link.
- **Happy with it?** Press "Send it to PortMaster" on that page (or `./port send NAME`).

## What's in here

| | | Compiled from source |
|---|---|---|
| `ports/fallout1`, `ports/fallout2` | Fallout 1 and 2, on their Community Edition engines | yes, see `build.sh` |
| `ports/baldursgate`, `baldursgate2`, `icewinddale`, `planescapetorment` | The Infinity Engine games, on GemRB | they use the runtime |
| `runtimes/gemrb_0.9.5` | GemRB with Python, OpenAL and the on-screen keyboard | yes |
| `includes/gmloadernext-2026.06.26` | gmloader-next, for GameMaker games | yes, except Android's own libraries |

No game data is in this repo: players bring their own copy.
