# Editing

This chapter tells how the cursor moves, how text is typed and deleted, where a line of Cesia code goes, how a word is
completed, how a selection is made, cut, copied and pasted, how undo works, and what the mouse does. Every key here is in the table of `src/emacs/emacs.ce`, and runs a command of
[core/commands]: a public function from the state of the editor to a new state.

## The examples of this chapter

The examples below drive the real editor, with no window: [press.Press] plays keys and texts through [commands.Update], as
the window would send them, and the result is the state after them. This is how the tests of Cemacs drive it too.

```cesia
use core/press
use core/text
use core/view
use src/emacs
use src/rope
use src/ui
use std/value

defn editor(words, path = missing)
  (** The editor with one buffer holding words, of the file path or of none, the Emacs keys and no window: 800 by 600 pixels,
      characters 8 by 19. Nothing is read from the disk. *)
  s = view.Start([text.Of(words, path)], ui.Look(ui.Dark, (w, f) -> 8 * value.Len(w), 19), {Width: 8, Height: 19}, 800, 600)
  s.Config = () -> emacs.Config(emacs.Keys)
  s
end

textOf(state) = rope.Text(state.Buffers[state.Current].Rope)   (** The text of the current buffer. *)
cursorOf(state) = state.Buffers[state.Current].Cursor   (** Its cursor. *)

textOf(press.Press(["Hello", "C-a", "Oh, "], editor(""))) --> "Oh, Hello"
```

A text such as `"Hello"` is typed one character at a time; a name such as `"C-a"` is a key.

## The cursor

The cursor is the place where typing inserts text: always between two characters, or before the first or after the last. It
is drawn as a thin bar that doesn't blink, since a blinking cursor would draw frames forever, and a still editor draws
nothing. Emacs calls this place the point; Cemacs calls it the cursor.

The cursor is a line and a column, `{Line, Column}`. Lines count from 1. Columns count characters from 0, so the column
is how many characters of the line come before the cursor. The mode line shows them as `line:column`:

```cesia
cursorOf(press.Press(["ab", "enter", "cd"], editor(""))) --> {Line: 2, Column: 2}
```

A character here is what Cesia counts as one: `é` is one character, though UTF-8 writes it in two bytes. Each character
takes one column on the screen, a wide one such as `中` too, which can then overlap the next.

## Moving

| Keys | Command | Moves the cursor |
|---|---|---|
| `C-f`, `right` | [commands.ForwardChar] | one character on; at the end of a line, to the start of the next |
| `C-b`, `left` | [commands.BackwardChar] | one character back; at the start of a line, to the end of the one above |
| `C-n`, `down` | [commands.NextLine] | one line down |
| `C-p`, `up` | [commands.PreviousLine] | one line up |
| `M-f` | [commands.ForwardWord] | to the end of the word, or of the next one |
| `M-b` | [commands.BackwardWord] | to the start of the word, or of the one before |
| `C-a`, `home` | [commands.LineStart] | to the start of the line |
| `C-e`, `end` | [commands.LineEnd] | to the end of the line |
| `C-v`, `pagedown` | [commands.PageDown] | one page down: as many lines as the pane shows |
| `M-v`, `pageup` | [commands.PageUp] | one page up |
| `M-<` | [commands.FileStart] | to the start of the file |
| `M->` | [commands.FileEnd] | to the end of the file |

`M-<` and `M->` need Shift on most keyboards, and either way works: Alt, Shift and `,` gives `M-S-,`, which is bound to the
same command, and so is `M-S-.`. A move stops at the ends of the file: `C-p` on the first line does nothing.

A word is a run of letters, digits and underscores, `_`. A character that isn't ASCII, the 128 characters of plain English
text, counts as a letter, so `été` is one word: Cesia knows the case of ASCII letters only, and treating the others as
letters keeps every alphabet in words. `M-f` first skips what is not a word, then the word. It reads each line it crosses
once, and skips the ASCII letters, digits and underscores of a word natively, each run at once, so a word of a million
letters, as a minified file or a data URI holds, is crossed in about 20 ms:

```cesia
cursorOf(press.Press(["one two", "C-a", "M-f"], editor(""))) --> {Line: 1, Column: 3}
cursorOf(press.Press(["one two", "C-a", "M-f", "M-f", "M-b"], editor(""))) --> {Line: 1, Column: 4}
```

Moving by lines keeps the column you wanted, the goal column, through shorter lines: from column 3, a line of one character
puts the cursor at its end, and the next long line puts it back at column 3. Any other move, and any edit, forgets it.

```cesia
cursorOf(press.Press(["C-e", "C-b", "C-n"], editor("abcd\nx\nabcd"))) --> {Line: 2, Column: 1}
cursorOf(press.Press(["C-e", "C-b", "C-n", "C-n"], editor("abcd\nx\nabcd"))) --> {Line: 3, Column: 3}
```

A page is as many lines as the pane shows, with no line kept from the screen before: in a pane of 28 lines, `C-v` on line 1
goes to line 29. The screen follows the cursor, so that it stays in sight.

## Typing

A key that types, a letter or a digit with or without Shift, inserts its character at the cursor; so does a key of the
numeric keypad, and the text of an input method. A key with Control or Alt types nothing, and runs its command.

| Keys | Command | Inserts |
|---|---|---|
| `enter`, `S-enter`, `C-j` | [commands.NewLine] | a line end; in a file of Cesia, then the spaces that put the new line where `cesia fmt` puts it; in another file, the spaces and tabs that start the current line, up to the cursor |
| `tab`, `S-tab` | [commands.Tab] | in a file of Cesia, nothing: the line, or the selected lines, go to their place, or the word before the cursor is completed; in another file, the text of [emacs.TabText]: two spaces |

The indent of a line is the spaces at its start, which show the code inside a block. In a file of another language, Enter
keeps the indent of the line:

```cesia
textOf(press.Press(["  if x", "enter", "y"], editor(""))) --> "  if x\n  y"
```

In another file, Tab inserts spaces and never a tab character: change [emacs.TabText] to have another width. In a file of
Cesia, Enter and Tab give each line its place, as the next section tells. Typing over a selection replaces it, as in most
editors; in Emacs, `delete-selection-mode` does that.

## Indentation in a file of Cesia

A file of Cesia is a buffer whose path ends with `.ce`, [indent.IsCesia]. In it, Cemacs puts each line where `cesia fmt`, the
formatter of Cesia, would put it, by fmt's own rule, so that code typed in Cemacs is already as fmt leaves it:

- A line that starts a statement, a step of the program such as `x = 1` or `if a`, gets two spaces for each block it is in.
  A block is what `defn`, `if`, `for`, `while`, `match`, `struct`, `interface` or a `do` right after the `)` of a call opens
  and `end` closes; `else` closes one part of an `if` or a `match` and opens the next, so it stands one block out. The body
  of a `do` block on a line that starts with `then` goes two spaces in from that line, and its `end` under it.
- A line that goes on with a statement, a continuation line, moves with the line that starts it. A statement goes on inside
  brackets, `(`, `[` and `{`, after a token that asks for more, such as `,`, `+`, `and` or `then`, and inside a comment.
- A line that starts inside a text, `"` to `"` over several lines, keeps the spaces it holds, since they are part of the
  text.

The examples below give the buffer a file, `a.ce`; nothing is read from the disk. `"end"` alone would be the key of that
name, so the word is typed in two parts, `"en"` and `"d"`.

**Enter** starts the new line at its place, one block deeper after a line that opens a block. **The words that move a line**,
`end`, `else` and `then`, and the closing brackets `)`, `]` and `}`, typed at the start of a line, put it at its place too, in
the same step of undo as the typing:

```cesia
typed = press.Press(["if a", "enter", "b", "enter", "else", "enter", "c", "enter", "en", "d"], editor("", "a.ce"))
textOf(typed) --> "if a\n  b\nelse\n  c\nend"
```

