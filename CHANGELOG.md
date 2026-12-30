# Changelog

## Unreleased

### Editing

- A start screen, `*start*`, when Cemacs starts with no file, as Doom Emacs's dashboard: CEMACS in letters of blocks drawn
  for it, a menu of where to go, each line with its letter, a hint and the key that does the same anywhere, the five files
  opened last, and the time from `bin/cemacs` to the first frame, measured at that start, with the version of Cesia. A
  letter, Enter or a click runs a line; it is text only, centred again when the window changes size. `C-c o s` shows it
  again, `C-c f r` lists the recent files and `C-x p p` the recent projects, their Git repositories, both kept in
  `recent.txt` beside `*scratch*`, written once Cemacs rests and when it ends; `StartShows` chooses the start screen,
  `*scratch*` as before, or an empty buffer.
- `*scratch*` is behind the start screen when Cemacs starts with no file, `s` there, and in the list of buffers as before.
- `M-x` lists every command by its name, those of the keys and those of the config's `Commands`, which have none, each
  with its keys and the first line of its documentation; typing filters the names by fzy's score, Enter runs the one under
  the cursor in the buffer it came from, and the commands it ran come first the next time.
- A search by a pattern of `std/regex`, `C-M-s` and `C-M-r` as Emacs's `isearch-forward-regexp`, or `C-c s x`; `M-r` turns a
  search by words into one by a pattern and back. `^` and `$` hold at each line, case folds while the pattern has no capital,
  a pattern not finished yet says why after it, as `[a parenthesis isn't closed]`, and backward the match that starts last
  before the cursor is found, as Vim's `?` finds it. The text of the rope is searched where it is, with no copy.
- Auto-save, as Emacs's `auto-save-mode`: the text of a file changed is written after 5 seconds with no key, never
  between two keys, to `#!path!of!file#` in a folder of the person's alone, through a new file renamed over the old, so that a crash
  or a power cut loses only the last seconds; a save, an undo back to the file's text and a close whose changes are lost
  remove it. Opening a file with a newer auto-save says so, and `M-x RecoverThisFile` takes it back in one step of undo.
- `M-%` and `C-M-%`, Emacs's `query-replace` and `query-replace-regexp`, or `C-c s q` and `C-c s Q`: from the cursor, or in
  the selection, each place is shown and `y`, `n`, `!`, `.`, `,`, `^`, `u`, `U`, `q` or `?` says what to do; the new text
  takes the case of what it replaces, as in Emacs, `$1` names a group of the pattern, each replace is a step of undo and `!`
  one step of all, made as one edit of the rope.

### Speed

- A frame is drawn only when it differs from the screen, and the editor sleeps until the tick a wait needs: a still Cemacs
  uses far less of the processor. `*scratch*` is checked only once it changes.
- The code of the start screen loads only when it shows: a start with a file reads none of it.

### Fixes

- Each hook of the config is read on its own, `Idle`, `Saved`, `Moving` and `Wake`, and one that a config lacks does
  nothing: a config with an `Idle` and a `Wake` but no `Saved` or `Moving`, as *scratch*'s hooks over `emacs.Config` made
  one, had none of them run.
- A search selects the place it found at each key without reading every line of the screen: 37 keys of a search in a file
  of 1,700 lines took 0.4 to 1.0 s of frames, up to 0.4 s for one key, and take 36 to 44 ms again.
- A `CheckDelay` set in `user/` counts: the check and the signature of a call waited for the half second of the default,
  as their hooks read the setting from the config before the changes of `user/`. An app reads a setting at the time it
  needs it with `commands.Setting`, which `DeleteToTrash` uses too.

### The book

- The chapter First steps shows the start screen in both themes, in English and in French, with words for those who can't see it.

### Cesia in the editor

- Tab offers the names of the packages, ranked: the names the file has (its imports, its own package), the words of the
  buffers, the names of the packages it uses, then of the project's other packages, `deps/` and std/, then the keywords;
  each name of a package comes with its package and the first line of its documentation. Taking one imports it, as
  Cesia's `use PATH {Name}`: into the braces of its use, in their order, or a use written for it, in one step of undo; a
  name the file has already from another package comes as `ReportTable`, imported with `as`. The index is made in the
  background, at the first pause, by `tools/index.ce`, its part of std/ and `deps/` kept in `~/.cache/cemacs` under a
  fingerprint of Cesia and `cesia.lock`, and a file of the project saved is read again alone; without the index Tab
  costs what it cost before, and with it, offering up to twice as many words, from 0.13 ms less to 0.05 ms more.
  `C-c c u` takes out of the braces the imports that `cesia check` says are never read.

