# personal-projects

## Writing content

Any prose Claude writes or edits with Phin goes through the `co-write` skill
(`.claude/skills/co-write/SKILL.md`). That covers posts, emails, outreach, essays, stories,
scripts, marketing copy, docs meant for people, PR descriptions, and release notes. The skill
runs two editing passes:

- `storyscope` for structure, when the piece tells a story.
- `humanizer` for sentences, always.

Use it even when Phin does not name it. It does not apply to code, or to chat replies that
are not content Phin will use.

## Keeping the skills current

This repo is the source of truth for the three skills. `setup/README.md` explains how they
reach Phin's other machines, cloud sessions, and the Claude app.

- `humanizer` is a straight copy of upstream. See `.claude/skills/humanizer/UPSTREAM.md`.
- After editing any skill, run `scripts/package-skills.sh` to rebuild the upload zips in
  `skills-dist/`.
- The rule that `scripts/install-global.sh` adds to `~/.claude/CLAUDE.md` lives in
  `setup/global-claude-md.md`. Keep it in step with this file.
- `scripts/install-global.sh` also installs the third-party claude-ads skills from their own
  repo, pinned to one release. They are not copied here. See the claude-ads section in
  `setup/README.md` before changing the pin.
- It installs sixteen third-party design skills the same way, each repo pinned to a commit.
  See the design skills section in `setup/README.md` before changing a pin.
- `video-tools` is a fourth skill of ours. The installer also puts ffmpeg 7 on the path and fetches
  the third-party video skills at pinned versions; the heavier tools install the first time a video
  task asks for them. See the video section in `setup/README.md` before changing a pin.
