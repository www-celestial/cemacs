# Premiers pas

Dans ce chapitre, vous ouvrez un fichier, vous découvrez l'écran de démarrage, vous apprenez les quelques touches qui
permettent d'avancer, vous essayez une ligne de Cesia dans `*scratch*`, et vous écrivez du Cesia : les erreurs s'affichent dans les lignes, une touche exécute une
ligne ou le fichier avec les permissions de son projet, et une autre l'exécute sous le debugger. Pour finir, vous modifiez Cemacs lui-même. Chaque partie mène au chapitre qui la raconte
en entier.

Il vous faut Cemacs installé, comme le dit [Installation](install.md) : Cesia, SDL3 et SDL3_ttf, et le code.

## Ouvrir un fichier

```bash
bin/cemacs notes.ce
```

La fenêtre s'ouvre sur `notes.ce`. Un fichier qui n'existe pas encore s'ouvre vide, et il est créé au premier
enregistrement. Sans fichier, Cemacs ouvre son écran de démarrage, où une touche vous mène à un fichier, un dossier, un
projet ou `*scratch*` : voir [L'écran de démarrage](#lécran-de-démarrage).

Un buffer est un texte que Cemacs garde en mémoire, le plus souvent le texte d'un fichier : vous modifiez le buffer, et
l'enregistrer l'écrit dans le fichier. Jusque-là, le fichier sur le disque ne change pas. Plusieurs buffers peuvent être
ouverts à la fois, un pour chaque fichier.

La fenêtre a quatre parties, de haut en bas :

```text
+--------------------------------------------------------------+
|  1  use std/io                                               |
|  2  io.Print("Hello")                       the code         |
|                                                              |
| notes.ce *                           2:17   Cesia            |  the mode line
+--------------------------------------------------------------+
| Output   ended, code 0                                       |  the output, after a run
| Hello                                                        |
+--------------------------------------------------------------+
| Saved notes.ce                                               |  the prompt line
+--------------------------------------------------------------+
```

- Le code (`the code`), avec le numéro de chaque ligne à sa gauche, et le curseur, une barre fine : ce que vous tapez
  s'insère là.
- La mode line (`the mode line`, la ligne d'état), sous le code : le nom du buffer, une étoile `*` quand son texte n'est pas
  enregistré, la ligne et la colonne du curseur, et le nombre d'erreurs quand il y en a.
- La sortie (`the output`) du dernier programme que vous avez exécuté, dès que vous en exécutez un.
- La prompt line (`the prompt line`), en bas : elle dit ce qu'a fait la dernière touche, et c'est là qu'une question est
  posée, comme le nom d'un fichier à ouvrir. Emacs appelle cette ligne l'echo area quand elle montre un message, et le
  minibuffer quand elle lit une réponse.

Le chapitre [Fenêtre et panes](windows.md) raconte chaque partie en entier.

![Cemacs sur main.ce après une exécution : le code et ses numéros de ligne, la mode line avec main.ce, 1:0 et Cesia, la sortie terminée avec le code 0 et les trois lignes que le programme a écrites, et la prompt line qui dit Running et le chemin du fichier.](../../book/images/first-steps-window.png)

## L'écran de démarrage

Lancé sans fichier, comme `bin/cemacs` seul, Cemacs ouvre son écran de démarrage, `*start*`, comme Doom Emacs ouvre son
dashboard (son tableau de bord) : son nom, un menu des endroits où aller, les fichiers que vous avez ouverts en dernier, et
ce qu'a pris le démarrage. Il n'est fait que de texte, dans les couleurs du thème, et se recentre dans son pane chaque fois
que la fenêtre change de taille.

![L'écran de démarrage dans le thème clair : CEMACS en grandes lettres faites de blocs, a simple Emacs, written in Cesia en dessous, puis neuf lignes, chacune avec sa lettre, de r Find a recent file à b Read the book, une indication en gris et la touche qui fait la même chose partout, comme C-x C-f ; en dessous, Recent files et quatre fichiers de la boutique avec leurs dossiers ; en bas, Started in 52 ms et la version de Cesia.](../../book/images/first-steps-start.png)

![Le même écran de démarrage dans le thème sombre, les lettres de CEMACS en rose, les touches de gauche en orange, les indications et les touches de droite en gris.](../../book/images/first-steps-start-dark.png)

Chaque ligne du menu a une lettre à sa gauche, qui la lance, et à sa droite la touche qui fait la même chose partout dans
Cemacs, pour que l'écran de démarrage apprenne les touches à mesure qu'on s'en sert :

| Lettre | Ligne | Ce qu'elle ouvre | Partout |
|---|---|---|---|
| `r` | Find a recent file | la liste des fichiers que vous avez ouverts en dernier, le dernier d'abord : taper du texte la filtre, Enter en ouvre un | `C-c f r` |
| `f` | Open a file | la question `Find file: `, où Tab complète le nom | `C-x C-f` |
| `d` | Open a folder | le gestionnaire de dossiers, sur le dossier où Cemacs a démarré | `C-x d` |
| `p` | Open a project | la liste des projets de vos fichiers récents ; Enter liste les fichiers de l'un d'eux | `C-x p p` |
| `g` | Search the project | chaque ligne du projet qui contient certains mots | `C-x p g` |
| `s` | Go to `*scratch*` | `*scratch*`, où Cesia tourne tout de suite : voir [plus bas](#essayer-cesia-dans-scratch) | |
| `k` | Show the keys | chaque touche sous `C-c`, avec ce qu'elle fait | `C-c ?` |
| `c` | Change the settings | votre config, `user/config/config.ce` : voir [Modifier Cemacs](#modifier-cemacs) | `C-c f c` |
| `b` | Read the book | la première page de ce livre, `docs/book/index.md`, avec ses chapitres | |

Les chiffres `1` à `5` ouvrent les fichiers récents listés sous le menu. Les flèches, `C-n` et `C-p`, ou Tab et Shift-Tab,
vont d'une ligne qui lance quelque chose à la suivante, et Enter lance la ligne du curseur ; un clic sur une ligne la lance
aussi. `C-g` quitte l'écran de démarrage pour `*scratch*`, et `C-c o s` le fait revenir de n'importe où. Une touche liée à
autre chose dans votre config affiche cette autre touche à la place, ou aucune.

Les fichiers récents sont ceux que vous avez ouverts dans Cemacs, le dernier d'abord, vingt au plus, chacun noté quand son
buffer devient celui que vous modifiez. Le projet d'un fichier est le dépôt Git qui le contient, le dossier au-dessus de lui
qui a un `.git`. Les deux listes sont gardées dans le dossier de vos données, `~/.local/share/cemacs/recent.txt` ou
`$XDG_DATA_HOME/cemacs/`, à côté de `*scratch*`, une seconde après votre dernière touche et quand Cemacs se termine ; un
fichier qui n'est plus là n'est pas montré. Rien dans ce fichier ne s'exécute jamais : ses chemins sont affichés, et ouverts
quand vous le demandez.

La ligne du bas donne le temps qui va de la commande `bin/cemacs` à la première image de la fenêtre, tel que Cemacs l'a
mesuré à ce démarrage, puis la version de Cesia. `bin/cemacs` donne à Cemacs l'instant où il a démarré, que Bash 5 garde
sans lancer aucun programme : lancé autrement, la ligne n'affiche que la version. `StartShows` dans votre config choisit ce
que montre un démarrage sans fichier, l'écran de démarrage, `*scratch*` ou un buffer vide : voir
[Les réglages](customising.md#les-réglages).

## Les touches

Les touches sont celles d'Emacs. `C-` désigne la touche Control et `M-` la touche Alt : `C-x C-s`, c'est Control et `x`,
puis Control et `s`. Une telle touche, faite de deux touches ou plus, est une key sequence (une suite de touches), et sa
première touche, ici `C-x`, est une prefix key (une touche préfixe) : seule, elle ne fait rien, et elle attend la touche qui
la suit.

Quelques touches pour commencer :

| Touches | Ce qu'elles font |
|---|---|
| `C-f`, `C-b`, `C-n`, `C-p`, ou les flèches | un caractère en avant ou en arrière, une ligne vers le bas ou vers le haut |
| `M-f`, `M-b` | un mot en avant ou en arrière |
| `C-a`, `C-e`, ou Home et End | le début et la fin de la ligne |
| `C-v`, `M-v`, ou Page Down et Page Up | un écran vers le bas ou vers le haut |
| `M-<`, `M->` | le début et la fin du fichier |
| `C-space`, puis un déplacement, ou Shift et un déplacement | sélectionner à partir de là |
| `C-w`, `M-w`, `C-y` | couper, copier, coller |
| `C-k` | couper le reste de la ligne |
| `M-;` | mettre la ligne, ou les lignes sélectionnées, en commentaire de Cesia, ou enlever le commentaire |
| `C-/`, `C-?` | annuler, rétablir |
| `C-g` | arrêter ce que les touches ont commencé : une sélection, une question, une prefix key |
| `C-x C-f`, `C-x C-s` | ouvrir un fichier, enregistrer |
| `C-x C-c` | quitter |

Le texte coupé va dans le presse-papiers de votre système : vous pouvez donc le coller dans un autre programme, et coller ici
ce qui vient des autres. [Édition](editing.md) donne chaque touche qui déplace et qui modifie.

## Les groupes sous C-c

Vous n'avez pas besoin d'apprendre les touches ci-dessus. Sous `C-c`, chaque touche est dans un groupe, comme dans Doom
Emacs. Appuyez sur `C-c` et attendez une demi-seconde : une bande au-dessus de la prompt line montre chaque groupe. Appuyez
sur la lettre d'un groupe et attendez encore : la bande montre ses touches.

![La bande des hints une demi-seconde après C-c : les touches ?, C-c, C-g, C-k et C-o avec le nom de leur commande, et les groupes +buffers, +code, +debug, +execute, +files, +git, +insert, +open, +quit, +search, +test et +windows, chacun après sa lettre ; la prompt line montre C-c -.](../../book/images/first-steps-hints.png)

| Groupe | Ses touches |
|---|---|
| `C-c f`, fichiers | `f` ouvrir, `s` enregistrer, `d` le dossier, `c` le code de Cemacs |
| `C-c b`, buffers | `b` la liste, `n` le suivant, `k` fermer |
| `C-c w`, fenêtres | `s` couper en deux vers le bas, `v` couper en deux vers la droite, `o` le pane suivant, `d` le fermer, `m` ne garder que celui-ci |
| `C-c s`, recherche | `s` chercher en avant pendant que vous tapez, `r` en arrière : voir [Recherche](search.md) |
| `C-c c`, code | `r` exécuter le fichier, `k` l'arrêter, `o` sa sortie, `h` cacher ou montrer la sortie, `n` et `p` l'erreur suivante et la précédente |
| `C-c d`, débogage | `r` exécuter sous le debugger, `b` un breakpoint, `e` évaluer, `c` continuer, `n` suivant, `s` entrer, `u` sortir |
| `C-c e`, exécution | `r` exécuter la ligne dans `*repl*`, `s` l'arrêter ; `e` et `a` exécutent les [cells](cells.md), `i` écrit le marqueur d'une cell |
| `C-c q`, quitter | `q` quitter |

Ainsi `C-c f f` ouvre un fichier, comme le fait `C-x C-f`. `?` après une prefix key liste tout ce qui peut la suivre,
chaque touche avec le nom de sa commande et ce qu'elle fait : `C-x ?`, `C-c ?` ou `C-c d ?`. Taper du texte filtre cette
liste, et Enter lance la touche sous le curseur. Vous pouvez toujours trouver une touche à partir de son groupe, sans la
connaître : `C-c`, puis regardez. [Touches](keys.md) liste chaque touche.

## Essayer Cesia dans \*scratch\*

`*scratch*` (le brouillon), que `s` ouvre depuis l'écran de démarrage, est un buffer de Cesia qui n'a besoin d'aucun
fichier, où une ligne tourne tout de suite, comme le `*scratch*` d'Emacs. Il commence par un commentaire qui donne le jour et la version de
Cesia, puis la *ligne du jour* : un exemple de la bibliothèque standard de Cesia, un autre chaque jour, sous les lignes `use`
dont il a besoin.

```text
(* Cemacs · Tuesday 24 November · Cesia 1.3.0
   C-c e r runs a line, and its result shows below in *repl*.
   Kept by itself across restarts; C-x C-s saves it as a file. *)

use std/io
use std/list

(* Line of the day: list.Order gives the places that sort a list. *)
list.Order([30, 10, 20])

```

Mettez le curseur sur la ligne du jour et tapez `C-c e r` : un pane s'ouvre en dessous, `*repl*` (un REPL, une boucle qui
lit du code, le lance et affiche son résultat), où la ligne s'affiche après le prompt `> `, comme si vous l'aviez tapée là,
et sa valeur dessous. Tapez ensuite `x = 3` sur la dernière ligne, `C-c e r`, Enter, `x * 14`, `C-c e r` : `42`
s'affiche. Le curseur reste dans `*scratch*`, sur la ligne après celle qui a tourné, pour que le `C-c e r` suivant
continue ; un nom défini par une ligne, comme `x`, est connu des suivantes.

![*scratch* en haut, avec son en-tête de trois lignes, le jour et Cesia 1.3.0, ses lignes use, la ligne du jour de ce jour-là, algo.Chunk, puis x = 3 et x * 14 tapés dessous ; *repl* en bas, où > x = 3 et > x * 14 s'affichent comme tapés, et 42 sous le second.](../../book/images/first-steps-scratch.png)

`*scratch*` se garde tout seul : une seconde après votre dernière touche, et quand il se ferme ou que Cemacs quitte, son
texte est écrit dans le dossier de vos données, `~/.local/share/cemacs/scratch.ce`, ou `$XDG_DATA_HOME/cemacs/` quand cette
variable est définie, et il revient tel que vous l'avez laissé au lancement suivant, avec l'en-tête du jour. Quitter ne
demande jamais de l'enregistrer. `C-x C-s` l'enregistre comme un fichier à vous, qu'il devient, et le lancement suivant
montre un nouveau `*scratch*`. Lancé avec des fichiers, Cemacs les ouvre, et `*scratch*` attend dans la liste des buffers,
`C-x C-b`.

`C-c e r` exécute une ligne de n'importe quel fichier de Cesia, pas seulement ici : [Exécuter une
ligne](running.md#exécuter-une-ligne) le raconte en entier.

## Fichiers, buffers et panes

| Touches | Ce qu'elles font |
|---|---|
| `C-x b`, `C-x C-b` | le buffer suivant, la liste des buffers |
| `C-x k` | fermer le buffer |
| `C-x d` | le dossier du fichier courant, comme un gestionnaire de fichiers |
| `C-x 2`, `C-x 3` | couper le pane en deux vers le bas, ou vers la droite |
| `C-x o`, `C-x 0`, `C-x 1` | le pane suivant, fermer celui-ci, ne garder que celui-ci |

Un pane est une partie de la fenêtre qui montre un buffer, avec sa propre mode line ; Emacs l'appelle une window, et la
fenêtre entière une frame. Deux panes peuvent montrer le même buffer à deux endroits.

La liste des buffers et le dossier sont des listes : des buffers faits de rangées. Taper du texte filtre une liste, et
Enter ouvre la rangée sous le curseur. Dans le dossier, tapez une partie du nom d'un dossier puis `/` pour y entrer, et
Backspace remonte ; `C-c n` crée un fichier ou un dossier, `C-c r` renomme, et `C-c k` met à la corbeille.
[Fichiers et buffers](files.md) raconte tout cela.

## Écrire du Cesia

Cemacs colore le code Cesia pendant que vous tapez : les mots-clés, les noms appelés, les textes, les nombres et les
commentaires ont chacun leur couleur.

### Les erreurs dans les lignes

Cemacs vérifie un fichier Cesia pendant que vous l'écrivez, comme le fait `cesia check`, sans l'exécuter. Une demi-seconde
après votre dernière touche, il lit le buffer, même avant qu'il soit enregistré. Une erreur est soulignée en rouge, un
warning (un avertissement) en ambre, le numéro de sa ligne prend la même couleur, et les mots de son message s'affichent au
bout de la ligne. La prompt line donne l'erreur sous le curseur, avec son hint, les mots qui disent comment la corriger. La
mode line les compte.

| Touches | Ce qu'elles font |
|---|---|
| `M-g n`, ou `C-c c n` | l'erreur suivante, à partir du curseur ; après la dernière, la première |
| `M-g p`, ou `C-c c p` | l'erreur précédente |

Un warning porte sur un résultat dont l'`Err` passerait inaperçu, comme un `sys.Read` employé comme une simple valeur : le
livre de Cesia explique chaque sorte, dans son chapitre sur les erreurs. [Les erreurs dans les lignes](check.md) dit quand la
vérification tourne et ce qu'elle montre.

### Les noms, le projet et Git

| Touches | Ce qu'elles font |
|---|---|
| `M-.`, puis `M-,` | va à la définition du nom sous le curseur, puis revient |
| `M-?` | liste chaque endroit du projet qui lit ce nom |
| `C-c c m` | le renomme dans tous ces endroits |
| `C-x p g` | liste chaque ligne du projet qui contient des mots |
| `C-c t t` | lance le test où est le curseur, ou les tests du dossier du fichier ; les échecs sont marqués dans leurs lignes |
| `C-x g` | l'état de Git, où `s` stage un fichier et `c` fait un commit |

La prompt line montre la signature de l'appel que vous tapez. [Noms](names.md), [Recherche](search.md#chercher-dans-un-projet),
[Exécuter et déboguer](running.md#les-tests) et [Git](git.md) les décrivent en entier.

### Exécuter une ligne, exécuter un fichier

`C-c e r` exécute la ligne du curseur, le bloc qu'elle ouvre, ou la sélection, dans la session propre au buffer, comme le
fait `*scratch*` : son résultat s'affiche dans `*repl*` en dessous. [Exécuter une ligne](running.md#exécuter-une-ligne)
dit comment.

`C-c c r` exécute le fichier du buffer courant, tel qu'il est enregistré, comme le ferait `cesia run`, et aussi vite. Ce
qu'il affiche apparaît dans la sortie sous les panes, au fur et à mesure, ses erreurs aussi ; sa première ligne est la
commande qui l'exécute. `C-c c k` arrête un programme qui continue de tourner, comme un serveur, et `C-c c r` à nouveau
l'arrête et exécute le fichier une nouvelle fois. `C-c c h` cache ou montre la sortie.

`C-c c o` ouvre toute la sortie comme une liste, sur sa dernière erreur. Taper du texte la filtre, et Enter sur une ligne
qui nomme un endroit y va : une erreur de Cesia commence par son fichier, sa ligne et sa colonne, comme `src/main.ce:4:11:`,
et chaque appel en dessous finit par son fichier et sa ligne.

### Les permissions

Un programme tourne sans aucune permission, comme le fait `cesia run file.ce` : il calcule et il affiche. Un programme qui
lit un fichier s'arrête, et la sortie dit quelle permission lui manque. Les permissions s'écrivent une seule fois, dans une
tâche de `cesia.toml`, comme le montre le livre de Cesia dans son chapitre sur les permissions :

```toml
[tasks.serve]
file = "src/server.ce"
allow = ["read=data", "net=:8080"]
```

Quand le `cesia.toml` du dossier où vous avez lancé Cemacs a une tâche dont le `file` est le fichier courant, `C-c c r`
lance cette tâche, comme le fait `cesia do serve` : avec ses permissions, et d'abord les tâches dont elle a besoin
(`needs`). La première ligne de la sortie montre la commande, avec son `--allow`. Ajoutez `watch = true` à la tâche, et
`C-c c r` la lance sous `--watch` : chaque enregistrement charge vos changements dans le programme qui tourne, sans
l'arrêter.

### Déboguer

`C-c d r` exécute le fichier sous le debugger, un programme qui exécute le vôtre et peut l'arrêter, pour montrer ses
variables. Il tourne presque aussi vite que sans lui, jusqu'à ce qu'il atteigne un breakpoint, une ligne où vous lui
demandez de s'arrêter. Il tourne sans aucune permission, même quand une tâche exécute le fichier.

- `C-c d b` pose un breakpoint sur la ligne du curseur, un point dans la marge, ou l'enlève.
- Quand le programme s'arrête, à un breakpoint ou sur une erreur, sa ligne prend une bande de couleur, et la sortie montre
  les variables de la fonction où il s'est arrêté, avec leurs valeurs.
- `C-c d e` évalue la ligne du curseur, ou la sélection, dans le programme, et montre sa valeur au bout de la ligne, en
  gris : elle ne fait pas partie du fichier.
- `C-c d c` continue jusqu'à l'arrêt suivant. `C-c d n` exécute une ligne, un appel comptant comme un tout ; `C-c d s`
  exécute une ligne et entre dans un appel ; `C-c d u` continue jusqu'à la fin de la fonction.

Pendant que le programme est arrêté, vous pouvez modifier son code et l'enregistrer : quand il repart, le code qui a changé
est chargé. [Exécuter et déboguer](running.md) raconte tout cela.

## Modifier Cemacs

Cemacs est un projet Cesia, et ses réglages sont du code Cesia. Vos changements vont dans un dossier à vous, `user/`, que
Cemacs a créé à son premier démarrage et que `git pull` ne touche jamais. `C-c f c` ouvre `user/config/config.ce`, dont la
fonction `Changed` reçoit la config de Cemacs, le record de ses touches et de ses réglages, et la rend changée. Les touches
d'Emacs et les réglages de Cemacs sont dans `src/emacs/emacs.ce`, chacun une fonction. En voici deux, tels qu'ils étaient
quand cette page a été construite :

```cesia
use src/emacs
emacs.FontSize() -->
emacs.HintDelay() -->
```

Pour les changer, posez-les dans `Changed`, chacun sous forme de fonction, et enregistrez :

```cesia
defn Changed(config)
  (** Cemacs with larger text and the band of hints sooner. *)
  c = config
  c.FontSize = () -> 17
  c.HintDelay = () -> 0.3
  c
end

Changed(emacs.Config(emacs.Keys)).HintDelay() --> 0.3
```

Une touche lance n'importe quelle fonction qui va de l'état de l'éditeur à un nouvel état. Voici un groupe `t` à vous, avec
une touche dedans, dans un nouveau package `user/mine/` :

```cesia
(* user/mine/mine.ce *)
use core/commands
Keys() = {"C-c t": "tools", "C-c t s": commands.Save}
```

Dans `user/config/config.ce`, ajoutez `use user/mine` en haut, et dans `Changed`,
`c.Keys = () -> dict.Merge(config.Keys(), mine.Keys())` avant sa dernière ligne, avec `use std/dict`. Lancez Cemacs avec
`cesia do dev` depuis son dossier : chaque enregistrement d'un de ses fichiers, ou des vôtres, le recharge alors dans la
fenêtre, sans la fermer, si bien qu'une touche ou un réglage changé marche dès la touche suivante ; la taille du texte
attend le démarrage suivant, puisque la fenêtre ne la lit qu'une fois. Un nouveau package, comme `user/mine/` ici, demande
d'abord un redémarrage, car un programme qui tourne ne peut pas charger un nouveau package.
[Modifier Cemacs](customising.md) raconte tout cela, avec une app à vous, et [Recettes](recipes.md) a de petites tâches
faites de cette façon.

`cesia do test` lance la suite de tests de Cemacs, et `SDL_VIDEODRIVER=dummy cesia do test` la lance sans montrer de
fenêtre.
