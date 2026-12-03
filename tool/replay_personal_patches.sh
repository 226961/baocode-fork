#!/usr/bin/env bash
set -euo pipefail

# 将固定基线后的个人提交重放到目标正式版；只写入新的临时检出目录。
if [[ $# != 4 ]]; then
  printf 'Usage: %s <patch-base> <patch-head> <upstream-target> <new-directory>\n' "$0" >&2
  exit 2
fi
repo=$(git rev-parse --show-toplevel)
base=$(git rev-parse --verify --end-of-options "$1^{commit}")
source=$(git rev-parse --verify --end-of-options "$2^{commit}")
target=$(git rev-parse --verify --end-of-options "$3^{commit}")
replay=$4

if ! git merge-base --is-ancestor "$base" "$source" ||
   [[ "$base" == "$source" || -n "$(git rev-list --merges "$base..$source")" ]]; then
  printf 'Personal patches must be a non-empty linear series after %s.\n' "$base" >&2
  exit 1
fi
if [[ -e "$replay" ]]; then
  printf 'Replay destination already exists: %s\n' "$replay" >&2
  exit 1
fi

git clone --quiet --shared --no-checkout -- "$repo" "$replay"
git -C "$replay" checkout --quiet --detach "$target"
patch_file=$(mktemp)
trap 'rm -f "$patch_file"' EXIT
git format-patch --stdout --no-signature --keep-subject --binary "$base..$source" > "$patch_file"
if ! git -C "$replay" -c user.name='Personal patch replay' \
  -c user.email='patch-replay@localhost' am --keep --3way < "$patch_file"; then
  printf 'Patch replay failed in %s. Inspect git am --show-current-patch there.\n' "$replay" >&2
  exit 1
fi
printf 'Replayed %s personal commits onto %s in %s\n' \
  "$(git rev-list --count "$base..$source")" "$target" "$replay"
