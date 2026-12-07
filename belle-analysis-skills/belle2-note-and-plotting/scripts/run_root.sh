#!/bin/bash
# Robust wrapper: b2setup sometimes fails silently in non-interactive shells,
# giving "root: command not found". Source then exec root in the same shell.
source /cvmfs/belle.cern.ch/tools/b2setup light-2601-hyperion >/tmp/${USER}_pkg_b2setup.log 2>&1
if ! command -v root >/dev/null 2>&1; then
  echo "ERROR: b2setup did not put root on PATH (see /tmp/${USER}_pkg_b2setup.log)" >&2
  exit 1
fi
exec root "$@"
