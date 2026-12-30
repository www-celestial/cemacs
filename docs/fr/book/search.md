# Recherche

Cemacs cherche dans un buffer comme Emacs, de façon incrémentale : `C-s` ouvre la prompt line, et chaque lettre que vous
tapez déplace le curseur jusqu'à l'endroit suivant des mots tapés jusque-là, qui s'affiche sélectionné. Ce chapitre décrit
cette recherche, puis ce que Cemacs trouve d'autre : un motif, comme `[0-9]+`, qui correspond à beaucoup de textes, les
endroits qu'il remplace dans un buffer, en demandant à chacun comme le fait le `M-%` d'Emacs, les lignes d'un projet entier,
qu'il sait remplacer, des rangées dans les listes, des touches, des erreurs, et les endroits que nomme la sortie d'un
programme.

## Chercher dans un buffer

| Touches | Commande | Ce qu'elle fait |
|---|---|---|
| `C-s`, `C-c s s` | [commands.SearchForward] | cherche en avant depuis le curseur pendant que vous tapez ; dans une recherche, va à l'endroit suivant |
| `C-r`, `C-c s r` | [commands.SearchBackward] | la même chose, en arrière |

![C-s puis price tapé : le premier endroit trouvé, prices à la ligne 4, est dessiné en couleur avec le curseur après lui, et la prompt line dit I-search: price.](../../book/images/search-isearch.png)

Une incremental search (une recherche incrémentale) est une recherche qui cherche pendant que vous tapez, au lieu d'attendre
les mots entiers : après `C-s` et `t`, le curseur est après le premier `t` qui le suit ; après `tw`, après le premier `tw`,
qui peut être au même endroit ou plus loin. L'endroit trouvé s'affiche sélectionné, de son début à sa fin, et l'écran le
suit. En avant, le curseur finit après l'endroit ; en arrière, à son début. Tant que la recherche dure, la prompt line dit ce
qu'elle fait :

| La prompt line | Quand |
|---|---|
| `I-search: WORDS` | une recherche en avant, qui a trouvé WORDS |
| `I-search backward: WORDS` | une recherche en arrière |
| `Failing I-search: WORDS` | il ne reste plus d'endroit de WORDS dans ce sens ; le dernier endroit trouvé reste sélectionné |
| `Wrapped I-search: WORDS` | après que la recherche a fait le tour de la fin du fichier jusqu'à son début, ou, en arrière, du début jusqu'à la fin |
| `Failing wrapped I-search: WORDS` | même en faisant le tour, rien |

Les touches pendant qu'une recherche est ouverte :

| Touches | Ce qu'elles font |
|---|---|
| un texte tapé, `C-y` | l'ajoute aux mots, et cherche à nouveau depuis le début de l'endroit trouvé, pour que l'endroit reste tant qu'il correspond encore |
| `C-s` | l'endroit suivant en avant ; une fois que la recherche échoue, le `C-s` suivant fait le tour jusqu'au début du fichier |
| `C-r` | l'endroit suivant en arrière, et le tour par la fin une fois qu'elle échoue dans ce sens |
| `C-s` ou `C-r` sans mots encore | cherche à nouveau les mots de la dernière recherche |
| `backspace` | défait la dernière étape, une lettre ou un `C-s`, avec l'endroit qu'elle avait |
| `enter` | finit la recherche, le curseur à l'endroit |
| `C-g` | quand la recherche échoue, défait les lettres qui n'ont rien trouvé ; sinon finit la recherche là où elle a commencé, et dit `Quit` |
| toute autre touche | finit la recherche à l'endroit, puis fait ce qu'elle fait : `C-a` va au début de cette ligne |

