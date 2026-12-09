# References

The works, standards and programs that Cemacs follows, each with what it took from them. Every entry was checked against its
source; a work that Cemacs doesn't follow is not here, except under the last heading, where the tools it is compared with
are.

## Editors

- Richard M. Stallman. *EMACS: The Extensible, Customizable Self-Documenting Display Editor.* Proceedings of the ACM
  SIGPLAN SIGOA Symposium on Text Manipulation, 1981; also MIT AI Lab Memo 519a, March 1981.
  [doi:10.1145/800209.806466](https://doi.org/10.1145/800209.806466),
  [the memo at MIT](https://dspace.mit.edu/handle/1721.1/5736).
  What Cemacs took: an editor written and changed in its own language, whose commands are functions that any key can name,
  and that documents itself: the band of hints and the `?` lists come from the comments of the code.
- Free Software Foundation. *GNU Emacs Manual.* https://www.gnu.org/software/emacs/manual/.
  What Cemacs took: the keys, from `C-f` to `C-x C-s` and `M-g n`, and the words: buffer, mark, region, mode line, prefix
  key, kill, yank.
- Free Software Foundation. *GNU Emacs Lisp Reference Manual*, section *The Buffer Gap*.
  https://www.gnu.org/software/emacs/manual/html_node/elisp/Buffer-Gap.html.
  What Cemacs took: nothing; it is the source of what [Under the hood](internals.md#why-a-rope) says of the gap buffer of
  Emacs, to which Cemacs prefers a rope.
- GNU Emacs 31.1, `lisp/jit-lock.el`, the documentation of `jit-lock-mode` and of `jit-lock-stealth-time`, and
  `lisp/emacs-lisp/syntax.el`, the documentation of `syntax-ppss-max-span`, read in the installed Emacs.
  What Cemacs took: colouring what the screen shows on demand, then from the true context of the lines above after a pause,
  for a far place; and a cache of parser states kept sparse, its entries at least 20,000 characters apart, which Cemacs
  follows with its states in chunks of 1,024 lines. See [Under the hood](internals.md#the-colours).
- GNU Emacs 31.1, the documentation of `tab-always-indent`, `indent-for-tab-command`, `electric-indent-mode` and
  `electric-indent-chars`, read in the installed Emacs.
  What Cemacs took: in a file of Cesia, a Tab that only indents, as with `tab-always-indent` set to `t`, its default, and a
  line indented again at Enter and at the words that change its place. See [Editing](editing.md#indentation-in-a-file-of-cesia).
- *Cesia's formatter*, `src/tools/fmt.ce` of Cesia, run as `cesia fmt`.
  What Cemacs took: its rule of indent and its reading of a line, which Cemacs applies from an anchor instead of the start of
  the file. See [Under the hood](internals.md#the-indent).
- Henrik Lissner and contributors. *Doom Emacs*, a configuration framework for GNU Emacs.
  https://github.com/doomemacs/doomemacs.
  What Cemacs took: the keys gathered in groups under one leader key, each group named by its first letter, `C-c f` for the
  files, with the band of hints after a pause.
- Justin Burkett. *which-key*, part of GNU Emacs since version 30.1.
  What Cemacs took: the band that shows, after a pause on a prefix key, the keys that can follow it.

## Data structures

- Hans-J. Boehm, Russ Atkinson and Michael Plass. *Ropes: an Alternative to Strings.* Software: Practice and Experience
  25(12):1315–1330, December 1995. [doi:10.1002/spe.4380251203](https://doi.org/10.1002/spe.4380251203).
  What Cemacs took: the rope, a text held as a tree of flat pieces that edits share and never change; two short pieces
  joined make one; an edit copies only the nodes along its path. See [Under the hood](internals.md#the-rope).
- G. M. Adelson-Velsky and E. M. Landis. *An algorithm for the organization of information.* Doklady Akademii Nauk SSSR
  146(2):263–266, 1962; in English, Soviet Mathematics Doklady 3:1259–1263, 1962.
  [The paper at Math-Net.Ru](https://www.mathnet.ru/eng/dan26964).
  What Cemacs took: the balance of its rope, where the heights of the two sides of a node differ by at most one, kept by
  rotations.
- Charles Crowley. *Data Structures for Text Sequences.* University of New Mexico, Computer Science Department, June 10,
  1998. https://www.cs.unm.edu/~crowley/papers/sds.pdf.
  What Cemacs took: the piece table, a text held as pieces that view the file read, which is never copied nor changed, and
  the texts of the edits; Crowley compares six structures in one model and an editing simulator, and finds it the best. The
  leaves of Cemacs's rope are such views: see [Under the hood](internals.md#the-rope).
- Peng Lyu. *Text Buffer Reimplementation.* Visual Studio Code blog, March 23, 2018.
  https://code.visualstudio.com/blogs/2018/03/23/text-buffer-reimplementation.
  What Cemacs took: pieces in a balanced tree whose nodes count the bytes and the line breaks under them, and a file kept as
  the texts it was read in, without joining them; VS Code's array of line objects had taken about 600 MB for a file of
  35 MB.
- *Html.lazy*, in *An Introduction to Elm*, the chapter on optimization. https://guide.elm-lang.org/optimization/lazy.html.
  What Cemacs took: skipping the making of a part of the view whose arguments are the same as at the frame before; Elm
  compares them by reference, Cemacs the text, the width and the state of a line by value. See
  [Under the hood](internals.md#the-frame).
- The Elm Architecture, in *An Introduction to Elm*. https://guide.elm-lang.org/architecture/.
  What Cemacs took: the name of its shape, a state, an update from an event and a view. See
  [Under the hood](internals.md#the-state-the-update-and-the-view).

## Standards

- F. Yergeau. *UTF-8, a transformation format of ISO 10646.* RFC 3629, STD 63, IETF, November 2003.
  https://www.rfc-editor.org/rfc/rfc3629.
  What Cemacs took: what valid UTF-8 is, which [files.IsText] checks: no overlong form, no surrogate, nothing above
  U+10FFFF; and the bytes that continue a character, `10xxxxxx`, by which the colours cut a line into characters without
  splitting it. See [Under the hood](internals.md#the-colours).
- The Open Group. *The Open Group Base Specifications Issue 8*, IEEE Std 1003.1-2024 (POSIX), `rename`.
  https://pubs.opengroup.org/onlinepubs/9799919799/functions/rename.html.
  What Cemacs took: the guarantee that a rename over an existing name keeps the name leading to the old file or the new one
  at every instant, on which its safe save rests. See [Files and buffers](files.md#never-losing-the-text).
- Mikhail Ramendik, David Faure, Alexander Larsson and Ryan Lortie. *Trash Specification*, version 1.0, freedesktop.org,
  2014-01-02. https://specifications.freedesktop.org/trash/latest/.
  What Cemacs took: the trash in the home, its `files/` and `info/` folders, the `.trashinfo` file written first, the
  percent-encoded path, and the date on the local clock. Where Cemacs differs is in [Files and buffers](files.md#the-trash).
- *XDG Base Directory Specification*, version 0.8, freedesktop.org, 2021-05-08.
  https://specifications.freedesktop.org/basedir/latest/.
  What Cemacs took: `$XDG_DATA_HOME`, and `$HOME/.local/share` when it isn't set, for the place of the trash.

## Libraries and fonts

- *SDL3*, Simple DirectMedia Layer, version 3.2 or later. https://www.libsdl.org/. The window, the keyboard, the mouse and
  the drawing.
- *SDL3_ttf*. https://github.com/libsdl-org/SDL_ttf. The text, from TrueType fonts.
- SIL International. *SIL Open Font License*, version 1.1. https://openfontlicense.org/. The license of the three fonts in
  `fonts/`: JetBrains Mono, Adwaita Sans and Noto Sans.
- *The Cesia book.* https://www-celestial.github.io/cesia-lang/. The language Cemacs is written in, and the `cesia check`,
  `cesia run --debugger`, `cesia do` and `--watch` that Cemacs uses.