### Changing Cemacs

- An app may load at its first use rather than at each start: `keys.Later` binds a key to a command by its full name, which
  the hints, `C-h k` and `M-x` read from the source, and loads its package when the key comes; `commands.LaterHooks` keeps the
  hooks of the config until the app's `needs` holds, then gives the app's own, and its `wakes` asks meanwhile for the tick
  it is due at. Changing Cemacs shows both.

## 0.1.0 (2026-12-10)

The first release: `git clone --branch v0.1.0 https://github.com/www-celestial/cemacs`. Cemacs needs Cesia 1.3. Versions
below v1.0.0 are experimental: the keys and the API of your folder may still change with what real use teaches.

Cemacs is a text editor for Cesia, written in Cesia, with the keys of Emacs and the colours of Cesia's code. A band shows
what a key can lead to, so no key has to be learnt before the start.

- Errors show in the lines as you type, each with its code; `C-c c a` makes the fix it offers.
- `*scratch*` runs Cesia at once, and a file cut by `(* %% Title *)` runs as a notebook.
- Programs run and stop at their breakpoints inside the window.
- Your own `user/` folder changes Cemacs, in Cesia.

### Editing

- The keys of Emacs, and groups of keys under `C-c`, as in Doom Emacs: `C-c f` files, `C-c s` search, `C-c c` code, `C-c t`
  tests, `C-c g` Git, `C-c e` cells; a band of hints shows what can follow a key, and `?` after a first key lists its pairs.
- Buffers and panes, a buffer list, and a manager of folders on `C-x d`, with the trash.
- The manager of folders takes the keys of Emacs's Dired: letters are commands, `m` marks and `d` flags, `C` copies a tree
  whole and `R` moves it across disks too, `D` and `x` delete, to the trash or for good as `DeleteToTrash` says, `S`, `Y`
  and `H` link, `M` and `T` give a mode and a time, `!` and `&` run the shell on the files, `Z` and `c` compress, `=` shows a
  diff, `A` and `Q` search and replace, `C-x C-q` edits the names as a text, a copy goes first to the folder of the other
  pane; `/` filters as letters did, and each program runs with the permission to run it alone.
- In the manager of folders, `backspace` goes to the folder above again, as it did before the keys of Dired, a row marked or
  not, and the line under the panes says how to leave: `backspace: folder above, q: close, ?: keys`.
- Incremental search, `C-s` and `C-r` as in Emacs; a list's filter matches its words apart, in any order, ranked by fzy's
  score as Vim and Neovim do; `C-x p f` lists the files of the project's Git repository and `C-x p g` searches its lines.
- In a file of Cesia, Enter, or `C-j` as in Emacs, starts the new line where `cesia fmt` puts it, Tab puts a line at its place or completes the
  word from the words around, the other buffers and the names of Cesia; a file is saved as `cesia fmt` writes it, in one
  step of undo; `C-c i` writes the forms of Cesia, a function, a struct, a loop, a match, a test and a cell. A do block
  after the `)` of a call opens a block for Enter and Tab, and so does `annotation S on [targets]`; the guards `return x if
  c` and `break if c`, and the `if` of `a if c else b`, open none, as `cesia fmt` reads them.
- The prompt keeps the answers to each question, which `M-p` and `M-n` bring back; Tab completes a file's name in Find
  file and Save as.
- The screen keeps 3 rows between the cursor and its top or its bottom, as `scroll-margin` in Emacs, `ScrollMargin` in the
  config; the wheel takes the cursor along, so that it stays on the screen, and a click leaves the screen where it is.
- The screen moves a row at a time through the graphs of the cells, by the keys and by the wheel, a graph cut at the top
  showing its lower part, instead of showing or hiding a whole graph at once.

### Cesia in the editor

