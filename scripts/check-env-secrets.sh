#!/usr/bin/env bash
# Pre-commit check: fail if staged changes contain a value from the local
# .env file. Catches real credentials whatever their format.
set -euo pipefail

[ -f .env ] || exit 0

added=$(git diff --cached -U0 --no-color | grep '^+' | grep -v '^+++' || true)
[ -n "$added" ] || exit 0

status=0
while IFS= read -r line || [ -n "$line" ]; do
  line=${line#export }
  case "$line" in \#* | '') continue ;; esac
  case "$line" in *=*) ;; *) continue ;; esac
  key=${line%%=*}
  value=${line#*=}
  value=${value%\"} value=${value#\"}
  value=${value%\'} value=${value#\'}
  # Short values (true, 1, en) would match too much to be useful.
  [ ${#value} -ge 8 ] || continue
  if grep -qF -- "$value" <<<"$added"; then
    echo "Staged changes contain the value of $key from .env" >&2
    status=1
  fi
done <.env

exit $status
