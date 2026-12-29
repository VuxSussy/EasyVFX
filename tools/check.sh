#!/usr/bin/env bash
# Builds the plugin and runs every check. Tools are taken from PATH unless
# ROJO / LUNE / LUAU_LSP / LUAU_DEFS are set.
set -euo pipefail
cd "$(dirname "$0")/.."

ROJO="${ROJO:-rojo}"
LUNE="${LUNE:-lune}"
LUAU_LSP="${LUAU_LSP:-luau-lsp}"
LUAU_DEFS="${LUAU_DEFS:-globalTypes.d.luau}"
PYTHON="${PYTHON:-python3}"

echo "== build"
"$ROJO" build default.project.json -o build/EasyVFX.rbxmx

echo "== type check (strict)"
"$ROJO" sourcemap default.project.json -o sourcemap.json
# The two bootstrap scripts require ReplicatedStorage.EasyVFX, which only exists
# after the plugin installs it into a place, so that one warning is expected.
# The pinned luau-lsp returns 1 on diagnostics or setup failure. Tolerate
# that status only when the known missing-plugin diagnostic was reported;
# crashes and other non-zero statuses must never silently pass.
analysis_status=0
analysis=$("$LUAU_LSP" analyze --platform=roblox --definitions="$LUAU_DEFS" --sourcemap=sourcemap.json src 2>&1) || analysis_status=$?
if [ "$analysis_status" -ne 0 ] && { [ "$analysis_status" -ne 1 ] || ! grep -Fq "TypeError: Unknown require: game/ReplicatedStorage/EasyVFX" <<<"$analysis"; }; then
	printf '%s\n' "$analysis"
	echo "luau-lsp analyze failed (exit $analysis_status)"
	exit "$analysis_status"
fi
errors=$(printf '%s\n' "$analysis" \
	| grep -v -e "Unknown require: game/ReplicatedStorage/EasyVFX" -e '^\[INFO\]' -e '^\[WARN\]' | grep . || true)
if [ -n "$errors" ]; then
	printf '%s\n' "$errors"
	echo "type errors found"
	exit 1
fi

echo "== builder + runtime tests"
"$LUNE" run tests/run.luau | tail -1

echo "== UI tests"
"$LUNE" run tests/ui.luau | tail -1

echo "== texgen selftest"
"$PYTHON" tools/texgen selftest | tail -1

echo "== texgen check (library v4 matches its recipes and the rules)"
"$PYTHON" tools/texgen check --fresh | tail -1

echo "== meshgen selftest and check (the mesh set matches its recipes and the rules)"
"$PYTHON" tools/meshgen selftest | tail -1
"$PYTHON" tools/meshgen check | tail -1

echo "== evfx selftest"
"$PYTHON" tools/evfx selftest | tail -1

echo "== evfx audit (no gate worse than the baseline)"
"$PYTHON" tools/evfx audit --check --no-scores | tail -2