The same keys in a file of another language keep the indent of the line above:

```cesia
textOf(press.Press(["if a", "enter", "b", "enter", "en", "d"], editor(""))) --> "if a\nb\nend"
```

Enter also takes away the spaces around the cursor that would be left at the end of the line, since fmt leaves no line ending
with spaces. Inside a text, it keeps the spaces and tabs of the line, as in another file.

Emacs calls this electric indentation: its `electric-indent-mode`, on by default, indents again at each character of
`electric-indent-chars`, a line end by default, to which each mode of a language adds its own; Vim and Neovim do the same with
the `'indentkeys'` of each kind of file, as `0=end` for Lua.

**Tab** puts the line of the cursor at its place, or, with a selection, every statement that has a line in it. A statement
moves as a whole: its first line goes to its place, and the lines that go on with it move by as much, so their layout is kept.
It is one step of undo, and it ends the selection:

```cesia
textOf(press.Press(["C-n", "tab"], editor("defn f()\nx = 1 +\n    2\nend", "a.ce"))) --> "defn f()\n  x = 1 +\n      2\nend"
```

The cursor keeps its place in the words of its line; from inside the indent, it goes to the end of it. On a blank line, Tab
puts the cursor where a line typed there would start. This is Emacs's `indent-for-tab-command` with `tab-always-indent` set
to `t`, its default: Tab only ever indents. In a file of Cesia, Tab no longer types two spaces; the space bar does.

**A line that fmt keeps as it is written.** fmt has no rule for the place of a continuation line: it moves it with its
statement, and keeps it where it is beside it. So Tab doesn't choose a place for such a line, but a line being typed needs
one, and Enter and the words that move a line choose it:

- inside brackets, as the line above inside the same bracket, else two columns in from the line that opens the bracket, and
  the bracket that closes it under that line; a block written inside brackets, as in `fiber.Spawn(defn ()`, is laid out from
  the line that opens it;
- after a token that asks for more, or before a `then`, two columns in from the statement, or as the line above that goes on
  with it;
- inside a comment, under the words after its opening, then as the line above; in a comment of documentation, `(**`, two
  columns further in after a blank line, where its examples go;
- inside a text, as the line above.

```cesia
textOf(press.Press(["ys = [f(x),", "enter", "g(x)", "enter", "]"], editor("", "a.ce"))) --> "ys = [f(x),\n  g(x)\n]"
```

