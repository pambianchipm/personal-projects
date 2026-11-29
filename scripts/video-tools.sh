#!/usr/bin/env bash
# Install the tools the video skills need, at pinned versions, once per machine:
#   ffmpeg 7 (with ffprobe), the Lemo-Opuscar style library, and the earshot sound tool.
#
#   scripts/video-tools.sh            everything
#   scripts/video-tools.sh ffmpeg     only ffmpeg (small and quick)
#   scripts/video-tools.sh voice      add the film library's voice tier: an offline English voice
#                                     model (Kokoro, Apache 2.0) and a speech check. About 1 GB.
#   scripts/video-tools.sh check      print what is installed, change nothing
#
# Safe to rerun: each part is skipped when its pinned version is already in place. Files go
# under VIDEO_TOOLS_HOME (default ~/.local/share/video-tools) and the commands are linked into
# VIDEO_TOOLS_BIN (default ~/.local/bin). The style library goes to ~/lemo-opuscar, which is
# where its skill looks for it. To upgrade anything, read the new version, then change its pin
# below and the constraints file beside this script.
set -euo pipefail

home="${VIDEO_TOOLS_HOME:-$HOME/.local/share/video-tools}"
bin="${VIDEO_TOOLS_BIN:-$HOME/.local/bin}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
constraints=""
for c in "$here/video-constraints.txt" "$here/../setup/video-constraints.txt"; do
  [ -f "$c" ] && constraints="$c" && break
done

# Pins. ffmpeg: the static build has no versioned address, so the checksum is the pin; when the
# publisher replaces the build, the download fails the check and nothing is installed.
ffmpeg_ver="7.0.2"
ffmpeg_url="https://johnvansickle.com/ffmpeg/releases/ffmpeg-release-amd64-static.tar.xz"
ffmpeg_sha256="abda8d77ce8309141f83ab8edf0596834087c52467f6badf376a6a2a4c87cf67"
opuscar_repo="https://github.com/lemomo-ai/lemo-opuscar.git"
opuscar_sha="439b98af08b04400f8fd8a8dd19cd773c0c96532"
opuscar_home="${LEMO_OPUSCAR_HOME:-$HOME/lemo-opuscar}"
earshot_repo="https://github.com/Leonxlnx/earshot"
earshot_sha="7a7f7c5c70d4a763a1eca4b3666af7c77e313f97"

say() { printf '%s\n' "$*"; }
ffmpeg_major() { "$1" -version 2>/dev/null | sed -n '1s/^ffmpeg version n\{0,1\}\([0-9][0-9]*\)\..*/\1/p'; }
sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }
make_venv() { # make_venv <dir>: Python 3.12 through uv when it is there, else the newest python3
  [ -x "$1/bin/python" ] && "$1/bin/python" -c pass 2>/dev/null && return 0
  rm -rf "${1:?}"
  if command -v uv >/dev/null; then uv venv --quiet --python 3.12 "$1"; else python3 -m venv "$1"; fi
}
pip_install() { # pip_install <venv> <args...>
  local venv="$1"; shift
  local cargs=(); [ -n "$constraints" ] && cargs=(-c "$constraints")
  if command -v uv >/dev/null; then uv pip install --quiet --python "$venv/bin/python" "${cargs[@]}" "$@"
  else "$venv/bin/python" -m pip install --quiet --disable-pip-version-check "${cargs[@]}" "$@"; fi
}

do_ffmpeg() {
  local have; have="$(command -v ffmpeg || true)"
  if [ -n "$have" ] && [ "$(ffmpeg_major "$have")" -ge 7 ] 2>/dev/null && command -v ffprobe >/dev/null; then
    say "ffmpeg: $("$have" -version | head -1 | cut -d' ' -f1-3) already on the path"; return 0
  fi
  if [ "$(uname -s)" != "Linux" ] || [ "$(uname -m)" != "x86_64" ]; then
    say "ffmpeg: version 7 or later is needed and this script only fetches it for Linux x86_64."
    say "        On a Mac: brew install ffmpeg"; return 0
  fi
  local dir="$home/ffmpeg-$ffmpeg_ver"
  if [ ! -x "$dir/ffmpeg" ]; then
    mkdir -p "$home"
    local tmp; tmp="$(mktemp -d)"
    curl -fsSL --retry 3 -o "$tmp/ffmpeg.tar.xz" "$ffmpeg_url"
    if [ "$(sha256 "$tmp/ffmpeg.tar.xz")" != "$ffmpeg_sha256" ]; then
      rm -rf "$tmp"; say "ffmpeg: the download does not match the pinned checksum; not installed" >&2; return 1
    fi
    mkdir -p "$dir"
    tar -xJf "$tmp/ffmpeg.tar.xz" -C "$dir" --strip-components=1
    rm -rf "$tmp"
  fi
  mkdir -p "$bin"
  ln -sf "$dir/ffmpeg" "$bin/ffmpeg"; ln -sf "$dir/ffprobe" "$bin/ffprobe"
  say "ffmpeg: $("$bin/ffmpeg" -version | head -1 | cut -d' ' -f1-3) linked into $bin"
  case ":$PATH:" in *":$bin:"*) ;; *) say "        add $bin to your PATH, ahead of the system ffmpeg" ;; esac
}

