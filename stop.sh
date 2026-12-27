#!/usr/bin/env bash
# 蔓桥停止：先请 guard 退，再杀 harness。
cd "$(dirname "$0")" || exit 1
hp() { for p in $(pgrep -x python3 2>/dev/null); do cat /proc/$p/cmdline 2>/dev/null | tr '\0' ' ' | grep -q 'harness\.py' && echo $p; done; }
gp() { for p in $(pgrep -x bash 2>/dev/null); do cat /proc/$p/cmdline 2>/dev/null | tr '\0' ' ' | grep -q 'guard\.sh' && echo $p; done; }
: > logs/guard.stop
KILLED=0
for p in $(gp); do kill "$p" 2>/dev/null && KILLED=1; done
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do sleep 0.2; [ -z "$(gp)" ] && break; done
for p in $(gp); do kill -9 "$p" 2>/dev/null; done
rm -f logs/guard.pid
for p in $(cat logs/harness.pid 2>/dev/null) $(hp); do kill "$p" 2>/dev/null && KILLED=1; done
rm -f logs/harness.pid
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do sleep 0.2; [ -z "$(hp)" ] && break; done
[ -n "$(hp)" ] && pkill -9 -f 'python3 .*harness\.py' 2>/dev/null
if [ "$KILLED" = "1" ]; then echo "stopped"; else echo "(本来就没在跑)"; fi
