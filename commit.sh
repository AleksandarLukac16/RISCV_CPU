#!/usr/bin/env bash
# usage: ./commit.sh "commit message"
# stages everything in ~/RISC-V and commits it with the given message

set -e    # stop at the first command that fails

if [ $# -eq 0 ]; then
    echo "usage: $0 \"commit message\"" >&2
    exit 1
fi

cd ~/RISC-V
git add .
git commit -m "$*"
