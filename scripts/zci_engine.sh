#!/usr/bin/env sh
# zci_engine.sh - check that the zuraffa_ci dev-dependency engine satisfies the
# pin. The gate drives the repo's dev-dependency engine (`dart run
# zuraffa_ci:local_ci`, which resolves zuraffa_ci from this package config — the
# same engine CI's reusable-dart.yml runs), so the guard consults that engine
# and never a global activation: the two cannot skew on engine version.
#
# Source it from an adapter instead of hand-rolling the check, after `dart pub
# get` (the `dart run` probes need the package config):
#
#   dart pub get
#   . "$(dirname "$0")/zci_engine.sh"
#   zci_engine_guard || exit 2
#   exec dart run zuraffa_ci:local_ci "$@"
#
# The pin is ZURAFFA_CI_VERSION, a pub version constraint (default ^1.0.0).
# `zci_engine_guard` fails with the remedy when the dev-dependency engine does
# not satisfy it, instead of running a stranger.
#
# Satisfaction is decided by the engine itself (`zci version --satisfies`), so
# the contract and the engine can never disagree about semver. An engine older
# than that command cannot answer; the guard then falls back to comparing the
# resolved version against the pin's lower bound, which is exactly the
# stale-engine failure this contract exists to catch. The fallback is a floor,
# not a full constraint: a probe-less engine above the floor is kept.
#
# Every helper is prefixed `zci_engine_` and every temporary `_zci_`, so a
# source cannot collide with the adapter's own names. POSIX sh only.

# The pin to satisfy.
zci_engine_pin() {
  printf '%s' "${ZURAFFA_CI_VERSION:-^1.0.0}"
}

# The zuraffa_ci version the repo's dev dependency resolves to, empty when none.
zci_engine_activated() {
  dart run zuraffa_ci:zci version 2>/dev/null |
    grep -oE '[0-9]+\.[0-9]+\.[0-9]+([-+][0-9A-Za-z.-]+)?' | head -1
}

# The lower bound of a constraint: ^1.2.3 / >=1.2.3 / ~>1.2.3 / 1.2.3 -> 1.2.3.
# Fails when the pin has no lower bound to read (an upper bound, or a typo):
# awk would coerce that text to 0.0.0, which every engine satisfies.
zci_engine_floor() {
  _zci_floor="$(printf '%s' "$1" |
    sed -e 's/^[[:space:]]*//' -e 's/^[~^]//' -e 's/^>=//' -e 's/^>//' \
      -e 's/^=[[:space:]]*//' -e 's/[[:space:]].*$//')"
  case "$_zci_floor" in
    [0-9]*) printf '%s' "$_zci_floor" ;;
    *) return 1 ;;
  esac
}

# version_ge A B: A is at least B on the release core; a pre-release sorts
# below its release (1.0.0-dev.4 < 1.0.0), as pub does.
zci_engine_version_ge() {
  awk -v a="$1" -v b="$2" 'BEGIN {
    pre_a = (index(a, "-") > 0); pre_b = (index(b, "-") > 0)
    sub(/[-+].*$/, "", a); sub(/[-+].*$/, "", b)
    split(a, A, "."); split(b, B, ".")
    for (i = 1; i <= 3; i++) {
      x = (i in A) ? A[i] + 0 : 0
      y = (i in B) ? B[i] + 0 : 0
      if (x > y) exit 0
      if (x < y) exit 1
    }
    if (pre_a && !pre_b) exit 1
    exit 0
  }'
}

# satisfies <pin>: 0 when the dev-dependency engine satisfies it, else 1.
zci_engine_satisfies() {
  _zci_pin="$1"
  _zci_code=0
  dart run zuraffa_ci:zci version --satisfies "$_zci_pin" \
    >/dev/null 2>&1 || _zci_code=$?
  case "$_zci_code" in
    0) return 0 ;;
    1) return 1 ;;
  esac
  # The engine predates the question: judge by the pin's floor.
  _zci_activated="$(zci_engine_activated)"
  [ -n "$_zci_activated" ] || return 1
  _zci_floor="$(zci_engine_floor "$_zci_pin")" || return 1
  zci_engine_version_ge "$_zci_activated" "$_zci_floor"
}

# guard: ensure the dev-dependency engine satisfies the pin. The gate runs that
# engine, so an unsatisfied dev dependency is a pubspec problem, not something
# to paper over with a global activation.
zci_engine_guard() {
  _zci_pin="$(zci_engine_pin)"
  if zci_engine_satisfies "$_zci_pin"; then
    return 0
  fi
  _zci_activated="$(zci_engine_activated)"
  printf 'zci: the zuraffa_ci dev dependency (%s) does not satisfy %s\n' \
    "${_zci_activated:-none}" "$_zci_pin" >&2
  printf 'zci: fix dev_dependencies in pubspec.yaml to satisfy %s, then dart pub get\n' \
    "$_zci_pin" >&2
  return 1
}