- `*scratch*`, a buffer where Cesia runs at once with no file: the first one when Cemacs starts with no file, in the list of
  buffers otherwise. A header with the day and the version of Cesia, then the line of the day, one of 62 examples of the
  standard library, a new one each day, with its `use` lines. Its text is kept by itself in the folder of the person's
  data, `~/.local/share/cemacs/scratch.ce`, through a new file renamed over the old, and comes back at the next start;
  nothing asks to save it, and `C-x C-s` saves it as a file of its own. The start reads that one file and starts nothing.
- `C-c e r` runs the line of the cursor, the block it opens or the selection of any buffer of Cesia, a file of cells or not
  or `*scratch*`, in the session of that buffer, as if typed in `*repl*`, below; the cursor goes to the next line. A file
  with no cell gets its session at its first `C-c e r`, its `use` lines run first, with the permissions of its task of
  `cesia.toml`, `*scratch*` with none; code and cells wait in one queue a session; `C-c e s` stops them from `*repl*` too, and
  a buffer that closes ends its session. On a blank line, `C-c e r` opens `*repl*` as before, in the pane that shows it
  already if one does. A line that gives a name a new value from its old one, as `x = x + 1` or `xs[1] = 5`, reads the old
  one, as in a terminal of Python, R or Julia, in `*repl*` too.
- `M-;` makes the line, or the selected lines, a comment of Cesia, `(* … *)`, or takes it away, in one step of undo.
- `x!`, Cesia's unwrap of a result, coloured and indented as `?` is: the call before the `!` keeps the colour of a call,
  the field after it that of a field, and `a!=b` stays not-equal. The examples of the book write `x!` for
  `result.Unwrap(x)`.
- Completing a name of std/ after its module, as `io.Print`, writes the `use` it needs at the top, `use std/io`, in the same
  step of undo.
- Errors in the lines: `cesia check` runs in the background after a pause or a save, its marks move with their lines, and
  `M-g n` and `M-g p` go from one to the next. Each mark says its code after its words, as `[E0201]`, which
  `cesia explain` tells more of, and the prompt line names the fix the mark offers, which `C-c c a` makes in one step of
  undo. A buffer over 1 MB is not checked, and its mode line says so.
- Names, from `cesia lsp`: `M-.` goes to a definition and `M-,` back, `M-?` lists every place that reads a name, `C-c c m`
  renames it across the project, `C-c c i` shows its documentation.
- Running: `C-c c r` runs the file, as the task of `cesia.toml` that names it with its permissions; `C-c c o` opens the
  output, where Enter goes to the place an error names. `C-c d` sets breakpoints, steps and evaluates under the debugger.
- Tests: `C-c t t` runs the test at the cursor or the folder's, `C-c t a` all of them, `C-c t r` the last ones again.
- Git, a small Magit: `C-x g` lists the state of the repository, where `s` stages, `u` unstages, `c` commits, `d` shows a
  diff and `l` the log.
- A shell: `C-c o t` opens a buffer where the commands typed run in the person's shell.

### Cells

- A file of Cesia cut by `(* %% Title *)` runs as a notebook, `C-c e`, in a session of std/cells: results under their
  cells, the cells that read what one defines run again, `*variables*`, `*repl*`, and the page of a file.
- `%%` typed at the start of an empty line of Cesia writes the marker of a cell, `(* %%  *)`, the cursor where its title
  goes; undo gives `%%` back.
- Each result of a cell starts with its label, `Out[3]:` as in Jupyter, numbered by the runs of the session.
- `cells.Show` of Cesia 1.3 gives a cell more than one result: each graph, table or text it shows under the cell at its
  place among what the cell printed, each graph drawn and redrawn on its own, in `*repl*` and the page too.
- A graph of std/plot under its cell, drawn from its scene; sliders under their lines in a cell of sliders, moved by the
  mouse or by `C-c e f` and the arrows, their number written in the buffer; animations played by Space on their bar; 3D
  graphs turned by a drag or by the arrows, each view asked of the session.
- A graph is drawn black on white as Cesia's `plot.Save` writes it, its texts in JetBrains Mono, the font of the code,
  and the characters it lacks, as the superscript minus of `10⁻³`, in Noto Sans Medium; its layers without a colour take
  the ink of the theme. A dash-dot line is drawn with its dots, where a scene with one was refused.
- A graph under a cell keeps the shape of its own size, as wide as the pane or as itself when that is less, a polar graph
  square, where every graph was 400 pixels high; a graph narrower than the pane is not asked again at each tick.
