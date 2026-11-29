---
name: video-tools
description: "Set up and choose the tools for making video and sound in code: ffmpeg 7, the Lemo-Opuscar film styles, earshot for sound effects, and real-sound for soundtracks built from real recordings. Use before any task that renders a video or animation, mixes audio or adds sound effects; when ffmpeg is older than 7, the `earshot` command is missing, or a render fails for a missing tool; and when the user asks which video or sound tools are installed."
---

# Video tools: what is installed, and which one to use

Four pieces are installed for every project by `personal-projects/scripts/install-global.sh`. The skills are always there. The heavier tools are installed once per machine, at pinned versions, by one script.

## First, make sure the tools are there

```bash
bash ~/.claude/tools/video-tools/video-tools.sh check
```

If ffmpeg is older than 7, or the library or `earshot` is missing, run the same script with no argument. It takes under a minute on a fast connection and a few minutes on a slow one, and it is safe to rerun:

```bash
bash ~/.claude/tools/video-tools/video-tools.sh
```

It installs ffmpeg 7 with ffprobe, the Lemo-Opuscar style library at `~/lemo-opuscar`, and the `earshot` command, and links the commands into `~/.local/bin`. On a Mac it does not install ffmpeg: say so and ask the user to run `brew install ffmpeg`.

Every version is pinned in that script and in the constraints file beside it. Do not upgrade one by hand or let a tool update itself. To upgrade, read the new version first, change the pin in `personal-projects`, test a render and a sound, and rerun the installer.

## Which tool for which job

| The job | Use |
|---|---|
| A short film or animation in a named look, made entirely in code | The `lemo-opuscar` skill |
| One sound effect, an interface sound or an ambience, when no recording is at hand | The `earshot` skill |
| A whole soundtrack for a code-made video, from real licensed recordings placed on the picture's cue frames | The `real-sound` skill |
| Cutting and captioning footage a person filmed | The project's own editing skill, if it has one |

## Sound effects for an edit: find, place, then generate

Work in this order.

1. **Find a real recording.** The Openverse API searches several million openly licensed audio files and needs no key: `https://api.openverse.org/v1/audio/?q=<words>&license=cc0,pdm`. Each result carries `title`, `creator`, `license`, `url`, `foreign_landing_url` and a ready `attribution` line. Without a key it allows 100 requests a minute and 1,000 a day for each address, and a cloud machine shares its address, so the daily allowance can already be spent. Search with a few plain words, and cache what you download.
2. **Place it on the frame where the thing happens.** Take cue times from the picture: the code that draws the film knows when each thing moves. The `real-sound` skill's mixer places, levels and masters from a cue list.
3. **Generate what no library has.** `earshot make "<the sound in words>" -o <file>.wav` renders one in a few seconds, and `earshot build` makes one from parts.

## Licences, every time

- For work that will be used commercially, search with `license=cc0,pdm` (no credit needed) or `license_type=commercial`. Never use a result whose licence has NC in it for client or company work.
- Write a `CREDITS` file in the project for every recording used: title, creator, licence, and the page it came from. Use the result's own `attribution` line.
- A style in the film library can carry third-party fonts, samples or characters with their own terms. Read the style's notes before using it in something that will be published.

## A generated voice

Generated narration is allowed when it is good. Use it for a narrated animation or a cutaway. It does not replace a real person who is meant to be on camera.

```bash
bash ~/.claude/tools/video-tools/video-tools.sh voice
```

That adds the film library's voice tier, about 1 GB: Kokoro, an offline English voice model under the Apache 2.0 licence, and a speech check. Lines go in a small JSON file and `core/tts/tts.py` writes one sound file per line (`~/lemo-opuscar/core/README.md` has the command).

- **Always run the speech check** (`core/tts/asr_check.py`) on every line, because you cannot hear the result. In the first test it caught "retyping" spoken wrongly by two of four voices. Respell the word and render again until the check passes.
- **Let the user pick the voice by ear.** Render the same two sentences in three or four voices and send the files before narrating a whole film.
- **Use the offline model for anything published.** The tier also installs a client for an online voice service run by another company. Its terms for commercial use are not ours to assume, so leave it alone unless the user says otherwise.
- **An advertisement may need a disclosure.** Some places require an ad to say when a performer in it is generated. If the project's notes mention such a rule, follow them, and say so to the user before a narrated ad is published.

## Do not install without being asked

- The film library's music tier and earshot's listening models. They are large downloads.
- Any other plugin or tool a video or a post recommends. Read it first, and add it to the installer with a pinned commit if it earns a place.