```cesia
use core/press
use core/view
use core/text
use src/emacs
use src/rope
use src/ui
start = view.Start([text.Of("one two\nthree two", missing)], ui.Look(ui.Dark, (w, f) -> 8, 19), {Width: 8, Height: 19}, 800, 600)
start.Config = () -> emacs.Config(emacs.Keys)
found = press.Press(["C-s", "two", "C-s"], start)
found.Prompt.Label --> "I-search: "
found.Buffers[1].Cursor --> {Line: 2, Column: 9}
press.Press(["C-s", "two", "C-s", "C-s"], start).Prompt.Label --> "Failing I-search: "
press.Press(["C-s", "two", "C-s", "C-s", "C-s"], start).Buffers[1].Cursor --> {Line: 1, Column: 7}
press.Press(["C-s", "three", "C-g"], start).Buffers[1].Cursor --> {Line: 1, Column: 0}
```

Le case folding (traiter une majuscule et une minuscule comme la même lettre) suit Emacs : des mots sans majuscule
correspondent dans les deux casses, et des mots avec une majuscule correspondent exactement. `two` trouve `Two` et `TWO` ;
`Two` ne trouve que `Two`. Cesia ne connaît la casse que des lettres d'ASCII : `é` ne correspond donc jamais à `É`.
[commands.Folds] dit lequel des deux s'applique :

```cesia
use core/commands
commands.Folds("two") --> true
commands.Folds("Two") --> false
```

Les mots sont des octets à trouver, pas un motif : `a.b` trouve les trois caractères `a.b`. Une recherche vit dans la prompt
line : le buffer ne peut donc pas changer pendant qu'elle est ouverte ; une touche qui le changerait, comme `C-k`, finit
d'abord la recherche.

### Comment elle trouve

