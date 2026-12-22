#!/bin/sh
#
# Filename     : test_linbo-configure.sh
# Description  : tests for strip_onboot_passwords() of linbo-configure.sh
# Date         : 20261222
#

SCRIPT="$(dirname "$0")/../../src/serverfs/usr/share/linuxmuster/linbo/linbo-configure.sh"

oneTimeSetUp() {
  . "$(dirname "$0")/lib/extract_function.sh"
  extract_function "$SCRIPT" strip_onboot_passwords > "$SHUNIT_TMPDIR/functions.sh"
  . "$SHUNIT_TMPDIR/functions.sh"
}

strip() {
  rm -f "$SHUNIT_TMPDIR"/*.cmd
  echo "$1" > "$SHUNIT_TMPDIR/pc01.cmd"
  strip_onboot_passwords "$SHUNIT_TMPDIR" > /dev/null
  cat "$SHUNIT_TMPDIR/pc01.cmd"
}

test_strip_keeps_all_commands() {
  assertEquals 'create_image:1,upload_image:1' "$(strip 'linbo:Muster!,create_image:1,upload_image:1')"
}

test_strip_keeps_tokens_before_the_password() {
  assertEquals 'dryrun,upload_qdiff:1,noauto' "$(strip 'dryrun,linbo:Muster!,upload_qdiff:1,noauto')"
}

test_strip_handles_a_password_with_comma() {
  assertEquals 'upload_image:1' "$(strip 'linbo:Mus,ter!,upload_image:1')"
}

test_strip_leaves_files_without_password_alone() {
  assertEquals 'sync:1,start:1' "$(strip 'sync:1,start:1')"
}

test_strip_without_files() {
  rm -f "$SHUNIT_TMPDIR"/*.cmd
  assertTrue 'strip_onboot_passwords "$SHUNIT_TMPDIR"'
}

. "$(dirname "$0")/shunit2"
