#!/usr/bin/env bash
# 点我就能起。等价于 bash start.sh
cd "$(dirname "$0")" || exit 1
exec bash start.sh
