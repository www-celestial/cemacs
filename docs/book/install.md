# Install

Cemacs needs three things: Cesia, the two C libraries that draw its window, and its own code. It has no build step: Cesia
runs its source as it is.

## What runs it

Cemacs is tried on Linux: on Arch Linux under Wayland by hand, and on Ubuntu 22.04 by its CI, with SDL's dummy driver,
which draws into memory instead of on a screen. Nothing in its code is specific to Linux, but no other system is tried:
macOS may work with the libraries of Homebrew, and Windows has no `bash` for `bin/cemacs`.

## Cesia

Cemacs is a Cesia program, so Cesia comes first: its book says how to install it, at
https://www-celestial.github.io/cesia-lang/install.html. `cesia` must be on your `PATH`, since Cemacs runs it to check your
code (`cesia check`), and to run your programs (`cesia run` and `cesia do`). `git`, 2.31 or later, on the `PATH` gives the list of a
project's files, `C-x p f`; without it, that list says that git can't run, and the rest works. The folder manager runs
`gzip`, `tar`, `zip`, `unzip` and `git` for `Z`, `c` and `=`, when they are on the `PATH`: see
[Running programs](files.md#running-programs).

The `cesia` line of Cemacs's `cesia.toml` names the oldest Cesia it needs:

```toml
[project]
name = "cemacs"
cesia = "1.3"
src = ["core", "src", "user"]
native = ["SDL3", "SDL3_ttf"]
```

An older Cesia stops at once, with `This project needs Cesia 1.3 or later, and this is ...: run cesia upgrade.` `cesia
version` tells which one you have.

## SDL3 and SDL3_ttf

The window of Cemacs is drawn by two C libraries: [SDL3](https://www.libsdl.org/), which opens the window, reads the keys
and the mouse and draws rectangles, and [SDL3_ttf](https://github.com/libsdl-org/SDL_ttf), which draws text from TrueType
fonts. A C library here is a shared object, a file such as `libSDL3.so.0` that a program loads while it runs; Cesia loads it
through [std/c](https://www-celestial.github.io/cesia-lang/c.html), its way of calling C, and Cemacs then calls its
functions. Cesia doesn't bring these two, so install them with the package manager of your system:

```bash
sudo pacman -S sdl3 sdl3_ttf     # Arch Linux
brew install sdl3 sdl3_ttf       # macOS, untried
```

SDL must be 3.2 or later: an older one opens nothing and Cemacs says `This program needs SDL 3.2 or later.`

On a system whose packages don't have them yet, `tools/sdl-libs.sh` builds both from their sources, SDL 3.2.24 and SDL3_ttf
3.2.2 with FreeType and HarfBuzz inside, into a folder. It needs `curl`, `git`, `cmake` and a C compiler, and on Linux the
development files of X11 and Wayland, the two display systems; the CI of Cemacs installs these on Ubuntu with:

```bash
sudo apt-get install -y cmake libx11-dev libxext-dev libxrandr-dev libxcursor-dev libxi-dev libxss-dev \
  libxkbcommon-dev libwayland-dev wayland-protocols libegl1-mesa-dev libgl1-mesa-dev libdrm-dev libgbm-dev
```

Then build them, and tell the system where they are with `LD_LIBRARY_PATH`, the list of folders where Linux looks for
shared objects before its own:

```bash
tools/sdl-libs.sh ~/.sdl
export LD_LIBRARY_PATH=~/.sdl/lib
```

The licenses of both libraries are copied into `~/.sdl/lib/licenses/`.

## The fonts

Cemacs brings its three fonts in `fonts/`, so nothing is to install: Adwaita Sans for the mode line and the messages, Noto
Sans Medium for titles, and JetBrains Mono for the code, a monospaced font, one where every character has the same width, so
that columns line up. All three are under the SIL Open Font License 1.1, whose texts are beside them. The window reads them
from the folder of Cemacs when it opens, at the size of [emacs.FontSize].

## The code

Cemacs is a Cesia project with a repository of its own. Clone its release v0.1.0 anywhere:

```bash
git clone --branch v0.1.0 https://github.com/www-celestial/cemacs
cd cemacs
```

A release of Cemacs is a tag, such as `v0.1.0`, with its notes, which `tools/release.sh` prepares: there is no binary to
download, since Cesia runs the code of the tag as it is, on the Cesia that its `cesia.toml` names. Versions below v1.0.0 are
experimental: the keys and the API of your folder may still change with what real use teaches. A later release is
`git fetch --tags` then `git checkout v0.2.0`. `main`, which a clone without `--branch` takes and `git pull` brings, is
the newest code: it may need a Cesia not yet released, as its `cesia.toml` says.

## Your folder, user/

The first time Cemacs starts, through `bin/cemacs` or `cesia do dev`, it makes the folder `user/` from the template
`tools/user-template/`: your config, `user/config/config.ce`, where your settings, your keys and your apps come in, as
[Changing Cemacs](customising.md#your-folder-user) tells. It never writes to `user/` again, and copies nothing when it is
there. `.gitignore` holds `/user/`, so git leaves the folder out: `git pull` brings the new code of Cemacs without touching
your changes, and `git status` doesn't show them.

To keep their history, or to have them on another machine, make `user/` a git repository of its own:

```bash
cd user
git init
git add .
git commit -m "My changes to Cemacs"
```

On another machine, clone Cemacs, then your repository as `user/`, before Cemacs first starts:

```bash
git clone https://github.com/www-celestial/cemacs
cd cemacs
git clone YOUR-REPOSITORY user
```

Since a `user/` that is there is never touched, Cemacs starts on yours. `cesia.toml` names `user` among the folders of the
code, and Cesia stops when one of them is missing: until the first start, or `tools/user.sh`, which makes it alone, `cesia
test`, `cesia check` and `cesia doc` in the folder of Cemacs say `cesia.toml:4:1: The source folder "user" doesn't exist.`

## Starting it

`bin/cemacs` opens the files it is given, or with none its [start screen](first-steps.md#the-start-screen), where a key
goes to a recent file, a folder, a project or `*scratch*`, a buffer where Cesia runs at once:

```bash
bin/cemacs notes.ce
```

Options come before the files: `bin/cemacs --app sim.ce` opens a file of cells as a small app, its code hidden and its
cells run, as [Cells](cells.md#the-view-of-an-app) tells. A word that starts with `--` before the first file is an
option, and `--` ends them, so `bin/cemacs -- --app` opens a file named `--app`; an option that no app takes stops Cemacs
before its window opens, with `cemacs: unknown option --x (known: --app)` on the standard error and the exit code 2.

It is a small `bash` script. It keeps the instant it started, from Bash's `EPOCHREALTIME`, which starts no process, finds the
folder of Cemacs from its own place, even through a symbolic link, makes `user/` with `tools/user.sh` if it is missing, and
runs:

```bash
cesia run --allow read,write,exec=cesia,exec=git,env=HOME,env=PWD,env=SHELL,env=XDG_DATA_HOME,ffi=SDL3,ffi=SDL3_ttf --allow "exec=$(readlink -f "$(command -v cesia)")" \
  "$home/src/cemacs.ce" "$home" ${started:+"--started=$started"} "$@"
```

`--started=` gives that instant to Cemacs, which the [start screen](first-steps.md#the-start-screen) uses to tell what the
whole start took; a Bash older than 5.0, which has no `EPOCHREALTIME`, gives none, and the start screen then shows no time.

The test of `user/` is one of the shell itself, `[ -e "$home/user" ]`, which starts no process: only the first start runs
`tools/user.sh`, which copies the template beside `user/` and then renames it, so that a copy cut short leaves no half
folder.

A Cesia program has no permission until it is given one: the `--allow` list names each, as Cesia's chapter on
[permissions](https://www-celestial.github.io/cesia-lang/permissions.html) explains. Cemacs asks for these:

| Permission | Why Cemacs needs it |
|---|---|
| `read`, `write` | to open and save any file you choose, and to list folders |
| `exec=cesia` | to run `cesia check` on your code, `cesia run --allow read tools/lookup.ce` for the [names](names.md), and `cesia run` or `cesia do` on your programs |
| `exec=git` | to list the files of a project, `git ls-files`, for `C-x p f`, to search them, `git grep`, for `C-x p g`, and for [Git](git.md), `C-x g`: no other program |
| `exec=` the real path of `cesia` | to start the session of a file of [cells](cells.md) with the same `cesia` that runs Cemacs |
| `env=HOME` | `~/` in the folder manager, and the trash |
| `env=PWD` | the folder you started in: a relative path, and the `cesia.toml` whose task runs a file |
| `env=SHELL` | the shell that [the shell buffer](shell.md), `C-c o t`, starts: Cemacs never runs it itself |
| `env=XDG_DATA_HOME` | the place of the trash, as the freedesktop.org specification says |
| `ffi=SDL3`, `ffi=SDL3_ttf` | to load the two libraries of the window |

Link the script into a folder of your `PATH` to start Cemacs from anywhere:

```bash
ln -s "$PWD/bin/cemacs" ~/.local/bin/cemacs
```

A relative path you give it is read from the folder you are in, not from the folder of Cemacs.

### From its folder, with reload

`cesia do dev`, from the folder of Cemacs, runs the task `dev` of its `cesia.toml`: the same program and permissions, under
`--watch`, so that a change of Cemacs's code, or of `user/`, reloads in the window that runs. It opens the start screen, and
reads its fonts from `./fonts`, so it must start from that folder. See
[Changing Cemacs](customising.md#reloading-cemacs-while-it-runs).

```toml
[tasks.dev]
run = ["tools/dev.sh"]
```

`tools/dev.sh` makes `user/` if it is missing, as `bin/cemacs` does, then shows the command it runs, and runs it, with the
folder `.` and the instant it started, as `bin/cemacs` gives them:

```bash
cesia run --allow ffi=SDL3,ffi=SDL3_ttf,read,write,exec=cesia,exec=git,env=HOME,env=PWD,env=SHELL,env=XDG_DATA_HOME --allow "exec=$(readlink -f "$(command -v cesia)")" --watch src/cemacs.ce . ${started:+"--started=$started"}
```

The task is a script and not the program itself, since Cesia reads the folders of the code before it runs a program, and
stops when `user/` is missing; `cesia do` runs a script without reading them.

## Checking the install

`cesia do test` runs the whole suite of Cemacs, `tests/run.sh`: the tests of every package of Cemacs, in `core/` and `src/`,
on both paths of Cesia, with and without its versions of a function by type, then the tests that open real files, run real
programs and open real windows. It makes `user/` first if it is missing, and never tests it: `cesia test user` runs the
tests of your own apps. With SDL's dummy driver no window shows:

```bash
SDL_VIDEODRIVER=dummy cesia do test
```

It stops at the first failure and names it. One of its tests, `tests/color-std.ce`, colours every package of Cesia's
standard library, whose sources the binary of Cesia carries, so the suite needs nothing beside Cemacs and an installed Cesia.
`tests/start-check.sh` alone checks only that Cemacs starts, both through `bin/cemacs` and through `cesia do dev`, and, in a
new copy of Cemacs, that both make `user/` from the template when it is missing and leave it as it is after, that the
template changes nothing, and that `Start` runs once, after the files given opened.

If Cemacs doesn't start, [Troubleshooting](troubleshooting.md#at-start) lists what it prints and what to do.