- The inputs of a form of Cesia 1.3 under their lines, as a slider: `cells.Choice`, a list that Enter or a click opens,
  `cells.Check`, a box that Space or a click checks, `cells.Field`, a box to type in that Enter sets, and `cells.Date`,
  whose arrows change its year, its month or its day; drawn in the font of the code, black on white in the light theme.
  A change writes its value in place of the old one, escaped as Cesia reads it, one step of undo, then runs again only
  the cells that read it. `C-c e f` and Tab go round every input of a cell, sliders among them; no key is taken while no
  input has the keys.
- A frame, a matrix, a list of maps or structs and a struct under a cell draw as a table, as the tables of SunEarthTools:
  thin borders, a header in the strong font, numbers on the right aligned on their decimal point, texts on the left, in
  the font of the code, where a frame showed as text cut at 20 rows and a matrix as its first 10 × 10 values. A table
  shows 20 rows and scrolls inside its block, by the wheel or the keys, its rows asked of the session of Cesia 1.3 a
  hundred at a time, `cells.Rows`, so a frame of a million rows opens as one of twenty. `C-c e f`, Tab or a click give
  it the keys: the arrows move a cell, `s` sorts by its column, `/` filters the rows by words in any column, `M-w`
  copies the cell, `C-u M-w` the row, `C-c e c` the table as CSV, and Escape leaves; no key is taken while no table has
  them.
- A row chosen in a table rings its point on each line, points or texts of the graphs of its cell that have as many
  points, with a box of its values, and a click on a point of such a graph chooses its row.
- The wheel over a table moves its rows first, and the screen once the table is at its first or its last row.
- A value of a table that the file writes, a list of maps or `frame.Of` of lists, is edited in the file: `Enter`, `e` or a
  double click opens it at the cursor, `Enter` writes what is typed in place of the old value, one step of undo, checked
  for the kind of its column by `cells.Edit` of Cesia 1.3, and its cell runs again, the table keeping its sort, its filter,
  its cursor and its widths; `Escape` takes it back. A table that comes from code says so and changes nothing.
- A column's width is given by hand: `<` and `>` a character narrower or wider, `=` as wide as the values shown, a drag of
  the border of its header, a double click there to fit; a column narrower than its values cuts them with `…`. The width
  is the editor's, never written in the file.
- `t` shows a totals row under a table: the sums of its columns of numbers, then their means, least values, greatest and
  counts, a column of texts the count of its values; computed in the session by `cells.Totals` of Cesia 1.3 over every
  row the filter keeps, a million rows too, the missing values skipped and counted, as the line under the table says.
- A press of the mouse tells a block its clicks, 2 for the second of a double click, as the system counts them.
- A 2D graph under a cell shows the values of the point nearest the mouse in a small box beside a thin cross, as std/plot
  writes the box of a mark, its points asked once of the session of Cesia 1.3 and kept in buckets of 32 by 32 pixels; a
  click pins them, several at once, and gives the graph the keys: the arrows go from point to point and from layer to
  layer, Space pins, `M-w` copies x and y, the wheel zooms about the mouse and a drag moves the view, each view drawn by
  the session one question at a time, `0` goes back to its own ranges, and `C-c e s` saves the graph as SVG beside the
  file, named after its cell, asking before it replaces one. Without the keys, the wheel over a graph moves the screen and
  every key does what it did. Tab goes between the tables and the graphs of a cell.
- A click on a point of a graph linked to a table chooses its row and gives the graph the keys, where it gave them to the
  table; a press on the lines above a graph goes to the text.
- A cell draws the solid parts of `plot.Mesh`, the item `triangles` of a scene, with `SDL_RenderGeometry`: a color for
  each triangle, lit and shaded by std/plot, and the edges of the drawing each after the triangle it follows, far first;
  a drag or the arrows after `C-c e f` turn the parts as they turn a surface, the light that follows the view turning
  with the eye. The item is checked before any memory is taken for it: at most 400,000 triangles and 600,000 edges, each
  corner and each edge a point of the item, a color `0xRRGGBB` each, the edges in order. A step of a drag takes 28 ms for
  a machine of 516 triangles and 0.30 s for a ball of 99,224, under SDL's dummy driver. The chapter on cells shows it,
  in English and in French.
