## Notes

Thanks to [Alex Batalov](https://github.com/alexbatalov) and the contributors of [Fallout 2 Community Edition](https://github.com/fallout2-ce/fallout2-ce), Orson for the first version of this port, and
[BinaryCounter](https://github.com/binarycounter/OmniOSK) for the on-screen keyboard, and
[zakirullin](https://github.com/zakirullin) for the idea of larger fonts for handhelds, and
[Vitális Sándor](https://github.com/Sasabmeg/fallout-classic-dialog-font) for the Fallout Classic Dialog font, and
[Galmuri](https://github.com/quiple/galmuri) by Lee Minseo for the Korean one.

Buy Fallout 2 on GOG, download the offline installer for Windows (setup_fallout2_...exe) and copy it to `ports/fallout2`. It's unpacked on the first start. Or copy `master.dat`, `critter.dat`, `patch000.dat`, `data` and `sound` there from an installed game.

Saves are in `ports/fallout2/data/savegame`. Saves and files from older versions of this port keep working.

Conversations, messages and floating text use a larger version of the game's font. For the original size, or to play in a
language that isn't Western European, delete `ports/fallout2/fonts`.

### Unofficial Patch (recommended)

For a new game, get the [Unofficial Patch](https://github.com/BGforgeNet/Fallout2_Unofficial_Patch/releases) (`upu_v35.zip`): it fixes hundreds of bugs left in quests, scripts and text.
Copy the zip as it is to `ports/fallout2`. It's installed on the next start.

It needs a new game, so finish the one you're playing first. The port works without it too.

### 한국어 / Korean

Copy these to `ports/fallout2`, next to the game. They're installed on the next start. Start a new game afterwards.

1. The Unofficial Patch, as above: the translation is made for it.
2. The `.7z` file from [this page](https://m.cafe.daum.net/fallout/6G87/203).

UPU(`upu_v35.zip`)와 한글 패치 `.7z` 파일을 `ports/fallout2` 폴더에 넣고 게임을 시작하면 자동으로 설치됩니다. 새 게임으로 시작하세요.

Back to English: change `language=korean` in `fallout2.cfg` to `language=english`.

## Controls

| Button | Action |
|--|--|
| Left stick | Pointer (d-pad on devices without sticks) |
| Right stick | Scroll the map |
| A / B | Left click / right click (change the pointer) |
| X / Y | Inventory / character |
| D-pad up / down | Skilldex / Pip-Boy |
| D-pad left / right | Other hand / the weapon's next mode |
| L1 / L2 | Start combat / end turn |
| R1 / R2 | Slow pointer / end combat |
| Start | Menu, cancel |
| Select + A / B | Enter / 0 |
| Select + X / Y | Quick save / quick load |
| Select + L1 / R1 | Save / load |
| Select + L2 / R2 | Center on the player / automap |
| Select + d-pad | Replies 1 to 4 |
| Select + Start | Quit |

The keyboard opens by itself when there's something to type: D-pad or pointer to choose, A to type, B to delete,
Y for shift (twice to lock it), X for symbols, Start to cancel.

## Compile

PortMaster builds this from source. `build.toml` says which sources, `build.sh` how, and `patches/` has our changes.
