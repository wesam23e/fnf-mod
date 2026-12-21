# My Mod

A starter Psych Engine mod (tested layout for 0.6.x, 0.7.x and 1.0).

## Install
Drop the `My Mod` folder into your Psych Engine `mods/` folder, launch the game,
and enable it in **Mods** if it isn't already. Play it from **Story Mode → My Week** or **Freeplay → My Song**.

## What's inside
| Path | Purpose |
|---|---|
| `pack.json`, `pack.png` | Mod name, description, colour and icon in the Mods menu |
| `weeks/myweek.json` | Week with one song, Normal difficulty only |
| `images/storymenu/myweek.png` | Week title shown in Story Mode |
| `data/my-song/my-song.json` | Starter chart, 140 BPM, 126 notes (opponent plays, BF echoes) |
| `songs/my-song/Inst.ogg` | Placeholder 46 s beat that follows the chart. Replace with your own |
| `songs/my-song/README.txt` | Exact file names to drop your audio into |
| `stages/mystage.json` + `.lua` | Default stage layout using the built-in stage textures |
| `characters/opponent.json` | Opponent using Daddy Dearest's built-in sprites |
| `scripts/customHUD.lua` | Minimal HUD replacing the health bar, score and time bar |

## Adding your own audio
Drop your files into `songs/my-song/` using these exact names. No chart editing is needed, because `needsVoices` is already `true`.

| File | Required | Notes |
|---|---|---|
| `Inst.ogg` | Yes | Overwrite the placeholder beat |
| `Voices.ogg` | No | One vocals track for both characters |
| `Voices-Player.ogg` + `Voices-Opponent.ogg` | No | Use these two instead of `Voices.ogg` for separate vocals |

If a voices file is missing the song still plays, just without vocals.
The starter chart is timed for **140 BPM**. If your song uses a different BPM, re-chart it in the in-game Chart Editor so the notes match your music.

## Next steps
- **More difficulties:** add `my-song-easy.json` / `my-song-hard.json` and change `"difficulties"` in the week to `"Easy, Normal, Hard"`.
- **Your own opponent:** put `YourChar.png` + `YourChar.xml` in `images/characters/` and change `"image"` in `characters/opponent.json` (the in-game Character Editor makes this easy).
- **HUD tweaks:** colours, sizes and bounce strength are at the top of `scripts/customHUD.lua`.
