# Errors in the lines

Cemacs checks each Cesia file while you write it, without running it, and shows the errors in the lines: what Emacs's
Flymake does, the checking of code on the fly. This chapter tells what it shows, when it runs, and how it follows your edits.
The check is an app of Cemacs, [src/check]: the core knows nothing of it.

## What it shows

Each error or warning is a mark on a span of a line, the characters it is about:

![A mistake typed on line 9, shop.Totl(prices): Totl underlined in red, the number 9 in red, the words Module "shop" has no name "Totl". after the line, 1 error in the mode line, and the same words on the prompt line.](images/check-inline.png)

- a line of two pixels under the span, red for an error, amber for a warning; a span takes at least one character;
- the number of the line in the same colour;
- the words of the first mark of the line, errors first, and its code, as `[E0201]`, two characters after the end of the
  line, in a quieter tone of the same colour, with `(+2)` when the line has two more; they are cut at the edge of the pane,
  and left out when fewer than four columns are free;
- the count of the buffer's marks in its mode line, as `2 errors, 1 warning`, red when there is an error;
- on the prompt line, when nothing else is said there: the mark under the cursor, from the start of its span to just after
  it, or else the first mark of the cursor's line, with its code, its hint, the words that say how to fix it, and the fix
  that `C-c c a` makes, when it has one (see [Codes and fixes](#codes-and-fixes)).

The words at the end of the line are drawn, not typed: they are not in the text, and the cursor never goes into them.

## What runs

The check is `cesia check`, the command of Cesia that reads code and says what is wrong without running any of it: syntax,
names that don't exist, the arguments of a known function, values that surely don't fit a type, and results whose `Err` would
go unseen. Cesia's book tells each kind. Cemacs runs it as:

```bash
cesia check --json --stdin PATH
```

`--stdin` gives it the text of the buffer on its input, so it checks the text as you see it, saved or not, with the other
files of its package as they are on disk; `--json` makes it write one JSON object per line, which [check.Marks] reads. Cesia
counts columns from 1, Cemacs from 0, and Cemacs keeps the marks of the buffer's own file only, each with its code and its
fixes:

```cesia
use src/check
check.Marks("{\"file\": \"a.ce\", \"line\": 2, \"column\": 3, \"end\": 7, \"severity\": \"error\", \"message\": \"m\", \"hint\": null, \"code\": \"E0201\", \"fixes\": []}", "a.ce") --> [{Line: 2, Column: 2, End: 6, Severity: "error", Message: "m", Hint: missing, Code: "E0201", Fixes: []}]
```

`cesia check` is the same check that `cesia lsp`, Cesia's language server, gives other editors. Cemacs runs the command, not
the server: one process for each check, which reads the files it needs and ends.

## When it runs

A buffer is due for a check when its file's name ends with `.ce` and its text has changed since it was last checked:

```cesia
use core/text
check.IsDue(text.Of("", "a.ce")) --> true
check.IsDue(text.Of("", "notes.md")) --> false
```

Once no key, text or click has come for [emacs.CheckDelay] seconds, half a second, Cemacs checks the current buffer if it is
due, or else the first buffer that is. So typing never starts a check: a pause does.

- One check runs at a time, in a process started from a fiber, a task of Cesia that waits beside the editor without
  holding it, so that the editor never waits for it: you go on typing while it runs, and its result comes at a later pass
  of the loop.
- A result for a text that changed while it ran is dropped, and the next pause asks again.
- After a save, every Cesia buffer is due again, since another file may use the one just saved.
- A text that an app keeps with no file of its own, as [*scratch*](first-steps.md#trying-cesia-in-scratch), is checked as the file it is kept in once
  it changes, or after a save, not as it opens: what it was kept with was checked as it was typed, and a new *scratch* is a
  line of the day that its tests check. So a start with *scratch* runs no check, and the editor sleeps from its first
  frame.
- A check that can't run, because `cesia` isn't on the `PATH` for instance, says `cesia check can't run: REASON` once, and the
  buffer counts as checked, so it isn't asked again until it changes.
- A buffer of more than [check.CheckLimit] bytes, 1,000,000, is not checked: it counts as checked, with no mark, and its mode
  line says `not checked: over 1 MB` where the count of marks would be. `cesia check` of a file of 15.9 MB grew to 320 MB
  and kept a core busy for more than 12 s, for marks nobody reads in a file that size, often a generated one; the editor
  stays as light at rest with such a file as the other editors, which check nothing unless asked. The words come with the
  marks, [text.WithMarks] with a `note`, and an edit that brings the buffer under the limit checks it again at the next
  pause.

While a check runs or a buffer is due, Cemacs counts the time with ticks, events it makes itself at each pass of its loop,
and draws a frame at each one; a still editor with nothing due draws nothing. See [Under the hood](internals.md#the-loop-of-events).

## How the marks follow your edits

A check takes a moment, and the text changes meanwhile. An edit takes away the marks of the lines it changes, so that a fix
you are typing loses its mark at once, and moves the marks below it with their lines; undo and redo do the same. The marks
of the other lines stay until the next check gives the new ones.

```cesia
use core/press
use core/view
use src/emacs
use src/ui
use std/value
mark = {Line: 3, Column: 0, End: 1, Severity: "error", Message: "m", Hint: missing}
b = text.WithMarks([mark], text.Of("a\nb\nc", "a.ce"))
s = view.Start([b], ui.Look(ui.Dark, (w, f) -> 8 * value.Len(w), 19), {Width: 8, Height: 19}, 800, 600)
s.Config = () -> emacs.Config(emacs.Keys)
[m.Line for m in text.MarksOf(press.Press(["enter"], s).Buffers[1])] --> [4]
[m.Line for m in text.MarksOf(press.Press(["C-n", "C-n", "x"], s).Buffers[1])] --> []
```

Enter on line 1 moves the mark of line 3 to line 4; typing on line 3 takes it away.

## Going from one error to the next

| Keys | Command | What it does |
|---|---|---|
| `M-g n`, `C-c c n` | [check.NextError] | the cursor at the start of the next mark after it, and its words on the prompt line |
| `M-g p`, `C-c c p` | [check.PreviousError] | the cursor at the start of the mark before it |

Both go round the ends of the buffer, and a buffer with no mark says `No error here.` `M-g n` and `M-g p` are the keys of
Emacs's `next-error` and `previous-error`; `M-g` alone is a group, `errors`, so the band of hints shows them.

## Codes and fixes

Each mark of `cesia check` has a code, as `E0201` for a name that doesn't exist, written after its words, at the end of the
line and on the prompt line, as `cesia check` writes it in a terminal. `cesia explain E0201` tells more of it, and Cesia's
book has a page for each code.

Many marks also come with a fix, a change of the text that answers them, as writing the `use` line that a package needs. The
prompt line names the fix of the mark at the cursor after the keys that make it, `C-c c a: Write use std/list`:

| Keys | Command | What it does |
|---|---|---|
| `C-c c a` | [check.Fix] | makes the fix of the mark at the cursor, in one step of undo, and says `Fixed: ` and its title |

A mark with several fixes gets its first safe one, as `cesia lsp` prefers them, or else its first. A fix is made on the text
that was checked only: after an edit, `C-c c a` says `The text changed since its check: the fix waits for the next one.`
until the next pause checks it again. With no fix at the cursor, it says `No fix here.` From a terminal, `cesia check --fix`
makes the safe fixes of every file at once.

```cesia
use src/rope
found = {Line: 2, Column: 4, End: 8, Severity: "error", Message: "Name \"totl\" doesn't exist.", Hint: "Did you mean total?",
  Code: "E0201", Fixes: [{Title: "Write total", Safe: false, Edits: [{Line: 2, Column: 4, EndLine: 2, End: 8, Text: "total"}]}]}
text.MarkWords(found) --> "Name \"totl\" doesn't exist. [E0201]"
text.MarkSaid(found) --> "Name \"totl\" doesn't exist. [E0201]  Did you mean total?  C-c c a: Write total"
rope.Text(text.Replaced(text.MarkFix(found).Edits, text.Of("total = 1\nx = totl + 1", "a.ce")).Rope) --> "total = 1\nx = total + 1"
```

## The hooks of the check

The check needs to hear of time passing and of saves, which only the core sees. It asks for them through three hooks, which
[check.Hooked] adds to the config of the editor: `Idle(state)` at each tick, `Saved(state)` after each save, and
`Wake(state)`, [check.Wake], which says when it needs its next tick: once [emacs.CheckDelay] has passed with no key, then
every [commands.PollSeconds], a sixtieth of a second, the time of a frame, while `cesia check` runs, to look for its end.
Between them the editor sleeps: a wait for the check costs no pass of its loop. [Changing Cemacs](customising.md#hooks)
tells how an app of your own can use them.