En avant, [rope.Find] parcourt la rope (l'arbre de morceaux de texte dans lequel Cemacs garde un buffer) par runs de ses
feuilles. Un run est une suite de feuilles qui voient le même texte, chacune commençant là où la précédente a fini : un
fichier qu'on vient d'ouvrir est un seul run, le fichier entier ; une modification le coupe en deux autour de ce qui a été
tapé, un texte à part. Un run qui voit son texte jusqu'au dernier octet, comme le fichier entier qu'on vient d'ouvrir ou la
partie après la dernière modification, est cherché dans ce texte lui-même, sans copie, par un seul appel au [text.ByteFind]
de Cesia. Toute autre partie de la rope est lue une fenêtre à la fois (un morceau de texte d'une taille donnée) : 64 KiB
d'abord, puis deux fois plus à chaque fenêtre, jusqu'à 1 MiB, chaque fenêtre étant une seule slice (une tranche) de la rope ;
chacune chevauche la précédente de la longueur des mots moins un octet, pour qu'un endroit à cheval sur deux fenêtres soit
trouvé, et les endroits à cheval sur la fin d'un run sont cherchés à part, dans une slice de deux fois la longueur des mots.
En arrière, [rope.FindBefore] lit des fenêtres en remontant depuis le curseur, car Cesia n'a pas de recherche qui va en
arrière.

[text.ByteFind] trouve les mots huit octets à la fois : il cherche l'octet le plus rare des mots avec le test de SWAR, SIMD
within a register, qui dit en quelques instructions si un octet d'un mot de 64 bits est celui qu'on cherche, puis compare les
mots à chaque endroit qu'il donne. Avec le folding, `fold = true`, les lettres d'ASCII correspondent dans les deux casses
dans la même passe, sans copie du texte en minuscules.

```cesia
r = rope.Of("ab ab ab")
[rope.Find("ab", 1, r), rope.FindBefore("ab", 6, r)] --> [3, 3]
rope.Find("AB", 1, r, fold = true) --> 3
```

Montrer un endroit lointain coûte plus cher que le trouver : les couleurs des lignes de l'écran dépendent de toutes les
lignes d'avant, car un commentaire ou un texte ouvert sur une ligne continue sur les suivantes. L'endroit est montré tout de
suite, avec ses couleurs devinées, et elles deviennent exactes dans les instants qui suivent : voir
[Sous le capot](internals.md#un-endroit-lointain-dabord-ses-couleurs-exactes-ensuite).

## Chercher par un motif

| Touches | Commande | Ce qu'elle fait |
|---|---|---|
| `C-M-s`, `C-c s x` | [commands.SearchRegexpForward] | cherche en avant depuis le curseur un motif pendant que vous le tapez ; dans une recherche, va à la correspondance suivante |
| `C-M-r` | [commands.SearchRegexpBackward] | la même chose, en arrière : la correspondance qui commence en dernier avant le curseur |
| `M-r`, dans une recherche | [commands.SearchToggleRegexp] | change une recherche par mots en recherche par motif, ou l'inverse, et cherche de nouveau depuis où elle en est |

Un *motif*, une regular expression (expression régulière), décrit beaucoup de textes à la fois : `t[a-z]+e` est un `t`, une
petite lettre ou plus, puis un `e`, et trouve donc `three` et `tree`. Cemacs lit les motifs du [std/regex] de Cesia :
`.` n'importe quel caractère sauf une fin de ligne, `\d` un chiffre, `\w` une lettre, un chiffre ou `_`, `[a-z]` une classe,
`*`, `+`, `?` et `{2,4}` des nombres de fois, `|` l'un ou l'autre côté, `( )` un groupe, `\b` le bord d'un mot. Comme dans un
buffer d'Emacs, `^` et `$` valent au début et à la fin de chaque ligne, et un motif ne trouve un endroit sur plusieurs lignes
que par `\n`, comme `b\nc`.

![C-M-s puis \d{3,} tapé : 250, le premier nombre de trois chiffres ou plus, est dessiné en couleur à la ligne 4 avec le curseur après lui, et la prompt line dit Regexp I-search: \d{3,}.](../../book/images/search-regexp.png)

La recherche se comporte comme `C-s` : chaque touche cherche de nouveau, `C-M-s` et `C-M-r` vont à la correspondance
suivante, ou `C-s` et `C-r`, qui continuent une recherche des deux sortes ; `backspace` retire une étape, `enter` reste,
`C-g` revient, et `C-M-s` sans motif cherche le motif de la dernière recherche par motif, que Cemacs garde à part des mots
du dernier `C-s`, comme Emacs. La prompt line dit `regexp` dans chacune de ses étiquettes : `Regexp I-search: `, `Failing
regexp I-search: `, `Wrapped regexp I-search backward: `. Un motif pas encore fini, comme `(tw` avant sa `)`, ne peut pas
être lu : la prompt line dit pourquoi après lui, entre crochets, comme `[a parenthesis isn't closed]` (une parenthèse n'est
pas fermée), et l'endroit trouvé reste jusqu'à ce que le motif se lise de nouveau.

La casse se plie comme pour les mots, avec la règle d'Emacs pour les motifs : un motif sans majuscule correspond aux deux
casses, et une majuscule juste après un backslash ne compte pas, puisque `\W` ou `\S` nomme une classe, pas une lettre.
[commands.FoldsPattern] dit laquelle, et [commands.PatternOf] donne ce qui est cherché :

```cesia
use core/commands
use core/press
use core/text
use core/view
use src/emacs
use src/ui
start = view.Start([text.Of("one two\nthree two\nfour Two", missing)], ui.Look(ui.Dark, (w, f) -> 8, 19), {Width: 8, Height: 19}, 800, 600)
start.Config = () -> emacs.Config(emacs.Keys)
text.Region(press.Press(["C-M-s", "t[a-z]+e"], start).Buffers[1]) --> "three"
press.Press(["C-M-s", "(tw"], start).Prompt.Hint --> "[a parenthesis isn't closed]"
press.Press(["M->", "C-M-r", "t.o"], start).Buffers[1].Cursor --> {Line: 3, Column: 5}
commands.FoldsPattern("\\W+two") --> true
commands.PatternOf("Two") --> "(?m)Two"
```

En arrière, la correspondance trouvée est celle qui commence en dernier avant le curseur, entière même quand elle finit
après lui, comme la trouvent le `?` de Vim et le `re-search-backward` d'Emacs : depuis la fin de `foo bar`, `o+` trouve le
second `o` seul, le dernier endroit où commence une correspondance.

### Comment il trouve un motif

[std/regex] est une machine de Pike : son temps est au plus la longueur du motif fois la longueur du texte qu'elle lit, quel
que soit le motif. Aucun motif ne peut donc figer l'éditeur, là où un motif comme `(a+)+$` prend, dans les moteurs qui
reviennent en arrière, un temps qui double à chaque lettre. Cemacs l'interroge avec [regex.ByteFind], à partir de l'octet du
curseur, et avec [regex.ByteFindBefore] en arrière, les deux dans le texte de la rope elle-même quand la rope regarde un seul
texte, comme le fait un fichier qu'on vient d'ouvrir : une recherche ne copie donc rien ; une fois le texte changé, la
recherche joint ses morceaux une fois et les garde pour chacune de ses touches, qui ne peuvent pas changer le buffer. Un
motif est d'abord soumis à [regex.Error], qui dit pourquoi il ne peut pas être lu sans rien arrêter. La recherche par mots,
`C-s`, reste la plus rapide pour des mots : elle lit huit octets par pas, un motif un caractère.

## Remplacer dans un buffer

| Touches | Commande | Ce qu'elle fait |
|---|---|---|
| `M-%`, `C-c s q` | [replace.QueryReplace] | demande quoi remplacer et par quoi, puis va d'endroit en endroit, du curseur à la fin, en demandant à chacun |
| `C-M-%`, `C-c s Q` | [replace.QueryReplaceRegexp] | la même chose pour les correspondances d'un motif, dont le nouveau texte peut nommer les groupes : `$1` |

Le code de query-replace, `src/replace`, se charge à la première de ces touches, par `src/replacekeys` : un démarrage n'en
lit rien. C'est le `query-replace` d'Emacs (remplacer en demandant). `M-%` demande `Query replace: `, puis `Query replace two
with: ` ; il montre sélectionné le premier endroit de `two` après le curseur, et la prompt line dit `Query replacing two with
2: (? for help)`. Avec une sélection, il ne remplace qu'à l'intérieur. À chaque endroit, une touche :

| Touche | Ce qu'elle fait |
|---|---|
| `y`, `space` | le remplace, et va à l'endroit suivant |
| `n`, `backspace` | le laisse, et va à l'endroit suivant |
| `!` | le remplace ainsi que tous les endroits après lui d'un coup, et s'arrête |
| `.` | le remplace, et s'arrête |
| `,` | le remplace et y reste, le nouveau texte montré ; `y` ou `n` continue ensuite |
| `^` | revient à l'endroit d'avant, tel qu'il est maintenant, remplacé ou non |
| `u` | défait le dernier remplacement et demande de nouveau à son endroit |
| `U` | défait tous les remplacements de celui-ci |
| `q`, `enter` | s'arrête |
| `?` | dit ces touches sur la prompt line |
| `C-g` | s'arrête, et dit `Quit` ; ce qui a été remplacé reste |
| toute autre touche avec `Ctrl` ou `Alt` | s'arrête, puis fait ce qu'elle fait |

À la fin, le message dit combien d'endroits ont changé : `Replaced 3 occurrences`. Chaque remplacement est une étape
d'annulation, et `!` fait une seule étape de tout ce qu'il a remplacé, si bien que `C-/` le défait d'un coup. Une réponse
vide à la première question remplace de nouveau comme l'a fait le dernier remplacement de la même sorte, que la question
montre : `Query replace (default two → 2): `.

![M-% prices puis costs : prices à la ligne 4, le premier endroit, est sélectionné, et la prompt line dit Query replacing prices with costs: (? for help).](../../book/images/search-replace.png)

La casse suit Emacs. Des mots sans majuscule, ou un motif qui n'en a pas, correspondent aux deux casses, et le nouveau texte
prend alors la casse de ce qu'il remplace : remplacer `foo` par `bar` fait `bar` de `foo`, `Bar` de `Foo` et `BAR` de `FOO`.
Une seule majuscule dans ce qui est remplacé éteint cela : seule la même casse est trouvée, et le nouveau texte est mis tel
que tapé. [replace.Cased] donne cette casse. Dans `C-M-%`, `$1` à `$9` représentent les groupes de la correspondance, `$0` la
correspondance entière et `$$` un dollar, comme dans le [regex.Replace] de Cesia et le `Q` du gestionnaire de dossiers ; une
correspondance peut être vide, comme celle de `^`, qui met un texte au début de chaque ligne, et n'est remplacée qu'une
fois :

```cesia
use core/press
use core/text
use core/view
use src/emacs
use src/replace
use src/rope
use src/ui
use std/dict
opened(words) = (s -> dict.Put("Config", () -> emacs.Config(() -> dict.Merge(emacs.Keys(), replace.Keys())), s))(view.Start([text.Of(words, missing)],
  ui.Look(ui.Dark, (w, f) -> 8, 19), {Width: 8, Height: 19}, 800, 600))
after(keys, words) = rope.Text(press.Press(keys, opened(words)).Buffers[1].Rope)
after(["M-%", "foo", "enter", "bar", "enter", "y", "n", "y"], "foo Foo FOO") --> "bar Foo BAR"
after(["C-M-%", "([a-z]+)=([0-9]+)", "enter", "$2=$1", "enter", "!"], "a=1 b=22") --> "1=a 22=b"
after(["C-M-%", "^", "enter", "> ", "enter", "!"], "one\ntwo") --> "> one\n> two"
replace.Cased("new york", "Old Town") --> "New York"
```

Un remplacement par `!` trouve tous les endroits dans le texte tel qu'il est, puis les change tous en une seule modification
de la rope : dix mille endroits coûtent donc une modification, pas dix mille.

## Les listes

Une liste est un buffer de rangées que Cemacs fait pour vous : les buffers (`C-x C-b`), les fichiers d'un dossier
(`C-x d`), les touches après un préfixe (`C-x ?`), la sortie d'un programme (`C-c c o`). Chaque rangée représente quelque
chose, un buffer, un fichier, une touche ou une ligne de sortie, et Enter agit sur la rangée sous le curseur. Une liste est
en lecture seule : une commande qui changerait son texte, comme `C-w` ou annuler, est défaite, et la prompt line dit
`This list is read only.` (cette liste est en lecture seule). Les déplacements, la sélection et `M-w` y marchent comme dans
tout buffer : une rangée peut donc être copiée.

Taper dans une liste la filtre : seules restent les rangées qui correspondent à ce que vous avez tapé, dans leur ordre. La
prompt line montre le filtre après `Filter: `, ou après le chemin dans le gestionnaire de dossiers. Backspace défait le
dernier caractère ; `C-g` efface le filtre, et, sans filtre, ferme la liste et revient au buffer d'où elle a été ouverte.

| Touches dans une liste | Commande | Ce qu'elle fait |
|---|---|---|
| un texte tapé | [commands.AddToFilter] | l'ajoute au filtre |
| `backspace`, `S-backspace` | [commands.ListBack] | défait le dernier caractère du filtre |
| `C-g` | [commands.ListCancel] | efface le filtre, ou ferme la liste |

### Quand une rangée correspond à un filtre

Une rangée correspond quand les caractères du filtre viennent dans ses mots dans le même ordre, côte à côte ou non, quelle
que soit leur casse : `cmd` correspond à `commands.ce`. C'est le subsequence matching (la correspondance par sous-suite),
la sorte de fuzzy matching (de correspondance approximative) qu'emploient beaucoup d'éditeurs pour trouver un fichier à partir
de quelques-unes de ses lettres ; la completion d'Emacs l'appelle le style `flex`. Une espace coupe le filtre en mots, et
chaque mot doit correspondre, dans n'importe quel ordre, comme dans Vim et Neovim : `ce cmd` correspond aussi à
`commands.ce`. [lists.Matches] dit si un filtre correspond :

```cesia
use core/lists
lists.Matches("cmd", "commands.ce") --> true
lists.Matches("CMD", "commands.ce") --> true
lists.Matches("dmc", "commands.ce") --> false
lists.Matches("ce cmd", "commands.ce") --> true
```

Le filtre lit les mots d'une rangée, ou sa clé quand elle en a une : une rangée du gestionnaire de dossiers a pour clé le nom
du fichier, si bien qu'un filtre ne correspond jamais à une taille ou à une date. Chaque caractère est cherché en code natif,
avec [text.ByteFind], après le précédent, comme le fait [lists.Filtered]. Dans une liste dont les rangées sont faites une
seule fois, comme les fichiers d'un dossier et les touches, une lettre ajoutée ne filtre que les rangées montrées avant elle ;
les buffers et la sortie sont refaits à chaque événement, puisqu'ils changent.

```cesia
rows = [{Words: "editor.ce", Item: 1}, {Words: "commands.ce", Item: 2}, {Words: "commands.test.ce", Item: 3}]
[r.Item for r in lists.Filtered("cmt", rows)] --> [3]
```

Quand un filtre change les rangées, le curseur reste sur la rangée où il était si elle est encore montrée, sinon sur la même
ligne.

La plupart des listes gardent leurs rangées dans leur ordre. La liste des [fichiers d'un projet](files.md#les-fichiers-dun-projet),
`C-x p f`, les classe à la place : les rangées que le filtre garde viennent la meilleure d'abord, d'après [lists.Score], le
score de fzy qu'emploient Vim et Neovim, qui récompense les lettres trouvées au début d'un mot ou côte à côte, et, de deux
chemins semblables, le plus court. [lists.Ranked] donne cet ordre.

```cesia
[r.Item for r in lists.Ranked("cmt", rows)] --> [3]
[r.Item for r in lists.Ranked("cmd", rows)] --> [2, 3]
```

## Chercher dans un projet

| Touches | Commande | Ce qu'elle fait |
|---|---|---|
| `C-x p g`, `C-c s p` | [ide.Search] | demande des mots, le nom sous le curseur d'abord, et liste chaque ligne du projet qui les contient |
| `C-c r`, dans cette liste | | demande ce qui remplace les mots, puis un oui, et les remplace dans les lignes montrées |

`C-x p g` est la touche du `project-find-regexp` d'Emacs, et `C-c s p` la place de la recherche dans un projet de Doom
Emacs, `SPC s p`. Le projet est le dépôt Git qui contient le fichier du buffer courant, ou sinon le dossier où Cemacs a
démarré, comme pour `C-x p f` : voir [Fichiers et buffers](files.md#les-fichiers-dun-projet). La recherche est faite par
[src/grep], que [src/ide] demande par `tools/grep.ce` : il lance
`git grep -n --column -I --no-textconv -z --no-color -F -e WORDS` depuis la racine du dépôt, comme [src/gitrun] lance un git
qui lit, pour que la config du dépôt (ses réglages) ne lance aucun programme (voir [Git](git.md#sécurité)), dans une fiber,
pour que l'éditeur continue pendant que git lit, et liste chaque ligne trouvée, 10 000 au
plus, comme `path:line:column  the line`, la colonne étant la première place des mots dans la ligne. Les mots sont du texte
fixe, `-F`, jamais un motif (pattern), et quand ils n'ont pas de capitale, la casse des lettres est mise de côté, `-i`,
comme le fait `C-s`. Les fichiers sont ceux que git connaît : les fichiers suivis, sans les fichiers binaires, `-I`. Taper
filtre la liste, et Entrée va à la ligne, en gardant l'endroit quitté pour `M-,`, comme le fait une liste de
[références](names.md#les-références).

![La liste de C-c s p pour WithTax dans le projet shop : trois lignes, chacune sous la forme chemin:ligne:colonne puis la ligne, dans main.ce, src/shop/shop.ce et src/shop/shop.test.ce ; la prompt line dit 3 lines et que C-c r remplace dans celles qui sont montrées.](../../book/images/search-project.png)

`C-c r` dans la liste demande `Replace WORDS with: `, puis `Replace 3 places of WORDS in 1 files with NEW? (y or n)` : les
places sont celles des mots dans les lignes que la liste montre à ce moment, si bien qu'un filtre tapé d'abord limite le
remplacement aux lignes qu'il garde. Après `y`, les modifications sont faites comme les fait un
[renommage](names.md#un-renommage) : chaque fichier ouvert s'il ne l'est pas, ses modifications en une étape d'annulation,
enregistré de nouveau s'il était enregistré avant ; un buffer qui a des changements à lui reste non enregistré, et une ligne
qui ne contient plus les mots est laissée. La casse des nouveaux mots est celle qui est tapée.

## Les touches

Pour trouver une touche sans la connaître :

- Appuyez sur une prefix key et attendez une demi-seconde : la bande des hints liste ce qui peut suivre. Sous `C-c`, les
  touches sont en groupes, `C-c f` pour les fichiers et ainsi de suite : voir
  [Fenêtre et panes](windows.md#la-bande-des-hints).
- Appuyez sur `?` après une prefix key, comme `C-x ?`, `C-c ?` ou `C-c f ?` : une liste de chaque touche qui commence par ce
  préfixe, à n'importe quelle profondeur, avec le nom de sa commande et la première ligne de sa documentation. Taper la
  filtre, et Enter ferme la liste et lance la touche sous le curseur, comme si vous l'aviez pressée.
- Appuyez sur `M-x` : une liste de chaque commande par son nom, avec ses touches et la première ligne de sa documentation,
  comme le `M-x` d'Emacs. Taper filtre les noms, le meilleur d'abord par le score de
  [Quand une rangée correspond à un filtre](#quand-une-rangée-correspond-à-un-filtre), et Enter lance la commande sous le
  curseur dans le buffer d'où vous venez. Les commandes que vous avez lancées par `M-x` viennent en premier la fois suivante,
  la dernière tout en haut : une commande sans touche est ainsi à quelques lettres. Les commandes sans touche que donne la
  config, ses `Commands`, y sont aussi : voir [Modifier Cemacs](customising.md#une-commande-à-vous).

![M-x puis split tapé : SplitBelow et SplitRight d'abord, chacune avec ses touches, C-x 2 et C-c w s, C-x 3 et C-c w v, et la première ligne de sa documentation, et la prompt line où les mots tapés filtrent les noms.](../../book/images/keys-mx.png)

Les touches que seule une liste a, comme `C-c n` dans le gestionnaire de dossiers, ne sont pas dans ces listes.
[Touches](keys.md) a la table entière.

## Les erreurs

| Touches | Commande | Ce qu'elle fait |
|---|---|---|
| `M-g n`, `C-c c n` | [check.NextError] | le curseur sur l'erreur ou le warning suivant, et ses mots sur la prompt line |
| `M-g p`, `C-c c p` | [check.PreviousError] | le curseur sur celui d'avant |

Les deux font le tour par les bouts : après la dernière vient la première. Un buffer qui n'en a aucune dit
`No error here.` (pas d'erreur ici). [Les erreurs dans les lignes](check.md) dit d'où viennent les erreurs.

## Les endroits dans la sortie

`C-c c o`, ou `C-c C-o`, ouvre la sortie de la dernière exécution comme une liste, avec le curseur sur sa dernière erreur.
Enter sur une ligne qui nomme un endroit d'un fichier ouvre ce fichier, ou va à son buffer, avec le curseur là. Deux formes
nomment un endroit, comme Cesia écrit ses erreurs : `PATH:LINE:COLUMN: ` au début de la ligne, l'endroit d'une erreur, et
`(PATH:LINE)` à sa fin, l'endroit d'un appel sous elle. [output.PlaceIn] les lit, avec des colonnes comptées à partir de 1 :

```cesia
use src/output
output.PlaceIn("src/a.ce:4:11: Index 5 is outside this array of 2 elements.") --> {Path: "src/a.ce", Line: 4, Column: 11}
output.PlaceIn("  called from f (a.ce:3)") --> {Path: "a.ce", Line: 3, Column: 1}
output.PlaceIn("> cesia run a.ce") --> missing
```

Une ligne qui ne nomme aucun endroit dit `This line names no place of a file.` (cette ligne ne nomme aucun endroit d'un
fichier), et un fichier qui n'est pas là dit `PATH isn't there.` (PATH n'est pas là). Un chemin se lit à partir du dossier
où Cemacs a démarré, tel que Cesia l'a écrit.