- `C-c e t` shows a whole file of cells as a small app: the title of each cell that shows something, in the strong font,
  and what it shows, its sliders, inputs, graphs and tables live; the code takes no row, and is read only there, a key
  that would change it refused with `The code is hidden: C-c e t shows it.`, the writes of the inputs and a save let
  through. Nothing is written in the file. `C-c e t` again shows the code, the cursor on its cell. `cemacs --app f.ce`
  opens a file so and runs its cells; `C-c e h` there writes the page without code, `cells.Html` of Cesia 1.3 with
  `code = false`. On a file of 10,000 lines and 100 cells, `C-c e t` takes 2.9 ms and a frame 2.7 ms.
- The core folds a buffer, [text.FoldOf]: runs of lines hidden, which take no row while the blocks under them still show,
  and title lines drawn as their words, which the screen, the wheel, the mouse and the moves pass by runs; a buffer
  without a fold draws as before, to the byte. It reads the options of the command line before the files, up to `--`,
  each app naming those it takes in `Options`; an unknown one stops Cemacs before its window opens, with the exit code 2.

### Changing Cemacs

- `user/`, the person's folder, which git ignores: the config gives the theme, the size of the window and a function run
  after the files opened; keys, commands and apps of one's own, in Cesia, reloaded while Cemacs runs.
- The hook `Settle` of the config runs after each event, before the screen follows: an app makes right there what it
  derives from the buffers, as the cells their fold.

### The book

- Every chapter that shows something on the screen shows it in a picture of Cemacs itself, in English and in French, each
  with words for those who can't see it: the window and the band of hints, completion and a selection, two panes, a search
  of a buffer and of a project, the folders and the buffers, Git's state, diff and blame, the shell, the tests and a stop
  of the debugger, the marks of the check, the list of `C-c ?`, both themes, the graphs, tables, sliders, inputs and
  animations of the cells, the documentation and the references of a name. `tools/shots.ce` makes them all again after a
  change of how Cemacs looks: it runs Cemacs as it comes under SDL's dummy driver, plays the keys and the mouse of each
  shot through its update, and saves its pixels with `SDL_SavePNG`, which needs SDL 3.4. `tools/shots.ce --cesia FOLDER`
  makes so the pictures of Cemacs that the book of Cesia shows: cells, a table and its graph, sliders, inputs, a stop of
  the debugger and the documentation from `cesia lsp`.
- The chapters on speed and on other editors draw their tables as charts, with `std/plot` in blocks the site runs.

### Speed

Measured on the same machine as the rest, in the book's chapter on performance:

- A file opens in pieces, its rope cut once with no copy: 15.8 MB in 206 ms instead of 4,280, 99.9 MB in 266 ms (Emacs
  393).
- `C-s` finds a word at the end of 99.9 MB in 48.8 ms instead of 583 (Emacs 48.4, Neovim 181, Vim 300).
- The colour states kept in chunks of 1,024 lines: a key at line 1,416,745 of 99.9 MB in 1.4 ms instead of 43.7, beside
  Emacs's 1.05; `M->` at the end of 99.9 MB shows in 40 ms instead of 4.6 s.
- A still window sleeps until the next event: 0.0 % of a core at rest instead of 1.4 %, a key read 0.7 ms after it was
  sent instead of 3.1.
- The start, to the first frame: 51.3 ms with Cesia 1.2 against 57.4 with Cesia 1.1.0; Emacs 89.1, Neovim 13.8, Vim 9.3.
- A table of a million rows scrolls a screen in 0.48 ms, 4.0 when it asks the session for its rows, 11.3 at most; a cell
  that shows a frame of 1,000 rows appears in 2.62 ms against 2.74 when it showed it as text, and the first frame stays at
  30.84 ms against 30.86 (medians of 21 runs, alternated), as Cesia 1.3 reads a file of more than 256 functions from its
  cache with no young collection.
- The point under the mouse on a graph of 10,000 points in 0.18 ms a move, with no question to the session; a cell that
  shows that graph appears in 22.10 ms against 22.90; a line of 10,000 points is made into its strips in 13 ms instead
  of 19.

### Fixes

- A 3D surface stays drawn while the screen moves: when another graph's shape took its place in the frame, the surface
  came back drawn with that shape's count of points and colours, and showed nothing.
