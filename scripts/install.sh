#!/usr/bin/env sh
set -eu

# Install the Zig snippets from the pinned GitHub Gist revision.
# Linux honours XDG_CONFIG_HOME; macOS uses ~/.config/zed.

RAW_URL='https://raw.githubusercontent.com/mroczect/zig-snippets-for-zed/master/src/snippets.json'

OS_NAME=$(uname -s)
case "$OS_NAME" in
    Linux*)
        CONFIG_HOME=${XDG_CONFIG_HOME:-"$HOME/.config"}
        ;;
    Darwin*)
        CONFIG_HOME="$HOME/.config"
        ;;
    *)
        printf 'Unsupported operating system: %s\n' "$OS_NAME" >&2
        exit 1
        ;;
esac

SNIPPET_DIR="$CONFIG_HOME/zed/snippets"
DEST="$SNIPPET_DIR/zig.json"
TMP=$(mktemp)
DEST_TMP="$SNIPPET_DIR/.zig.json.tmp.$$"

cleanup() {
    rm -f "$TMP" "$DEST_TMP"
}
trap cleanup EXIT HUP INT TERM

if ! command -v curl >/dev/null 2>&1; then
    printf 'Error: curl is required.\n' >&2
    exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then
    printf 'Error: python3 is required for JSON validation.\n' >&2
    exit 1
fi

printf 'Downloading Zig snippets...\n'
curl --fail --location --retry 3 --retry-delay 1 --connect-timeout 15 --max-time 120 \
    --show-error "$RAW_URL" --output "$TMP"

printf 'Validating JSON and Zed snippet structure...\n'
python3 - "$TMP" <<'PY'
import json
import sys
from pathlib import Path

path = Path(sys.argv[1])
try:
    data = json.loads(path.read_text(encoding="utf-8"))
except (OSError, UnicodeError, json.JSONDecodeError) as exc:
    raise SystemExit(f"Invalid JSON: {exc}")

if not isinstance(data, dict) or not data:
    raise SystemExit("Invalid snippet file: expected a non-empty JSON object.")

for name, snippet in data.items():
    if not isinstance(name, str) or not isinstance(snippet, dict):
        raise SystemExit(f"Invalid snippet entry: {name!r}")
    if "body" not in snippet:
        raise SystemExit(f"Snippet {name!r} is missing required 'body'.")
    body = snippet["body"]
    if not isinstance(body, (str, list)):
        raise SystemExit(f"Snippet {name!r} has an invalid 'body'.")
    if isinstance(body, list) and not all(isinstance(line, str) for line in body):
        raise SystemExit(f"Snippet {name!r} body must contain only strings.")
    prefix = snippet.get("prefix")
    if prefix is not None and not isinstance(prefix, (str, list)):
        raise SystemExit(f"Snippet {name!r} has an invalid 'prefix'.")

print(f"Validated {len(data)} snippet entries.")
PY

mkdir -p "$SNIPPET_DIR"

if [ -f "$DEST" ]; then
    BACKUP="$DEST.backup.$(date +%Y%m%d-%H%M%S)"
    cp -p "$DEST" "$BACKUP"
    printf 'Existing file backed up to: %s\n' "$BACKUP"
fi

cp "$TMP" "$DEST_TMP"
chmod 0644 "$DEST_TMP"
mv -f "$DEST_TMP" "$DEST"

printf '\nInstalled successfully:\n%s\n' "$DEST"
printf 'Open a .zig file in Zed and try one of the snippet prefixes.\n'
printf 'If snippets are not refreshed, run: zed: reload\n'