do_opuscar() {
  command -v git >/dev/null && command -v npm >/dev/null || { say "lemo-opuscar: git and Node 20 or later are needed; skipped" >&2; return 1; }
  local lib="$opuscar_home"
  if [ "$(git -C "$lib" rev-parse HEAD 2>/dev/null || true)" != "$opuscar_sha" ]; then
    if [ -e "$lib" ] && [ -n "$(ls -A "$lib" 2>/dev/null)" ] && [ ! -f "$lib/.pinned-by-video-tools" ]; then
      say "lemo-opuscar: $lib exists and was not put there by this script; left alone" >&2; return 1
    fi
    mkdir -p "$lib"
    git -C "$lib" init --quiet
    git -C "$lib" remote remove origin 2>/dev/null || true
    git -C "$lib" remote add origin "$opuscar_repo"
    git -C "$lib" config remote.origin.promisor true
    git -C "$lib" config remote.origin.partialclonefilter blob:none
    # the same sparse set the library's own installer uses: guides, tools and every style, no demo sources
    git -C "$lib" sparse-checkout set --no-cone '/*' '!/styles/*/demo/' '!/styleboard/' '!/docs/readme/' '!/docs/cover.jpg' '!/styles/*/poster.jpg' 2>/dev/null || true
    git -C "$lib" fetch --quiet --depth 1 --filter=blob:none origin "$opuscar_sha"
    git -C "$lib" -c advice.detachedHead=false checkout --quiet FETCH_HEAD
    echo "$opuscar_sha" > "$lib/.pinned-by-video-tools"
  fi
  # Packages, tracked the way the library tracks them, so its own check reads them as installed.
  local nsig; nsig="$(cat "$lib/package.json" "$lib/package-lock.json" | cksum | cut -d' ' -f1)"
  if [ "$(cat "$lib/node_modules/.lemo-ok" 2>/dev/null || true)" != "$nsig" ]; then
    (cd "$lib" && npm ci --ignore-scripts --no-audit --no-fund --loglevel=error)
    echo "$nsig" > "$lib/node_modules/.lemo-ok"
  fi
  # The renderer's browser: a no-op when the right one is already on the machine.
  (cd "$lib" && node node_modules/playwright-core/cli.js install chromium-headless-shell >/dev/null 2>&1) \
    || say "lemo-opuscar: could not fetch the headless browser; set PLAYWRIGHT_CHROME to one you have" >&2
  make_venv "$lib/.venv"
  local psig; psig="$(cat "$lib/requirements.txt" | cksum | cut -d' ' -f1)-$("$lib/.venv/bin/python" -V 2>&1 | cut -d. -f1,2)"
  if [ "$(cat "$lib/.venv/.lemo-core" 2>/dev/null || true)" != "$psig" ]; then
    pip_install "$lib/.venv" -r "$lib/requirements.txt"
    echo "$psig" > "$lib/.venv/.lemo-core"
  fi
  say "lemo-opuscar: library at $lib, commit ${opuscar_sha:0:7}, packages installed"
}

do_earshot() {
  local venv="$home/earshot-venv"
  if [ "$(cat "$venv/.pinned" 2>/dev/null || true)" != "$earshot_sha" ]; then
    mkdir -p "$home"
    make_venv "$venv"
    pip_install "$venv" "earshot @ git+$earshot_repo@$earshot_sha"
    echo "$earshot_sha" > "$venv/.pinned"
  fi
  mkdir -p "$bin"; ln -sf "$venv/bin/earshot" "$bin/earshot"
  say "earshot: commit ${earshot_sha:0:7}, linked into $bin"
}

do_voice() {
  local lib="$opuscar_home"
  [ "$(git -C "$lib" rev-parse HEAD 2>/dev/null || true)" = "$opuscar_sha" ] || do_opuscar
  local vsig; vsig="$(cat "$lib/requirements-voice.txt" | cksum | cut -d' ' -f1)-$("$lib/.venv/bin/python" -V 2>&1 | cut -d. -f1,2)"
  if [ "$(cat "$lib/.venv/.lemo-voice" 2>/dev/null || true)" != "$vsig" ]; then
    pip_install "$lib/.venv" -r "$lib/requirements-voice.txt"
    echo "$vsig" > "$lib/.venv/.lemo-voice"
  fi
  # the voice model: fetched by the library's own script, from the release it names
  [ -f "$lib/core/tts/kokoro-v1.0.onnx" ] && [ -f "$lib/core/tts/voices-v1.0.bin" ] || (cd "$lib" && sh tools/fetch.sh voice 2>/dev/null)
  say "voice: Kokoro model and speech check installed in $lib"
}

do_check() {
  local f; f="$(command -v ffmpeg || true)"
  if [ -n "$f" ]; then say "ffmpeg:       $("$f" -version | head -1 | cut -d' ' -f3) at $f"; else say "ffmpeg:       missing"; fi
  say "ffprobe:      $(command -v ffprobe || echo missing)"
  say "lemo-opuscar: $(git -C "$opuscar_home" rev-parse --short HEAD 2>/dev/null || echo missing) (pin ${opuscar_sha:0:7})"
  say "earshot:      $(cat "$home/earshot-venv/.pinned" 2>/dev/null | cut -c1-7 || true) $(command -v earshot || echo missing) (pin ${earshot_sha:0:7})"
  say "node:         $(node -v 2>/dev/null || echo missing)"
  if [ -f "$opuscar_home/core/tts/kokoro-v1.0.onnx" ]; then say "voice:        installed"; else say "voice:        not installed (video-tools.sh voice)"; fi
}

case "${1:-all}" in
  ffmpeg) do_ffmpeg ;;
  voice) do_voice ;;
  check) do_check ;;
  all) rc=0; do_ffmpeg || rc=1; do_opuscar || rc=1; do_earshot || rc=1; do_check; exit $rc ;;
  *) say "usage: video-tools.sh [ffmpeg|voice|check]"; exit 2 ;;
esac