- The ▶ of an animation takes the press of the mouse where it is drawn, and a 3D graph the drag that turns it, when the
  label of the result, as `Out[2]:`, has a row of its own above the graph: they took it a row higher. A 3D graph keeps
  that label when it turns, where its graph moved a row up.
- Tab completes in a file of Cesia after the signature of a name was shown at a pause, where it ended the editor with
  `Can't loop over a dictionary`: the session that answers the names took the field of the state that holds the names
  completion reads.
- The left and the right side of a graph's frame are drawn whole, as in its SVG, where the left one stopped short and the
  right one faded: a line keeps its width up to each joint, its strip on the miter of its two segments, and a joint
  sharper than 120 degrees is cut flat.
- The config of a Git repository runs no program of its own on `=`, `C-x p f`, `C-x g`, `C-c g d`, the log, a commit shown,
  the blame or `C-x p g`: no fsmonitor, external diff, textconv, filter, hook, signature program or fetch helper of a
  `.git/` that came with a folder; `=` runs out of any repository.
- A save keeps the mode of the file, a private one private and a script one to run, through a new file that is the
  person's alone until it gets that mode; a symbolic link stays a link and the file it points to is saved, as in Emacs;
  the copy of a file of Cesia that `cesia fmt` formats is the person's alone.
- A zero byte in the output of a program or of a cell, or in any text drawn, is shown as `␀`, and copied so, instead of
  ending the editor and losing every buffer not saved.
- `C-c e h` asks before it replaces a page that is there, and writes the page as a save does, through a new file and a
  rename, so a symbolic link named as the page is replaced, never written through.
- `M-f` and `M-b` read each line they cross once, so a word of 32,000 letters is crossed in 25 ms instead of 36 s, and one
  of a million in under a second instead of never; Tab, typing and backspace at the start of a line of a megabyte take 7
  to 16 ms instead of 220, as the screen and the completion take a slice of the line instead of all its characters.
- A name with a line end or another control character is written as `ls -b` writes it, `a\nb`, in the rows of a folder,
  in the names to edit and on the prompt line, so that a row is always the file it shows: the row of the cursor could
  take the file under it; and `C-x C-q` then `C-c C-c` with no edit keeps each name byte for byte, where a name that ended
  with a line end lost it.
- `!` and `&` run their command in `/bin/sh`, whose quoting the names get, instead of `$SHELL`: in fish, a name that ended
  with a backslash closed no quote, and the next name could run as a command.
- The trash, its `files/` and its `info/` are made the person's alone, 700, and each `.trashinfo` 600, as GIO makes
  them, instead of 755 and 644.
- A press on a slider runs cells only in a session that `C-c e e` or `C-c e a` started: in a file just opened, it writes
  its number and runs nothing, where it started a session and ran every cell.
- A deletion for good, `D` and `x` with `DeleteToTrash` false, and the end of a move across disks are Cesia's
  `sys.RemoveTree`, which walks by the folders it holds open: someone who can write the folder above, as in `/tmp` or a
  shared folder, and swaps the folder for a link while it runs no longer leads it into the folder the link points to,
  where it deleted what that one held; the first file that can't be deleted stops it.
- A copy, a move across disks and the links of `S`, `Y` and `H` write first at a name that no one can know before it is
  made, `.#cemacs-` and 32 digits of the randomness of the kernel, instead of `.#cemacs-NAME`, where someone who could
  write the folder could put a link in time for the copy to write through it; a failure names the file, never that name.
- A path that goes while the folders ask whether it is a folder, as one that someone else removes from a shared folder
  during a copy, a move or a deletion, is taken for no folder, instead of a failure that ended the editor.
- A letter typed at the start of a line of a megabyte of a file of Cesia takes 20 ms instead of 1.3 s: to know whether
  its first word moves the line, as `end` typed there does, only the start of the line is split into characters.
- After a pause in a file of Cesia, the tick that asks whether a signature can be shown slices the line of the cursor,
  9 ms instead of 238 on a line of a megabyte, and the rows of a list, the lines of the output and the value of an eval
  are cut to the screen with a slice, 10 ms for the frame of a row of a megabyte instead of 217, where all their characters
  were split.
