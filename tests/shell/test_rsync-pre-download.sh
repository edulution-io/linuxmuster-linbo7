#!/bin/sh
#
# Filename     : test_rsync-pre-download.sh
# Description  : tests for the onboot upload functions of rsync-pre-download.sh
# Date         : 20261222
#

SCRIPT="$(dirname "$0")/../../src/serverfs/usr/share/linuxmuster/linbo/rsync-pre-download.sh"

oneTimeSetUp() {
  . "$(dirname "$0")/lib/extract_function.sh"
  extract_function "$SCRIPT" is_own_file mark_upload upload_marked > "$SHUNIT_TMPDIR/functions.sh"
  . "$SHUNIT_TMPDIR/functions.sh"
}

setUp() {
  CMDFILE="$SHUNIT_TMPDIR/pc01.cmd"
  MARKER="$SHUNIT_TMPDIR/upload/pc01"
  rm -rf "$CMDFILE" "$SHUNIT_TMPDIR/upload"
}

test_is_own_file_ignores_case() {
  assertTrue 'is_own_file R100-PC01 r100-pc01'
}

test_is_own_file_refuses_other_hosts_and_odd_names() {
  assertFalse 'is_own_file r100-pc02 r100-pc01'
  assertFalse 'is_own_file "" ""'
  assertFalse 'is_own_file ../pc01 ../pc01'
}

test_mark_upload_marks_upload_commands() {
  echo 'dryrun,create_image:1,upload_image:1,noauto' > "$CMDFILE"
  mark_upload "$CMDFILE" "$MARKER"
  assertTrue 'upload_marked "$MARKER"'
}

test_mark_upload_does_not_mark_other_commands() {
  echo 'sync:1,start:1' > "$CMDFILE"
  mark_upload "$CMDFILE" "$MARKER"
  assertFalse 'upload_marked "$MARKER"'
}

test_mark_upload_without_command_file_deletes_the_marker() {
  mkdir -p "$(dirname "$MARKER")"
  : > "$MARKER"
  mark_upload "$CMDFILE" "$MARKER"
  assertFalse 'upload_marked "$MARKER"'
}

test_upload_marked_expires() {
  mkdir -p "$(dirname "$MARKER")"
  touch -t 202601010000 "$MARKER"
  assertFalse 'upload_marked "$MARKER"'
}

. "$(dirname "$0")/shunit2"
