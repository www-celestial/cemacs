#!/usr/bin/env bash
# The task dev of cesia.toml: Cemacs from its folder under --watch, so that a change of its code, or of user/, loads into the window that runs. It makes
# user/ first when it is missing, as bin/cemacs does, then shows the command it runs and runs it, with the permissions of bin/cemacs, the home . and the
# instant it started, as bin/cemacs gives them.
started="${EPOCHREALTIME-}"
set -eu
[ -e user ] || tools/user.sh
command=(cesia run --allow ffi=SDL3,ffi=SDL3_ttf,read,write,exec=cesia,exec=git,env=HOME,env=PWD,env=SHELL,env=XDG_DATA_HOME --allow "exec=$(readlink -f "$(command -v cesia)")" --watch src/cemacs.ce . ${started:+"--started=$started"})
echo "> ${command[*]}"
exec "${command[@]}"