- `C-e`, typing and backspace at the far end of a line of a megabyte take 0.09 s instead of 0.48 when the line is one
  word, and 0.24 s when it is code, where a line of 100 KB of code took 21 s, the colours shown the same: the lexer walks
  the bytes of the line instead of a text for each character, slices a run of plain words once instead of copying the
  tokens at each word, and makes only the words of the screen, crossing the line before them by its comments and texts;
  the state at the end of a line of code no longer looks again from each text for a backslash it doesn't hold, 63 ms for
  a megabyte instead of 6.9 s.
- `C` and a move across disks copy a folder with Cesia's `sys.CopyTree`, which walks both trees by the folders it holds
  open: someone who can write the folder above, who swaps a folder of the tree copied for a link, or the copy for one,
  while it runs, no longer leads it to copy their files or to write over another's, where a copy of 3,000 files took
  2,837 files of the other folder, or wrote over 2,856; it copies 2,000 files in 120 ms instead of 240. The first entry
  that fails stops the copy, as Emacs's `copy-directory` does, and the prompt line says what was copied before stays,
  where the copy went on after a failure; a special file in the tree stops it, where it was left out.
- The copy of a file through a name of its own makes that name only new, with `sys.Copy(..., new = true)`, as a save
  does: a link or a file put there first is never written through, stays as it was, and another name is drawn.
- A save gives the new file the mode and the group of the old one as soon as it is open, before the words are in, with
  nothing done to it by its name before the rename, where it set the mode by the name after the words, and the group of a
  file was lost: a file of a team, `rw-rw----`, stays the team's. A group the person can't give is left, and the save works
  as before. The new file is made only new, with `sys.Write(..., new = true)`, its owner's alone until it has its group
  and its mode: a link or a file put at its name first is never written through, stays as it was, and another name is
  drawn, so the name, `.#cemacs-` and 32 digits as a copy's, needs no randomness of the kernel, and a save under a grant
  of its folder alone, as the blocks of the book run, reads nothing out of it. A file of a name of 250 bytes is saved
  too, where `PATH.cemacs-` and a time was too long for the system.
- Enter in a file of Cesia cuts its line at the byte of the cursor and reads it by its bytes, where it split the line into
  its characters, one text each, and the place of the new line reads its first two tokens only: on a line of a megabyte of
  code, Enter takes 80 ms at its start instead of 1.5 s, and 0.44 s at its end instead of 1.28, where the indent reads the
  whole line. Tab reads the lines of its statement once, by their bytes, 0.37 s instead of 0.58 there, where a cursor at
  the end of a word made it read them twice, and a line of many ifs looks for its arrows once instead of once for each if;
  a letter typed at the start of a line reads what follows the cursor only as far as its spaces and six characters, to
  know whether it moves the line, so `end` typed there takes 0.25 s instead of 0.76.
- A letter and backspace at the far end of a line of a megabyte of code take 0.09 s instead of 0.24, the colours shown the
  same: the row of the line on the screen keeps where the crossing of its comments and texts passed, with the state there,
  every 64 KB, and the row made again after a key crosses only the bytes after the last of these before its edit; on a file
  of 100 MB of such lines, the rows of the screen keep 36 KB of them.
- A letter and backspace at the far end of a line of a megabyte of code take 27 ms instead of 95, `end` there 75 ms
  instead of 279, and Enter at its start 17 ms instead of 81, the colours the same: the colours keep, for the first line of
  more than 64 KB they read, where the reading of its comments and texts passed, with the state there, every 64 KB, and the
  state at the end of the line, which the lines under it start from, is read again from the last of these before the edit,
  2.5 ms instead of 67 at the far end. In the middle of the line, a letter takes 66 ms instead of 94. The colours keep one
  such line per buffer, with its text, and a file of usual lines is coloured as fast as before.
- On a line of one word of a megabyte, a letter and backspace at its far end take 23 ms instead of 90, `end` there 66 ms
  instead of 264, Enter and Tab anywhere in it 16 to 30 ms instead of 83 to 98, and `C-a` then `M-f` across it 20 ms
  instead of 0.30 s, the colours, the indents and the places the same: the lexer of the colours, the indent and `M-f` skip
  the ASCII letters, digits and underscores of a name, and the spaces of a run, natively past their first byte or two,
  with Cesia's `text.ByteFindAny`, and cross a text by one native search for its quotes and backslashes; on a line of a
  megabyte of code, the keys take up to 10 % less, and a file of usual lines is coloured 5 to 8 % faster.
