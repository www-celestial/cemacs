#!/bin/sh
# Kills a writer of auto-saves with SIGKILL at 20 moments, as a crash would, and checks each time that the auto-save is one of its two texts, whole:
# autosave.Write leaves the old auto-save or the new one, never a part. Run it from the root of cemacs: sh tests/autosave-kill.sh. It prints ok.
set -eu
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
cesia=$(readlink -f "$(command -v cesia)")
target="$dir/saves/#!a.ce#"
for i in $(seq 1 20); do
  "$cesia" run --allow read,write tests/autosave-writer.ce "$target" &
  pid=$!
  sleep "$(( 1 + i % 2 )).$(( (i * 37) % 10 ))"
  kill -9 "$pid"
  wait "$pid" 2>/dev/null || true
  if [ ! -f "$target" ]; then
    echo "FAILED: no auto-save after the kill $i"; exit 1
  fi
  size=$(wc -c < "$target")
  case "$(head -c 1 "$target"):$size" in
    a:2000000) other=$(tr -d 'a\n' < "$target" | wc -c) ;;
    b:3000000) other=$(tr -d 'b\n' < "$target" | wc -c) ;;
    *) echo "FAILED: the auto-save after the kill $i is not whole: $size bytes"; exit 1 ;;
  esac
  if [ "$other" -ne 0 ]; then
    echo "FAILED: the auto-save after the kill $i mixes the two texts"; exit 1
  fi
done
left=$(find "$dir/saves" -name '.#cemacs-*' | wc -l)
echo "ok ($left new files left by the kills, which a sweep takes once an hour old)"
