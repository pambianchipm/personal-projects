# Setting up the writing skills everywhere

The `co-write`, `humanizer`, and `storyscope` skills live in `.claude/skills/` in this repo.
Claude Code already uses them in this repo. Each place below needs one setup step.

## Your computer (every Claude Code project)

Run once, and again whenever the skills change:

```bash
curl -fsSL https://raw.githubusercontent.com/pambianchipm/personal-projects/main/scripts/install-global.sh | bash
```

This copies the three skills into `~/.claude/skills/` and adds the co-write rule to
`~/.claude/CLAUDE.md`. Your own content in that file stays as it is.

It also installs claude-ads and the design skills (see the last two sections). Set
`CLAUDE_ADS=0` or `CLAUDE_DESIGN=0` before the command to skip either one.

## Claude Code on the web (every repo)

Open the cloud environment menu in a session's title bar, choose Edit, and add this line to
the Setup script:

```bash
curl -fsSL https://raw.githubusercontent.com/pambianchipm/personal-projects/main/scripts/install-global.sh | bash
```

New sessions in that environment will then pick up the latest skills, whatever repo they
open.

## Claude.ai and the Claude desktop app

1. Download the three zips in `skills-dist/`.
2. In Settings, open Capabilities, then Skills, and upload each zip. Upload `humanizer` and
   `storyscope` before `co-write`, because co-write calls them.
3. In Settings, under Profile, add this to your personal preferences:

   > When I ask for writing (posts, emails, essays, stories, outreach, copy, application
   > essays), use my co-write skill.

After editing a skill, run `scripts/package-skills.sh` and upload the new zip in place of the
old one.

## Your voice

Add two or three paragraphs you wrote to `.claude/skills/co-write/voice.md`, then rerun the
installer and rebuild the zips. This repo is public, so only paste writing you are fine
sharing.

## Third-party: claude-ads

[claude-ads](https://github.com/AgriciDaniel/claude-ads) is Daniel Agrici's paid-advertising
toolkit for Claude Code, under the MIT license. It adds an `/ads` skill, 33 sub-skills (one
per ad platform plus planning, creative, reporting and monitoring) and 25 agents. Start with
`/ads setup`, then `/ads audit`.

The installer pins it to the commit behind release v2.1.0 and runs its own installer, which
records every file it writes and refuses to overwrite anything else. Its Python helpers
(report rendering, page fetching) install only on Python 3.11 or 3.12. On any other version
the skills and agents still install, without the helpers.

To upgrade, read the new release, then change `ads_ref` and `ads_sha` in
`scripts/install-global.sh`. To remove it from a machine, run the `uninstall.sh` in its repo
with `--target=claude`.

It is not packaged for Claude.ai or the desktop app. It is built for Claude Code, and its
`/ads` skill hands work to agents and sub-skills that an uploaded single skill would not have.

## Third-party: design skills

Sixteen skills for front-end and website work, from four MIT-licensed repos:

| Skills | Repo |
|---|---|
| `emil-design-eng`, `animate`, `review-animations`, `improve-animations`, `find-animation-opportunities`, `remove-animations`, `animation-performance`, `animation-vocabulary`, `apple-design`, `mobile-native`, `break-ui`, `prototype`, `pick-ui-library` | [emilkowalski/skills](https://github.com/emilkowalski/skills) |
| `web-design-engineer` | [ConardLi/garden-skills](https://github.com/ConardLi/garden-skills) |
| `landing-page-design` | [elayadesign/ai-design-skills](https://github.com/elayadesign/ai-design-skills) |
| `tastemaker` (with `ideagram` inside it) | [codeswithroh/tastemaker](https://github.com/codeswithroh/tastemaker) |

The installer fetches each repo at a pinned commit and copies only those folders, each with
the repo's LICENSE. It marks every folder it writes with `.installed-by-personal-projects`
and never replaces a folder of the same name that lacks the mark, so a skill you installed
another way stays put. The skills for Swift, Expo, Sonner, video and image generation in
those repos are left out.

`prototype`, `pick-ui-library` and `review-animations` only run when you call them by name.
`tastemaker` keeps project notes in `.tastemaker/` in the repo you are working in and your
preferences in `~/.tastemaker/`, and its scripts fetch icons and photos only from the hosts
listed in its `SECURITY.md`.

To upgrade one, read the skill files at the new commit, then change its sha in
`scripts/install-global.sh`. To remove them, delete the folders in `~/.claude/skills/` that
contain `.installed-by-personal-projects`.

They are not in `skills-dist/`. To use one in Claude.ai or the desktop app, zip its folder
from `~/.claude/skills/` and upload it under Settings, Capabilities, Skills.

## Video and sound tools

Four skills for making video and sound in code, and the tools they call.

| Skill | What it is for | Repo |
|---|---|---|
| `video-tools` | Checks the tools are installed and says which skill fits which job | This repo |
| `lemo-opuscar` | A short film or animation in one of about a hundred looks, made entirely in code | [lemomo-ai/lemo-opuscar](https://github.com/lemomo-ai/lemo-opuscar), MIT for code and CC BY-NC 4.0 for docs |
| `earshot` | One sound effect from a request in words, rendered in code | [Leonxlnx/earshot](https://github.com/Leonxlnx/earshot), MIT |
| `real-sound` | A soundtrack for a code-made video, from real licensed recordings placed on the picture's cue frames | The same earshot repo |

The installer fetches the three outside skills at pinned commits, the same way as the design
skills, and marks each folder it writes.

The tools are installed by `scripts/video-tools.sh`, which the installer copies to
`~/.claude/tools/video-tools/`:

- **ffmpeg 7 with ffprobe.** Installed by the installer itself on Linux, since it is small. The
  film library needs version 7 or later to master a film's sound. The static build has no
  versioned address, so its checksum is the pin: when the publisher replaces the build, the
  download fails the check and the script says so. On a Mac, run `brew install ffmpeg`.
- **The Lemo-Opuscar style library**, at the same commit as its skill, in `~/lemo-opuscar`,
  with its two Node packages installed from its lockfile and its Python packages at the
  versions in `setup/video-constraints.txt`. It is about 300 MB.
- **The earshot command**, at the same commit as its skills, in its own Python environment.
  It is about 400 MB.

The library and earshot are not installed until a video task asks for them: the `video-tools`
skill tells Claude to run the script, which took under a minute in a cloud session. To
install everything up front, set `CLAUDE_VIDEO=all` before the installer. Set `CLAUDE_VIDEO=0`
to skip the skills and the tools.

A generated voice is one more step, `~/.claude/tools/video-tools/video-tools.sh voice`. It
adds the film library's voice tier, about 1 GB: Kokoro, an offline English voice model under
the Apache 2.0 licence, and a speech check that catches words spoken wrongly. It is installed
only when asked for.

Not installed: the film library's music tier, earshot's listening models, and earshot's MCP
server. The skills work through the command line without them.

Tested together on Nov 29, 2026 in a cloud session: a two-second test film rendered to
1920 by 1080, a generated sound mixed in, and the result mastered with ffmpeg 7. The voice
tier was tested the same day: three sentences in four voices, with the speech check run on
each.

To upgrade anything, read the new version, change its pin in both `scripts/install-global.sh`
and `scripts/video-tools.sh`, install without the constraints file, test a render and a sound,
and replace `setup/video-constraints.txt` with the new `pip freeze`.
