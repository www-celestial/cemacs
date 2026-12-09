# Références

Les travaux, les normes et les programmes que suit Cemacs, chacun avec ce qu'il en a pris. Chaque entrée a été vérifiée sur
sa source ; un travail que Cemacs ne suit pas n'est pas ici, sauf sous le dernier titre, où sont les outils auxquels il est
comparé. Les titres des travaux restent dans leur langue.

## Éditeurs

- Richard M. Stallman. *EMACS: The Extensible, Customizable Self-Documenting Display Editor.* Proceedings of the ACM
  SIGPLAN SIGOA Symposium on Text Manipulation, 1981 ; aussi MIT AI Lab Memo 519a, mars 1981.
  [doi:10.1145/800209.806466](https://doi.org/10.1145/800209.806466),
  [le memo au MIT](https://dspace.mit.edu/handle/1721.1/5736).
  Ce que Cemacs en a pris : un éditeur écrit et modifié dans son propre langage, dont les commandes sont des fonctions que
  n'importe quelle touche peut nommer, et qui se documente lui-même : la bande des hints et les listes de `?` viennent des
  commentaires du code.
- Free Software Foundation. *GNU Emacs Manual.* https://www.gnu.org/software/emacs/manual/.
  Ce que Cemacs en a pris : les touches, de `C-f` à `C-x C-s` et `M-g n`, et les mots : buffer, mark, region, mode line,
  prefix key, kill, yank.
- Free Software Foundation. *GNU Emacs Lisp Reference Manual*, section *The Buffer Gap*.
  https://www.gnu.org/software/emacs/manual/html_node/elisp/Buffer-Gap.html.
  Ce que Cemacs en a pris : rien ; c'est la source de ce que [Sous le capot](internals.md#pourquoi-une-rope) dit du gap
  buffer d'Emacs, auquel Cemacs préfère une rope.
- GNU Emacs 31.1, `lisp/jit-lock.el`, la documentation de `jit-lock-mode` et de `jit-lock-stealth-time`, et
  `lisp/emacs-lisp/syntax.el`, la documentation de `syntax-ppss-max-span`, lues dans l'Emacs installé.
  Ce que Cemacs en a pris : colorer à la demande ce que l'écran montre, puis, après une pause, d'après le vrai contexte des
  lignes du dessus, pour un endroit lointain ; et un cache des états du parser gardé clairsemé, ses entrées espacées d'au
  moins 20 000 caractères, que Cemacs suit avec ses états en chunks de 1 024 lignes. Voir
  [Sous le capot](internals.md#les-couleurs).
- GNU Emacs 31.1, la documentation de `tab-always-indent`, `indent-for-tab-command`, `electric-indent-mode` et
  `electric-indent-chars`, lue dans l'Emacs installé.
  Ce que Cemacs en a pris : dans un fichier de Cesia, un Tab qui ne fait qu'indenter, comme avec `tab-always-indent` à `t`,
  sa valeur par défaut, et une ligne indentée à nouveau à Enter et aux mots qui changent sa place. Voir
  [Édition](editing.md#lindentation-dans-un-fichier-de-cesia).
- *Cesia's formatter*, `src/tools/fmt.ce` de Cesia, lancé par `cesia fmt`.
  Ce que Cemacs en a pris : sa règle d'indentation et sa lecture d'une ligne, que Cemacs applique depuis un anchor (une ligne
  d'ancrage) au lieu du début du fichier. Voir [Sous le capot](internals.md#lindentation).
- Henrik Lissner et ses contributeurs. *Doom Emacs*, un framework de configuration pour GNU Emacs.
  https://github.com/doomemacs/doomemacs.
  Ce que Cemacs en a pris : les touches réunies en groupes sous une seule leader key (une touche qui ouvre tous les groupes),
  chaque groupe nommé par sa première lettre, `C-c f` pour les fichiers, avec la bande des hints après une pause.
- Justin Burkett. *which-key*, qui fait partie de GNU Emacs depuis la version 30.1.
  Ce que Cemacs en a pris : la bande qui montre, après une pause sur une prefix key, les touches qui peuvent la suivre.

## Structures de données

- Hans-J. Boehm, Russ Atkinson et Michael Plass. *Ropes: an Alternative to Strings.* Software: Practice and Experience
  25(12):1315–1330, décembre 1995. [doi:10.1002/spe.4380251203](https://doi.org/10.1002/spe.4380251203).
  Ce que Cemacs en a pris : la rope, un texte gardé comme un arbre de morceaux plats que les modifications partagent et ne
  changent jamais ; deux morceaux courts joints n'en font qu'un ; une modification ne copie que les nœuds le long de son
  chemin. Voir [Sous le capot](internals.md#la-rope).
- G. M. Adelson-Velsky et E. M. Landis. *An algorithm for the organization of information.* Doklady Akademii Nauk SSSR
  146(2):263–266, 1962 ; en anglais, Soviet Mathematics Doklady 3:1259–1263, 1962.
  [L'article sur Math-Net.Ru](https://www.mathnet.ru/eng/dan26964).
  Ce que Cemacs en a pris : l'équilibre de sa rope, où les hauteurs des deux côtés d'un nœud diffèrent d'au plus un, gardé
  par des rotations.
- Charles Crowley. *Data Structures for Text Sequences.* University of New Mexico, Computer Science Department, 10 juin
  1998. https://www.cs.unm.edu/~crowley/papers/sds.pdf.
  Ce que Cemacs en a pris : la piece table, un texte gardé comme des morceaux qui voient le fichier lu, jamais copié ni
  changé, et les textes des modifications ; Crowley compare six structures dans un seul modèle et un simulateur d'édition, et
  la trouve la meilleure. Les feuilles de la rope de Cemacs sont de telles vues : voir
  [Sous le capot](internals.md#la-rope).
- Peng Lyu. *Text Buffer Reimplementation.* Blog de Visual Studio Code, 23 mars 2018.
  https://code.visualstudio.com/blogs/2018/03/23/text-buffer-reimplementation.
  Ce que Cemacs en a pris : des morceaux dans un arbre équilibré dont les nœuds comptent les octets et les sauts de ligne qui
  sont sous eux, et un fichier gardé dans les textes où il a été lu, sans les joindre ; l'array d'objets de ligne de VS Code
  avait pris environ 600 MB pour un fichier de 35 MB.
- *Html.lazy*, dans *An Introduction to Elm*, le chapitre sur l'optimisation. https://guide.elm-lang.org/optimization/lazy.html.
  Ce que Cemacs en a pris : ne pas refaire une partie de la vue dont les arguments sont les mêmes qu'à la frame d'avant ; Elm
  les compare par référence, Cemacs compare par valeur le texte, la largeur et l'état d'une ligne. Voir
  [Sous le capot](internals.md#la-frame).
- The Elm Architecture, dans *An Introduction to Elm*. https://guide.elm-lang.org/architecture/.
  Ce que Cemacs en a pris : le nom de sa forme, un état, une mise à jour à partir d'un événement et une vue. Voir
  [Sous le capot](internals.md#létat-la-mise-à-jour-et-la-vue).

## Normes

- F. Yergeau. *UTF-8, a transformation format of ISO 10646.* RFC 3629, STD 63, IETF, novembre 2003.
  https://www.rfc-editor.org/rfc/rfc3629.
  Ce que Cemacs en a pris : ce qu'est l'UTF-8 valide, que vérifie [files.IsText] : pas d'overlong form, pas de surrogate,
  rien au-dessus de U+10FFFF ; et les octets qui continuent un caractère, `10xxxxxx`, par lesquels les couleurs découpent une
  ligne en caractères sans la diviser. Voir [Sous le capot](internals.md#les-couleurs).
- The Open Group. *The Open Group Base Specifications Issue 8*, IEEE Std 1003.1-2024 (POSIX), `rename`.
  https://pubs.opengroup.org/onlinepubs/9799919799/functions/rename.html.
  Ce que Cemacs en a pris : la garantie qu'un renommage par-dessus un nom qui existe garde le nom menant à l'ancien fichier ou
  au nouveau à chaque instant, sur laquelle repose son enregistrement sûr. Voir
  [Fichiers et buffers](files.md#ne-jamais-perdre-le-texte).
- Mikhail Ramendik, David Faure, Alexander Larsson et Ryan Lortie. *Trash Specification*, version 1.0, freedesktop.org,
  2014-01-02. https://specifications.freedesktop.org/trash/latest/.
  Ce que Cemacs en a pris : la corbeille dans le dossier personnel, ses dossiers `files/` et `info/`, le fichier `.trashinfo`
  écrit en premier, le chemin percent-encoded, et la date sur l'horloge locale. Là où Cemacs s'en écarte est dit dans
  [Fichiers et buffers](files.md#la-corbeille).
- *XDG Base Directory Specification*, version 0.8, freedesktop.org, 2021-05-08.
  https://specifications.freedesktop.org/basedir/latest/.
  Ce que Cemacs en a pris : `$XDG_DATA_HOME`, et `$HOME/.local/share` quand il n'a pas de valeur, pour la place de la
  corbeille.

## Bibliothèques et polices

- *SDL3*, Simple DirectMedia Layer, version 3.2 ou plus. https://www.libsdl.org/. La fenêtre, le clavier, la souris et le
  dessin.
- *SDL3_ttf*. https://github.com/libsdl-org/SDL_ttf. Le texte, à partir de polices TrueType.
- SIL International. *SIL Open Font License*, version 1.1. https://openfontlicense.org/. La licence des trois polices de
  `fonts/` : JetBrains Mono, Adwaita Sans et Noto Sans.
- *The Cesia book.* https://www-celestial.github.io/cesia-lang/. Le langage dans lequel Cemacs est écrit, et les
  `cesia check`, `cesia run --debugger`, `cesia do` et `--watch` qu'emploie Cemacs.

