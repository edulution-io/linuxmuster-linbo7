#!/bin/sh
#
# Filename     : test_mask-linbo-password.sh
# Description  : tests for mask-linbo-password.sh
# Date         : 20261222
#

SCRIPT="$(dirname "$0")/../../src/serverfs/usr/share/linuxmuster/linbo/mask-linbo-password.sh"

setUp() {
  LOG="$SHUNIT_TMPDIR/pc01_linbo.log"
  export SECRETS="$SHUNIT_TMPDIR/rsyncd.secrets"
  echo 'linbo:Mu$t.r!' > "$SECRETS"
}

test_masks_every_occurrence_literally() {
  printf 'login linbo Mu$t.r!\nMu$txr!\n' > "$LOG"
  bash "$SCRIPT" "$LOG"
  assertEquals "$(printf 'login linbo *****\nMu$txr!')" "$(cat "$LOG")"
}

test_masks_compressed_logs() {
  echo 'login Mu$t.r!' | gzip > "$LOG.1.gz"
  bash "$SCRIPT" "$LOG.1.gz"
  assertEquals 'login *****' "$(gzip -dc "$LOG.1.gz")"
}

test_does_not_rewrite_compressed_logs_without_password() {
  echo 'nothing here' | gzip > "$LOG.3.gz"
  touch -t 202601010000 "$LOG.3.gz"
  bash "$SCRIPT" "$LOG.3.gz"
  assertEquals "" "$(find "$LOG.3.gz" -mmin -60)"
}

test_keeps_a_broken_archive() {
  echo 'no archive' > "$LOG.2.gz"
  bash "$SCRIPT" "$LOG.2.gz" 2> /dev/null
  assertEquals 'no archive' "$(cat "$LOG.2.gz")"
}

test_without_secrets_file_nothing_changes() {
  rm -f "$SECRETS"
  echo 'some text' > "$LOG"
  assertTrue 'bash "$SCRIPT" "$LOG"'
  assertEquals 'some text' "$(cat "$LOG")"
}

. "$(dirname "$0")/shunit2"
