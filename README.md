# Cemacs

Cemacs is a text editor for [Cesia](https://github.com/www-celestial/cesia-lang), written in Cesia, with the keys of
Emacs. A band shows what each key can lead to, errors show in the lines as you type, programs run and stop at their
breakpoints inside the window, and you change Cemacs itself, in Cesia, while it runs.

**Documentation: https://www-celestial.github.io/cemacs/** (start with
[First steps](https://www-celestial.github.io/cemacs/first-steps.html)). The same pages are in [docs/book/](docs/book/).

## Install

Cemacs is tried on Linux. It needs [Cesia](https://www-celestial.github.io/cesia-lang/install.html) 1.3 on your `PATH`,
and SDL3 and SDL3_ttf, 3.2 or later, the two C libraries that draw its window (`sudo pacman -S sdl3 sdl3_ttf` on Arch
Linux; on a system without these packages, `tools/sdl-libs.sh ~/.sdl` builds both from their sources). Then get its code:

```bash
git clone --branch v0.1.0 https://github.com/www-celestial/cemacs
```

There is no build step: Cesia runs the code as it is, and its fonts come with it. The
[install chapter](https://www-celestial.github.io/cemacs/install.html) gives the details: versions, other systems, the
permissions Cemacs runs with.

## A first file

Open a new file:

```bash
cemacs/bin/cemacs hello.ce
```

Type these two lines, with Enter between them:

```cesia
use std/io
io.Print("Hello, Cemacs")
```

`C-x C-s` saves the file (hold Control and press `x`, then `s`), and `C-c c r` runs it: the output opens under the code,
with the command that ran and `Hello, Cemacs`. You don't need to learn the keys first: press `C-c` and wait half a
second, and the band of hints shows each group of keys, `c` for code, `f` for files, `q` to quit.

![Cemacs on main.ce after a run: the code with its line numbers, the mode line with main.ce, 1:0 and Cesia, the output ended with code 0 and the three lines the program printed, and the prompt line that says Running and the path of the file.](docs/book/images/first-steps-window.png)

## How it fits

Cemacs is one piece of a small family that works together. [Cesia](https://www-celestial.github.io/cesia-lang/) is the
language it edits and is written in. [Cepheus](https://www-celestial.github.io/cepheus/) is the database,
[Centauri](https://www-celestial.github.io/centauri/) the web framework and [Ceres](https://www-celestial.github.io/ceres/)
the user interface, all written in Cesia, so Cemacs checks, runs and debugs their code as any other; and
[Ceti](https://www-celestial.github.io/ceti/) tests the web apps they make in Firefox.

## Learn more

- [First steps](docs/book/first-steps.md): in ten minutes, from nothing to editing, running and debugging a file.
- [Editing](docs/book/editing.md), [files and buffers](docs/book/files.md), [search](docs/book/search.md) and
  [every key](docs/book/keys.md).
- [Running and debugging](docs/book/running.md), [errors in the lines](docs/book/check.md), [names](docs/book/names.md)
  and [Git](docs/book/git.md).
- [Changing Cemacs](docs/book/customising.md) and [recipes](docs/book/recipes.md): the first start makes `user/`, the
  folder of your changes, which `git pull` never touches; your settings, keys and commands go there, and reload while
  Cemacs runs.
- [Troubleshooting](docs/book/troubleshooting.md), when something doesn't work.

## License

MIT, see [LICENSE](https://github.com/www-celestial/cemacs/blob/main/LICENSE). The fonts are under the SIL Open Font
License 1.1, whose texts are beside them in `fonts/`.
