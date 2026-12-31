#!/usr/bin/env bash
# Cross-compiles the treesitter parsers this config uses into Windows DLLs,
# placed in windows-runtime/parser/ so Windows machines without a C compiler
# still get full treesitter highlighting.
#
# Run from Linux/WSL (needs: git, curl, python3, nvim with this config's
# nvim-treesitter plugin installed). Zig is downloaded automatically if not
# on PATH — no root needed. Re-run after updating nvim-treesitter, then
# commit the new DLLs and parser-revisions.json.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$REPO/windows-runtime/parser"
WORK="${TMPDIR:-/tmp}/nvim-win-parsers"
mkdir -p "$OUT" "$WORK/src"

# Languages from lua/plugins/treesitter.lua; `requires` deps resolved below.
LANGS=(c c_sharp cpp lua vim vimdoc query markdown markdown_inline python
    tsx typescript javascript php html css json yaml xml bash dockerfile razor sql)

# Locate the installed nvim-treesitter plugin (for its pinned revisions)
PLUGIN=""
for d in "$HOME/.local/share/nvim/lazy/nvim-treesitter" \
    "$HOME/AppData/Local/nvim-data/lazy/nvim-treesitter"; do
    [ -d "$d" ] && PLUGIN="$d" && break
done
[ -n "$PLUGIN" ] || { echo "nvim-treesitter plugin not found — run :Lazy sync first"; exit 1; }

# Zig: use PATH, else download a pinned release into the work dir
if command -v zig >/dev/null; then
    ZIG=zig
else
    ZIG_VER=0.17.1
    if [ ! -x "$WORK/zig-x86_64-linux-$ZIG_VER/zig" ]; then
        echo "Downloading zig $ZIG_VER..."
        curl -sL "https://ziglang.org/download/$ZIG_VER/zig-x86_64-linux-$ZIG_VER.tar.xz" |
            tar xJ -C "$WORK"
    fi
    ZIG="$WORK/zig-x86_64-linux-$ZIG_VER/zig"
fi

# Dump name/url/revision/location for the languages + their `requires` deps
nvim --headless -l /dev/stdin > "$WORK/list.txt" <<EOF
local parsers = dofile("$PLUGIN/lua/nvim-treesitter/parsers.lua")
local want = { $(printf '"%s", ' "${LANGS[@]}") }
local seen, order = {}, {}
local function add(name)
    if seen[name] then return end
    local p = parsers[name]
    if not p then return end -- query-only module (ecma, jsx, html_tags)
    seen[name] = true
    for _, r in ipairs(p.requires or {}) do add(r) end
    if p.install_info then table.insert(order, name) end
end
for _, n in ipairs(want) do add(n) end
for _, n in ipairs(order) do
    local ii = parsers[n].install_info
    io.write(n .. " " .. ii.url .. " " .. ii.revision .. " " .. (ii.location or "-") .. "\n")
end
EOF

: > "$REPO/windows-runtime/parser-revisions.json.tmp"
echo "[" >> "$REPO/windows-runtime/parser-revisions.json.tmp"
first=1
while read -r name url rev loc; do
    key=$(echo "$url@$rev" | md5sum | cut -d' ' -f1)
    repo="$WORK/src/$key"
    if [ ! -d "$repo" ]; then
        git init -q "$repo"
        git -C "$repo" remote add origin "$url"
        git -C "$repo" fetch -q --depth 1 origin "$rev"
        git -C "$repo" checkout -q FETCH_HEAD
    fi
    dir="$repo"
    [ "$loc" != "-" ] && dir="$repo/$loc"
    srcs=("$dir/src/parser.c")
    cc_cmd=("$ZIG" cc)
    [ -f "$dir/src/scanner.c" ] && srcs+=("$dir/src/scanner.c")
    [ -f "$dir/src/scanner.cc" ] && { srcs+=("$dir/src/scanner.cc"); cc_cmd=("$ZIG" c++); }
    "${cc_cmd[@]}" -target x86_64-windows-gnu -Os -shared -I "$dir/src" "${srcs[@]}" -o "$OUT/$name.dll"
    rm -f "$OUT/$name.dll.obj" "$OUT/$name.lib" "$OUT/parser.lib" "$OUT/$name.pdb"
    [ $first -eq 0 ] && echo "," >> "$REPO/windows-runtime/parser-revisions.json.tmp"
    printf '{"name":"%s","url":"%s","revision":"%s","location":"%s"}' "$name" "$url" "$rev" "${loc/-/}" \
        >> "$REPO/windows-runtime/parser-revisions.json.tmp"
    first=0
    echo "built $name"
done < "$WORK/list.txt"
echo "]" >> "$REPO/windows-runtime/parser-revisions.json.tmp"
mv "$REPO/windows-runtime/parser-revisions.json.tmp" "$REPO/windows-runtime/parser-revisions.json"
echo "done — DLLs in $OUT"
