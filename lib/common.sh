# shellcheck shell=bash
# helpers shared by model-link scripts

log() {
  printf '%s\n' "$*" >&2
}

die() {
  local code=$1
  shift
  printf 'model-link: %s\n' "$*" >&2
  exit "$code"
}

expand_path() {
  local p=$1
  case $p in
    "~") printf '%s\n' "$HOME" ;;
    "~/"*) printf '%s/%s\n' "$HOME" "${p#~/}" ;;
    *) printf '%s\n' "$p" ;;
  esac
}
