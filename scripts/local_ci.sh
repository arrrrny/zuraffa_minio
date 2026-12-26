#!/usr/bin/env bash
# gate-timeout: 28800
# local_ci.sh — run THIS repo's CI gate locally through the standardized
# zuraffa_ci engine (zuraffa_ci:local_ci), which reproduces the repository's
# pull_request workflows — including the reusable-dart caller in ci.yml.
#
# The engine pin and its guard live in scripts/zci_engine.sh: this adapter pins
# ZURAFFA_CI_VERSION, guards that a satisfying engine is activated, and
# delegates to zuraffa_ci:local_ci. The `# gate-timeout:` header is read by
# gate-run.sh; the engine's per-step ceiling is raised below because this repo
# carries a mutation gate whose slices run longer than the engine's 45m default.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PATH="${PUB_CACHE:-$HOME/.pub-cache}/bin:$PATH"
export PATH

# The engine pin: ^1.5.7 per issue #47. The installed zuraffa_ci (^1.5.8 in
# dev_dependencies) satisfies it; the guard activates exactly that.
: "${ZURAFFA_CI_VERSION:=^1.5.7}"
export ZURAFFA_CI_VERSION

# The engine's per-step hard ceiling defaults to 45m (zuraffa_ci), below one
# shard of the mutation sweep. Raise it for a gate invocation; a caller-supplied
# --step-timeout/--timeout wins. A subcommand (coverage, workspace, ...) is
# dispatched on its own first argument, so it is never given a flag it lacks.
STEP_TIMEOUT_DEFAULT=18000
step_timeout_args=()
if [ $# -eq 0 ] || [ "${1#-}" != "$1" ]; then
    has_timeout=0
    for arg in "$@"; do
        case "$arg" in
            --step-timeout|--step-timeout=*|--timeout|--timeout=*) has_timeout=1 ;;
        esac
    done
    if [ "$has_timeout" -eq 0 ]; then
        step_timeout_args=(--step-timeout "$STEP_TIMEOUT_DEFAULT")
    fi
fi

cd "$ROOT_DIR"
. "$ROOT_DIR/scripts/zci_engine.sh"
zci_engine_guard || exit 2
exec dart pub global run zuraffa_ci:local_ci --repo "$ROOT_DIR" \
    ${step_timeout_args[@]+"${step_timeout_args[@]}"} "$@"