Measured on every file of Cesia and of Cemacs, formatted by fmt, 768 files of 36,038 lines: Tab leaves each of the 36,038
lines where it is, and a line typed with Enter and its first word lands where the formatted code has it on 36,000, 99.89 %.
The 38 others are layouts that fmt keeps and that no rule guesses, such as an example right under the words of a comment,
with no blank line before it. [Inside Cemacs](internals.md#the-indent) tells how a line is read, and
[Speed](performance.md#enter-and-tab-in-a-file-of-cesia) what it costs.

## Completion

Completing a word is typing its start and letting the editor write the rest. In a file of Cesia, Tab completes when the
line is at its place already and the cursor ends a word: the letters, digits and underscores right before it, with none
right after it. Else Tab puts the line at its place, as above. This is what Emacs does with `tab-always-indent` set to
`complete`.

The words come from five places, in this order, each word once from each package, at most 100:

1. the names the file has: those the braces of its uses import, as `Text` of `use src/web {Text}`, and the public names
   of its own package;
2. the text of the buffer around the cursor, 64 KB before it and 64 KB after it, the nearest word first, then the other
   buffers, the same way around their cursors;
3. the public names of the packages the file uses that its braces don't list, as `Table` when it has `use src/web`;
4. the public names of the other packages of the project, its source folders and `deps/`, and of Cesia's standard library;
5. the keywords of Cesia.

The names of the packages come from an index that Cemacs makes in the background the first time a file of Cesia of a
project is edited, at the first pause, as the check waits for one, by `tools/index.ce`, and keeps for the session; until it is there, the third and fourth places are the
public names of the standard library without their module, as `Concat` for `list.Concat`, read once, at the first
completion. See [Names of the packages](#names-of-the-packages) below. The code of the index, `src/imports`, loads at that pause, through `src/tab`, and the
code that ranks the names of the packages, `core/offer`, at the first Tab once the index is there: a start, and Tab before
the index, read none of it (see [An app that loads at its first use](customising.md#an-app-that-loads-at-its-first-use)).

A word typed with no capital also finds the words with capitals, as a search does: `byte` finds `ByteFind`. A word with a
capital finds only words that start as it is written. Emacs's `dabbrev-expand`, `M-/`, and Vim's `Ctrl-N` also take their
words from the buffers.

With one word found, Tab puts it in place at once. With several, a list opens under the word, the first one chosen:

![Hel typed on the third line of a file that holds Hello and Help, then Tab: a list opens under the word with Help, the nearest, chosen, and Hello under it.](images/editing-completion.png)

| Keys | Command | What it does |
|---|---|---|
| `C-n`, `down` | [commands.CompleteNext] | chooses the next word, and the first one after the last |
| `C-p`, `up` | [commands.CompletePrevious] | chooses the word before, and the last one before the first |
| `tab` | [commands.CompleteAccept] | puts the chosen word in place of the start typed, and closes the list |

A letter typed with the list open goes into the word, and the list is made again for the longer word; any other key, as
Enter, `C-g` or a move, closes the list and does what it does. With no word found, the prompt line says
`No completion for` and the word. The word put in place is one step of undo, and it moves its line where its place changes,
as `else` typed would.

```cesia
words = "Hello = 1\nHelp = 2\n"
listed = press.Press(["M->", "Hel", "tab"], editor(words, "a.ce"))
listed.Completion.Words[1] --> "Help"
listed.Completion.Words[2] --> "Hello"
textOf(press.Press(["C-n", "tab"], listed)) --> "Hello = 1\nHelp = 2\nHello"
textOf(press.Press(["M->", "Hell", "tab"], editor(words, "a.ce"))) --> "Hello = 1\nHelp = 2\nHello"
```

A name of a module of Cesia's standard library, completed after the name of its module and a dot, brings its `use`: in a
file with no `use std/io`, completing `io.Pri` to `io.Print` writes `use std/io` at the top, among the other `use` lines in
the order of their paths, or above the first line of code with a blank line under it, and one undo takes back the name and
the `use` at once. A module the file uses under another name, as `use std/text as str`, counts as there; a name in a comment
or a text brings nothing.

```cesia
textOf(press.Press(["M->", "list.Ord", "tab"], editor("", "a.ce"))) --> "use std/list\n\nlist.Order"
```

The list shows eight words at a time, and moves with the word chosen. In a file of another language, Tab types its text as
before, and doesn't complete. [Speed](performance.md#completion) gives what a completion costs.

### Names of the packages

A name of a package comes in the list with its package and the first line of its documentation, dimmed after it. Taking
it writes the name alone and imports it, as [Names one by one](https://www-celestial.github.io/cesia-lang/packages.html#names-one-by-one)
of Cesia's book tells: into the braces of the use of its package, in their order, or braces added to that use, or a use
written for it among the others, in the order of their paths, or above the first line of code. One undo takes back the
name and its import at once.

![Ta typed in a file that has use src/web {Stack, Text}, then Tab: the list shows Table with web and the first line of its documentation, A table of rows under a header, with a scroll bar, then Table with report and its own, then the Table of std/fiber, of std/frame and of std/sql, each with its package and the first line of its documentation.](images/editing-imports.png)

The examples give the editor an index made by hand, as `tools/index.ce` makes one from a project:

```cesia
use core/offer

defn indexed(words, path)
  (** The editor of words, with an index of two packages of a project, src/web and src/report. *)
  s = editor(words, path)
  s.Index = offer.IndexOf([{Name: "Table", Path: "src/web", Doc: "A table of rows under a header.", File: "src/web/table.ce"},
    {Name: "Text", Path: "src/web", Doc: "A line of text.", File: "src/web/text.ce"},
    {Name: "Table", Path: "src/report", Doc: "A table of a report, for print.", File: "src/report/table.ce"}])
  s
end

listed = press.Press(["M->", "Ta", "tab"], indexed("use src/web {Text}\n\n", "a.ce"))
listed.Completion.Words --> ["Table", "Table"]
[f.Path for f in listed.Completion.From] --> ["src/web", "src/report"]
textOf(press.Press(["tab"], listed)) --> "use src/web {Table, Text}\n\nTable"
textOf(press.Press(["M->", "Ta", "tab", "C-n", "tab"], indexed("x = 1\n", "a.ce"))) --> "use src/report {Table}\n\nx = 1\nTable"
```

Two packages that give one name are both offered, each with its package: nothing is chosen for you, as IntelliJ adds an
import alone only when there is one to choose. A name the file has already from another package comes with `as`: in a
file that imports the `Table` of `src/web`, the `Table` of `src/report` is offered as `ReportTable`, which taking imports
as `use src/report {Table as ReportTable}`:

```cesia
textOf(press.Press(["M->", "Ta", "tab", "C-n", "tab"], indexed("use src/web {Table}\n\n", "a.ce"))) --> "use src/report {Table as ReportTable}\nuse src/web {Table}\n\nReportTable"
```

A name completed after its package and a dot, as `io.Pri`, keeps its package, as above: the qualified way stays the one for
verbs, and brings only the use.

`C-c c u` takes out of the braces the names that [the check](check.md) says the file never reads, and a use left with
nothing the file reads through it, in one step of undo; it says which. The check is the one of `cesia check`, so the editor
and the command line agree on what is unused.

| Keys | Command | What it does |
|---|---|---|
| `C-c c u` | [imports.Unused] | takes the imports never read out of their braces, and a use left with nothing to give |

The index holds every public name of the standard library and of the project's packages, its source folders and `deps/`.
The part of `std/` and `deps/`, which changes only with Cesia and `cesia.lock`, is kept in the folder of caches,
`~/.cache/cemacs`, under a fingerprint of the binary of Cesia and of the lock, and read from there in a few ms after the
first time; the files of the source folders are read each time it is made, and a file of them saved is read again, alone,
at the next pause, about 1 ms. Tab reads the index by halves, a sorted list of names, and never makes it.

## Forms of Cesia

The group `i`, insert, of `C-c` writes the forms of Cesia that a program is made of, each at the indent of its place, the
cursor where its name or its first word goes: on the line of the cursor when it is blank, else on a new line after it.

| Keys | Command | What it writes |
|---|---|---|
| `C-c i d` | [ide.InsertDefn] | `defn ()`, a line for its documentation, a blank line and `end`, the cursor where the name goes |
| `C-c i s` | [ide.InsertStruct] | `struct `, a line for a field and `end` |
| `C-c i f` | [ide.InsertFor] | `for  in `, a blank line and `end`, the cursor where the name of the loop goes |
| `C-c i m` | [ide.InsertMatch] | `match `, a case `->`, `else ->` and `end` |
| `C-c i t` | [ide.InsertTest] | `defn is()`, a blank line and `end`: a test function, its name after `is` |
| `C-c i c` | [notebook.InsertCell] | the marker of a cell, as `C-c e i`: [Cells and results](cells.md) |

The forms come from [src/snippets], through `tools/snippets.ce`, a program that needs no permission, as the other
questions of [src/ide](names.md#how-the-ide-asks) do; Cemacs writes the text and gives each line the indent that Tab
gives it.

## Comments

`M-;`, [commands.Comment], makes the line of the cursor a comment of Cesia, `(* x = 1 *)`, its indent kept, or takes the
comment away from a line that is one, as Emacs's `comment-dwim` does. With a selection, it takes the comments away when each
line of it that isn't blank is a comment, and else makes each of them one. Comments of Cesia nest, so a line that holds one
already, as `x = 1 (* one *)`, becomes one comment still, and a comment of documentation, `(**` with two stars, is commented
as any other line. The cursor and the selection keep their places in the words, and one undo takes it all back. In a
file of another language, `M-;` says so and changes nothing.

```cesia
textOf(press.Press(["M-;"], editor("  x = 1", "a.ce"))) --> "  (* x = 1 *)"
textOf(press.Press(["M-;", "M-;"], editor("  x = 1", "a.ce"))) --> "  x = 1"
```

## Deleting

| Keys | Command | Deletes |
|---|---|---|
| `backspace`, `S-backspace` | [commands.DeleteBefore] | the character before the cursor; at the start of a line, the line end before it, which joins the two lines |
| `C-d`, `delete`, `S-delete` | [commands.DeleteAfter] | the character after the cursor; at the end of a line, the line end, which joins the next line to it |

With a selection, both delete the selection instead. At the start of the file `backspace` does nothing, and so does
`delete` at its end.

## The mark and the selection

The mark is a second place in the buffer, which you set; the text between the mark and the cursor, in whichever order, is
the selection. Emacs calls it the region. It is drawn with a background of colour, and a line end that it holds shows as one
more character of colour past the end of the line.

![A selection made with C-space on line 5 and moves down to the end of line 7: its lines have a background of colour, and the line ends it holds show as one more character of colour.](images/editing-selection.png)

| Keys | Command | What it does |
|---|---|---|
| `C-space` | [commands.SetMark] | puts the mark at the cursor: the moves after it select |
| `S-right`, `S-left`, `S-down`, `S-up` | [commands.SelectForwardChar], [commands.SelectBackwardChar], [commands.SelectNextLine], [commands.SelectPreviousLine] | select one character, or one line, from the cursor |
| `S-home`, `S-end` | [commands.SelectLineStart], [commands.SelectLineEnd] | select to the start or to the end of the line |
| `S-pageup`, `S-pagedown` | [commands.SelectPageUp], [commands.SelectPageDown] | select one page up or down |
| `C-g` | [commands.Cancel] | takes the mark away, and says `Quit` |

There are three ways to start a selection, and each ends its own way:

- `C-space`: the mark stays through every move, until `C-g`, an edit, a cut or a copy. Emacs works so with
  `transient-mark-mode`, its default.
- Shift with a move: the mark is put where the cursor was, and the next move without Shift takes it away, as in most
  editors; Emacs calls it shift selection. A Shift move with a mark already set keeps that mark and grows the selection.
- The mouse: press the first button and drag.

```cesia
s = press.Press(["abc", "S-left", "S-left"], editor(""))
text.Region(s.Buffers[1]) --> "bc"
textOf(press.Press(["abc", "S-left", "S-left", "X"], editor(""))) --> "aX"
```

## Cutting, copying and pasting

| Keys | Command | What it does |
|---|---|---|
| `C-w` | [commands.Cut] | the selection removed, and put in the clipboard |
| `M-w` | [commands.Copy] | the selection put in the clipboard; the mark goes away, and the text stays |
| `C-y` | [commands.Paste] | the clipboard inserted at the cursor, in place of the selection |
| `C-k` | [commands.CutLine] | the rest of the line cut, or the line end itself when the cursor is already at the end |

The clipboard is the one of your system, shared with other programs: what Cemacs cuts, another program pastes, and the other
way. Emacs speaks of killing a text and yanking it back, and keeps every kill in a kill ring, a list of the last cuts that
`M-y` goes through. Cemacs has no kill ring: the clipboard holds one text, the last one cut or copied. A cut with nothing
selected says `Nothing is selected.`, a paste with an empty clipboard says `The clipboard is empty.`, and `C-k` at the end of
the file says `Nothing to cut.`.

`C-k` again and again adds each cut to the one before, so that `C-k C-k C-k` puts the line, its line end and the next line in
the clipboard together, and `C-y` puts them back at once. Emacs calls this appending kills. Any other command, a key that
types or a click, ends the chain: the next `C-k` starts a new text.

```cesia
s = press.Press(["C-k", "C-k", "C-k"], editor("one\ntwo\nthree"))
textOf(s) --> "\nthree"
s.Clip --> "one\ntwo"
```

The examples have no window, so they keep the clipboard in the state, as `Clip`; in the window it is the system's.

## Undo and redo

| Keys | Command | What it does |
|---|---|---|
| `C-/` | [commands.Undo] | the last step undone, the cursor where it was before that step |
| `C-?`, `C-S-/` | [commands.Redo] | the step undone last done again, the cursor where that step left it |

Each buffer keeps its undo history: the states of its text, one per step, so a step can be taken back and done again. A
step is one command that changes the text, with one exception: typing makes words. A character typed right after another
one joins its step, and a space typed ends the step, as its last character; Enter and Tab are steps of their own. So typing
`hello world` and undoing takes back `world`, then `hello `:

```cesia
textOf(press.Press(["hello world", "C-/"], editor(""))) --> "hello "
textOf(press.Press(["hello world", "C-/", "C-/"], editor(""))) --> ""
```

Any other command, a move too, ends a step of typing. A typed text that replaces a selection is one step, the removal and
the new text together.

The history is linear: after an undo, a new edit forgets the steps that could have been done again. It keeps up to 1,000
states before the present one, and the oldest go first. Emacs works another way: its undo is an edit of its own, which a later undo takes back, so it has
no separate redo. In Cemacs `C-?` is redo, as `Ctrl-Shift-Z` is in many editors.

```cesia
textOf(press.Press(["x", "C-/", "y", "C-?"], editor(""))) --> "y"
```

The undo history knows which state was saved: undoing back to the text on disk takes away the star of the mode line. Undo and
redo take away the mark too, since a mark left where it was would select a text you never chose.

## C-g

`C-g` stops what the keys started:

- after a prefix key, the first key of a longer key such as `C-x` in `C-x C-s`, it forgets the prefix, keeps the selection,
  and says `Quit`;
- with a question open on the prompt line, it closes the question, with no answer, and says `Quit`;
- in a list, it takes back what you typed to filter it, and with nothing typed it closes the list;
- else, it takes the mark away, and says `Quit`.

A key bound to nothing says so on the prompt line, as `C-t is not bound.` or `C-x C-t is not bound.`, and changes nothing.

## The mouse

| Action | Command | What it does |
|---|---|---|
| press of the first button | [commands.Press] | the pane under the mouse becomes the one you edit; in its code, the cursor goes to the edge between two characters nearest to the mouse |
| move with the button held | [commands.Drag] | selects from the press to the mouse, once the mouse has left the zone around the press |
| move with no button | [commands.Hover] | tells a block under the mouse that wants it where the mouse is, as a graph of the cells shows the values of the point under it; elsewhere, nothing |
| release | [commands.Release] | ends the drag; a click that selected nothing leaves no mark |
| wheel | [commands.Wheel] | scrolls the pane under the mouse, and its cursor with it; over a table of the cells, or a graph that has the keys, moves or zooms it first |

The zone around a press is [emacs.DragZone], 4 pixels on either axis: a hand that moves a pixel while it clicks makes no
selection. Once the mouse has left the zone, the cursor follows it, even back into it. A drag past the edge of the code
keeps selecting, and the screen follows. A press is a command, so it ends a prefix key, a chain of `C-k` and a step of
typing. The other buttons only do that.

One notch of the wheel moves the screen by [emacs.WheelLines] rows, 3, through a graph as through the lines, without making
the pane under the mouse the one you edit. The cursor stays on the screen, as in Emacs: when the screen would leave it
nearer than [emacs.ScrollMargin] rows, 3, to its top or its bottom, it goes to the nearest line past them, at the column it
had, as `C-n` keeps it. A key after the wheel acts there, on the screen. A touchpad sends parts of a notch: what is less
than a row is kept for the next event, so a slow stroke still scrolls.

While a question is open on the prompt line, only the wheel and the end of a drag work, so that the text can't change under
the question.
