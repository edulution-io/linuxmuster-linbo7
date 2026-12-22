#!/bin/bash
#
# Filename     : mask-linbo-password.sh
# Description  : masks the linbo password in the given logfiles, which are
#                readable for everyone through the [linbo] rsync module
# Usage        : mask-linbo-password.sh <logfile> [<logfile> ...]
# Date         : 20261222
#

SECRETS="${SECRETS:-/etc/rsyncd.secrets}"

LINBO_PASSWORD="$(sed -n 's/^linbo://p' "$SECRETS" 2> /dev/null | head -1)"
[ -n "$LINBO_PASSWORD" ] || exit 0
export LINBO_PASSWORD

# the password is passed in the environment, so it does not show up in ps
mask(){
  perl -pe 's/\Q$ENV{LINBO_PASSWORD}\E/*****/g'
}

RC=0
for file in "$@"; do
  [ -f "$file" ] && [ ! -L "$file" ] || continue
  # a compressed file would differ after every run
  case "$file" in
    *.gz) gzip -dc "$file" | perl -ne 'exit 3 if /\Q$ENV{LINBO_PASSWORD}\E/' ; [ "$?" = "3" ] || continue ;;
  esac
  tmpfile="$(mktemp)" || exit 1
  # write back into the same file to keep its owner and mode
  case "$file" in
    *.gz) gzip -dc "$file" | mask | gzip > "$tmpfile" ;;
    *) mask < "$file" > "$tmpfile" ;;
  esac
  [ "${PIPESTATUS[0]}" = "0" ] && { cmp -s "$file" "$tmpfile" || cat "$tmpfile" > "$file" ; } || RC=1
  rm -f "$tmpfile"
done

exit "$RC"
