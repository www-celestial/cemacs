# Under the hood

This page tells how Cemacs is built, for a reader who wants to change its core, or only to know how it works. The code is
in `core/` and `src/`, and each file can be read alone.

## The state, the update and the view

Cemacs is one value and two functions:

- the state, a map that holds everything: the buffers, which one is current, the panes, the question being asked, the
  message, the program that runs, the size of the window, the config;
- [commands.Update], which takes an event and the state and gives the next state, or `missing` when the editor ends;
- [view.View], which takes the state and gives the frame: an array of drawing commands, each a map such as
  `{Kind: "text", X, Y, Text, Color, Font}`.

The window's loop, [sdl.Run], reads the events, calls the update on each, and draws the view. Nothing else holds the
editor's state: no global variable, no object that changes. This is the shape that the Elm language made known: a model,
an update and a view.

The core in `core/` is pure where it can be: [core/text], [core/color], [core/keys], [core/view], [core/lists] and
[core/panes] take values and give values, and touch no file and no window, so they can be tested with plain values, as the
examples of this book are. [core/files], [core/run] and the clipboard touch the outside, in as few places as they can.

Every value of Cesia is immutable: `s.Buffers[k] = b` gives the name `s` a new state, which shares with the old one every
part it didn't change. So a copy of a state, or of a buffer's text, costs nothing: the undo history keeps whole texts, and
two panes keep two places of one buffer.

A buffer is modified when its `Version` differs from `Saved`. Each edit takes a new number that never comes back, and undo
brings back the number of the state it returns to: comparing two numbers says whether the text is the one saved.

## The rope

A buffer's text is a rope, [src/rope]: a balanced binary tree whose leaves hold pieces of the text, and whose nodes count
the bytes and the line ends under them. Boehm, Atkinson and Plass described ropes in 1995: see [References](references.md).
A leaf is a view of a larger text, so a file read from the disk stays one text, never copied; an edit only adds pieces.

```cesia
use src/rope
r = rope.Of("one\ntwo\nthree")
[rope.Size(r), rope.LineCount(r), rope.LineStart(2, r), rope.Line(3, r)] --> [13, 3, 4, "three"]
```

Positions count bytes from 0, lines count from 1. An insert, a delete, or the search for the start of a line goes down the
tree, so its cost grows with the logarithm of the size of the text, not with its size. An edit makes new nodes along one
path and shares every other node with the rope before it, which stays whole:

```cesia
before = rope.Of("abc")
after = rope.Insert(1, "X", before)
[rope.Text(before), rope.Text(after)] --> ["abc", "aXbc"]
```

### Why a rope

GNU Emacs keeps a buffer in a gap buffer: one block of memory with a hole at the place of the last edit. Typing there is
cheap, but a copy of the text copies every byte. Cemacs copies all the time: every state of the undo history is a whole
text, and every state of the editor holds every buffer. With a rope, those copies share their nodes.

The cursor is a line and a column, counted in characters; the rope counts bytes. [core/text] turns one into the other only
at an edit, inside one line.

## The undo history

[src/history] keeps the past states, the present one and the future ones, those undone that redo can bring back:

```cesia
use src/history
h = history.Record(2, history.Record(1, history.Of(0)))
[history.Current(history.Undo(h)), history.Current(history.Redo(history.Undo(h)))] --> [1, 2]
```

Each state holds the rope, the cursor and the version. Recording a new state forgets the ones undone, so the history is a
line, not a tree, and it keeps at most 1,000 past states. A character typed after another one, in the same run of typing,
replaces the last state instead of adding one: that is how a word becomes one step of undo, as
[Editing](editing.md#undo-and-redo) tells.

## The colours

[core/color] reads one line at a time and gives its tokens, the pieces of the line each with its role: keyword, called
name, text, number, comment, field after a dot, or plain. It is a lexer: it reads words, and knows no structure.

```cesia
use core/color
color.Tokens("defn f() (* a", color.FirstState).Tokens --> [[1, "defn"], [6, " "], [2, "f"], [6, "() "], [5, "(* a"]]
color.Tokens("defn f() (* a", color.FirstState).State --> {Comment: 1, Text: false}
```

A comment `(* ... *)` can span lines and hold another one, and a text can run over several lines, so the lexer takes the
state at the start of a line, the depth of comments and whether it is in a text, and gives the state at its end. Code being
written is often broken: this lexer never stops on an error, and an unfinished text or comment only carries its state to
the next line.

Each buffer keeps the state at the start of each line, known down to some line. An edit at line n forgets the states after
n, and drawing reads them again only down to the last line on the screen, so typing far down a large file reads only the
lines you see. On a very long line, the screen asks only for the words it shows, and the lexer crosses the comments and
texts before them without reading the code between.

### A far place first, its exact colours after

A jump far from the colours known, `M->` at the end of a very large file, or a search that finds its word there, would
have to read every line before it. So Cemacs draws the place at once, with its colours guessed as if no comment or text
opened in the lines between, and reads the lines above it a batch at a time while you look. When the colours known reach
the screen, it is drawn again with its exact colours. A comment that opens far above can make the screen's colours wrong
for a few seconds; nothing else is guessed.

## The indent

[core/indent] gives the place of a line of Cesia code by the rule of `cesia fmt`, which
[Editing](editing.md#indentation-in-a-file-of-cesia) tells. `cesia fmt` reads a whole file from its first line; an editor
can't do that at each key in a file of a million lines. So a line is read from its anchor: the nearest line above it, at
the left margin, from which the reading is sure to start outside any block and bracket, as a `defn` after a blank line. A
line costs the lines of the definition it is in, never the whole file. Enter keeps its reading for the next line, and an
edit forgets it from the line it changes.

## The frame

[view.View] makes the frame from the state: a clear of the window, then each pane, its code, its mode line and the line
between panes, then the output, the band of hints and the prompt line. It reads only the lines on the screen, so a large
file costs no more to draw than a small one. [view.FollowState], which the update calls last, is the one place that moves
the screen of each pane to keep its cursor in sight.

The frame is made again whole at each event: the program says what to draw, not what changed. What costs to make is kept,
keyed by what it is made from, so that keeping it never changes what is drawn: the tokens of each line on the screen, in
the buffer's `Screen`, and the texts shaped by SDL3_ttf, in [src/sdl]. Frames wait for the screen's refresh, so Cemacs
draws no frame that the screen can't show.

## The loop of events

[sdl.Run] is a loop of events:

1. It takes every event waiting: a key, a text, the mouse, a change of size, the window closed.
2. It calls the update on each, in order.
3. If the state asks for frames of its own, [commands.Moving], it gives the update a tick, draws a frame, and lets the
   other fibers run.
4. Else, it draws a frame only if some event came, then sleeps until the next event, for at most a quarter of a second,
   [sdl.RestMs].

A still editor draws nothing. The check and the output of a program wait in fibers, tasks of Cesia that take turns in the
same program, and each sends what it got on a channel; at each tick the editor takes what the channels hold without
waiting, so typing never waits for them. Cesia's book tells fibers and channels in its chapter on fibers.

A key goes through [commands.Update]: [keys.Chord] makes its chord; the question open, the list, or else the global keymap
gives it to [keys.Lookup], which finds a command, a prefix that waits for more, or nothing; the command runs on the state;
then [commands.Settled] puts the panes and the title of the window right, as after every key.

## Saving

[core/files] writes a new file beside the old one, then renames it over the old one. POSIX says that a `rename` over a
name that exists keeps that name leading to the old file or to the new one, never to neither, so no reader ever sees half
a file. [Files and buffers](files.md#never-losing-the-text) tells what this guarantees and what it doesn't.
