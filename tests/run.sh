#!/usr/bin/env bash
# The whole suite, from the root of cemacs. It stops at the first failure.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."

# Cemacs keeps the text of *scratch* in the folder of the person's data: the suite, which starts Cemacs, keeps it in a new folder of its own, never
# in the person's.
XDG_DATA_HOME="$(mktemp -d)"
export XDG_DATA_HOME
trap 'rm -rf "$XDG_DATA_HOME"' EXIT

# cesia.toml names user/ among the folders of the code, and Cesia stops when one is missing: a clone where Cemacs never started gets it first, from the
# template. The suite tests Cemacs only, core/ and src/; user/ is the person's, which cesia test user tests.
tools/user.sh
cesia test core
cesia test src
cesia test core --no-spec
cesia test src --no-spec
cesia run tests/color-std.ce
# Tab and Enter give each line of Cemacs and of the std of Cesia the indent that cesia fmt gives it: the folders of Cemacs, without user/.
tools/indent-corpus.sh --std bench core src tests tools
# src/ui needs no permission and no window: it uses only the packages of std/ that touch nothing outside.
! grep "^use " src/ui/ui.ce | grep -qvE "^use std/(list|math|value|text|dict)$"
[ "$(cesia run tests/ui-pure.ce; echo "exit $?")" = "$(cat tests/ui-pure.expected)" ]
# The template that Changing Cemacs shows is the one that user/ is made from.
[ "$(sed -n '/^(\*\* Your changes to Cemacs/,/^```$/p' docs/book/customising.md | sed '$d')" = "$(cat tools/user-template/config/config.ce)" ]
tests/sdl/run.sh
timeout -s KILL 60 cesia run --allow read,write,exec=cesia,exec=mkfifo,exec=truncate,exec=unshare tests/files-check.ce
timeout -s KILL 60 cesia run tests/long-line-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=mkfifo,exec=truncate tests/commands-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=cesia tests/check-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=cesia,exec=mktemp,exec=rm,env=PWD tests/run-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=mktemp,exec=rm,env=PWD --allow "exec=$(readlink -f "$(command -v cesia)")" tests/cells-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=mktemp,exec=rm,env=PWD --allow "exec=$(readlink -f "$(command -v cesia)")" tests/repl-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=mktemp,exec=rm --allow "exec=$(readlink -f "$(command -v cesia)")" tests/scratch-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=mktemp,exec=rm,env=HOME,env=XDG_DATA_HOME tests/dashboard-check.ce
timeout -s KILL 120 cesia run --allow read,write,exec=mktemp,exec=cesia --allow "exec=$(readlink -f "$(command -v cesia)")" tests/autosave-check.ce
timeout -s KILL 120 sh tests/autosave-kill.sh
timeout -s KILL 60 cesia run --allow read,write,exec=mktemp,exec=rm,env=PWD --allow "exec=$(readlink -f "$(command -v cesia)")" tests/sliders-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=mktemp,exec=rm,env=PWD --allow "exec=$(readlink -f "$(command -v cesia)")" tests/inputs-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=mktemp,exec=rm,env=PWD --allow "exec=$(readlink -f "$(command -v cesia)")" tests/anim-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=mktemp,exec=rm,env=PWD --allow "exec=$(readlink -f "$(command -v cesia)")" tests/rotate-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=mktemp,exec=rm,env=PWD --allow "exec=$(readlink -f "$(command -v cesia)")" tests/tables-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=mktemp,exec=rm,env=PWD --allow "exec=$(readlink -f "$(command -v cesia)")" tests/app-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=mktemp,exec=rm,exec=rmdir,env=PWD --allow "exec=$(readlink -f "$(command -v cesia)")" tests/graphs-check.ce
timeout -s KILL 60 cesia run --allow read,write,exec=git,env=PWD tests/project-check.ce
timeout -s KILL 90 cesia run --allow read,write,exec=cesia,exec=git,env=HOME,env=PWD,env=SHELL tests/git-config-check.ce
# C-c c r in a project of its own, made in a new folder, where cesia do finds its cesia.toml.
root="$PWD"
project=$(mktemp -d)
(cd "$project" && timeout -s KILL 60 cesia run --allow read,write,exec=cesia,env=PWD "$root/tests/task-check.ce")
rm -rf "$project"
# The keys of src/ide in a project and a Git repository of their own, made in a new folder, where its programs run and cesia test names the failures from
# the folder Cemacs started in.
project=$(mktemp -d)
(cd "$project" && SHELL=/bin/sh timeout -s KILL 180 cesia run --allow read,write,exec=cesia,exec=git,env=PWD,env=SHELL "$root/tests/ide-check.ce" "$root")
rm -rf "$project"
# The index of the names of Tab, made by tools/index.ce in a project of its own, in a new folder, its cache in the .cache of a new HOME.
project=$(mktemp -d)
home=$(mktemp -d)
(cd "$project" && HOME="$home" timeout -s KILL 180 cesia run --allow read,write,exec=cesia,env=PWD,env=HOME "$root/tests/imports-check.ce" "$root")
rm -rf "$project" "$home"
trash=$(mktemp -d)
XDG_DATA_HOME="$trash" timeout -s KILL 60 cesia run --allow read,write,exec=cesia,exec=mkfifo,env=HOME,env=PWD,env=SHELL,env=XDG_DATA_HOME tests/folders-check.ce
rm -rf "$trash"
SDL_VIDEODRIVER=dummy timeout -s KILL 60 cesia run --allow read,write,exec=cesia,ffi=SDL3,ffi=SDL3_ttf tests/window-check.ce
# tools/shots.ce, which makes the pictures of the book: one tiny shot comes out as a PNG of its size. A buffer of Cesia that it changes may be checked
# by cesia check.
SDL_VIDEODRIVER=dummy timeout -s KILL 60 cesia run --allow ffi=SDL3,ffi=SDL3_ttf,read,write,exec=cesia,exec=mktemp,exec=rm,env=HOME,env=XDG_DATA_HOME tests/shots-check.ce
tests/start-check.sh
tests/reload-check.sh
