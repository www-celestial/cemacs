# Sous le capot

Cette page dit comment Cemacs est construit, pour le lecteur qui veut changer son core, ou seulement savoir comment il
marche. Le code est dans `core/` et `src/`, et chaque fichier peut se lire seul.

## L'état, la mise à jour et la vue

Cemacs est une valeur et deux fonctions :

- l'état, une map qui contient tout : les buffers, lequel est courant, les panes, la question posée, le message, le
  programme qui tourne, la taille de la fenêtre, la config ;
- [commands.Update], qui prend un événement et l'état et donne l'état suivant, ou `missing` quand l'éditeur se termine ;
- [view.View], qui prend l'état et donne la frame : un array (une liste) de commandes de dessin, chacune une map comme
  `{Kind: "text", X, Y, Text, Color, Font}`.

La boucle de la fenêtre, [sdl.Run], lit les événements, appelle la mise à jour sur chacun, et dessine la vue. Rien d'autre
ne contient l'état de l'éditeur : pas de variable globale, pas d'objet qui change. C'est la forme que le langage Elm a fait
connaître : un modèle, une mise à jour et une vue.

Le core, dans `core/`, est pur là où il peut l'être : [core/text], [core/color], [core/keys], [core/view], [core/lists] et
[core/panes] prennent des valeurs et donnent des valeurs, et ne touchent à aucun fichier ni à aucune fenêtre : ils se
testent avec de simples valeurs, comme les exemples de ce livre. [core/files], [core/run] et le presse-papiers touchent le
dehors, en aussi peu d'endroits qu'ils peuvent.

Chaque valeur de Cesia est immuable : `s.Buffers[k] = b` donne au nom `s` un nouvel état, qui partage avec l'ancien chaque
partie qu'il n'a pas changée. Une copie d'un état, ou du texte d'un buffer, ne coûte donc rien : l'historique d'annulation
garde des textes entiers, et deux panes gardent deux endroits d'un même buffer.

Un buffer est modifié quand sa `Version` diffère de `Saved`. Chaque modification prend un nouveau numéro qui ne revient
jamais, et l'annulation rend le numéro de l'état où elle revient : comparer deux numéros dit si le texte est celui qui a été
enregistré.

## La rope

Le texte d'un buffer est une rope, [src/rope] : un arbre binaire équilibré dont les feuilles contiennent des morceaux du
texte, et dont les nœuds comptent les octets et les fins de ligne en dessous d'eux. Boehm, Atkinson et Plass ont décrit les
ropes en 1995 : voir [Références](references.md). Une feuille est une vue d'un texte plus grand : un fichier lu sur le
disque reste donc un seul texte, jamais copié ; une modification ne fait qu'ajouter des morceaux.

```cesia
use src/rope
r = rope.Of("one\ntwo\nthree")
[rope.Size(r), rope.LineCount(r), rope.LineStart(2, r), rope.Line(3, r)] --> [13, 3, 4, "three"]
```

Les positions comptent les octets à partir de 0, les lignes à partir de 1. Une insertion, une suppression ou la recherche du
début d'une ligne descend l'arbre : son coût grandit avec le logarithme de la taille du texte, pas avec sa taille. Une
modification fait de nouveaux nœuds le long d'un seul chemin et partage tous les autres avec la rope d'avant, qui reste
entière :

```cesia
before = rope.Of("abc")
after = rope.Insert(1, "X", before)
[rope.Text(before), rope.Text(after)] --> ["abc", "aXbc"]
```

### Pourquoi une rope

GNU Emacs garde un buffer dans un gap buffer : un seul bloc de mémoire avec un trou à l'endroit de la dernière
modification. Taper là coûte peu, mais une copie du texte copie chaque octet. Cemacs copie tout le temps : chaque état de
l'historique d'annulation est un texte entier, et chaque état de l'éditeur contient chaque buffer. Avec une rope, ces copies
partagent leurs nœuds.

Le curseur est une ligne et une colonne, comptées en caractères ; la rope compte des octets. [core/text] passe de l'un à
l'autre seulement lors d'une modification, à l'intérieur d'une ligne.

## L'historique d'annulation

[src/history] garde les états passés, le présent et les futurs, ceux annulés que le rétablissement peut ramener :

```cesia
use src/history
h = history.Record(2, history.Record(1, history.Of(0)))
[history.Current(history.Undo(h)), history.Current(history.Redo(history.Undo(h)))] --> [1, 2]
```

Chaque état contient la rope, le curseur et la version. Enregistrer un nouvel état oublie ceux qui étaient annulés :
l'historique est donc une ligne, pas un arbre, et il garde au plus 1 000 états passés. Un caractère tapé après un autre, dans
la même suite de frappe, remplace le dernier état au lieu d'en ajouter un : c'est ainsi qu'un mot devient un seul pas
d'annulation, comme le dit [Édition](editing.md#annuler-et-rétablir).

## Les couleurs

[core/color] lit une ligne à la fois et donne ses tokens, les morceaux de la ligne chacun avec son rôle : mot-clé, nom
appelé, texte, nombre, commentaire, champ après un point, ou rien de particulier. C'est un lexer : il lit des mots, et ne
connaît aucune structure.

```cesia
use core/color
color.Tokens("defn f() (* a", color.FirstState).Tokens --> [[1, "defn"], [6, " "], [2, "f"], [6, "() "], [5, "(* a"]]
color.Tokens("defn f() (* a", color.FirstState).State --> {Comment: 1, Text: false}
```

Un commentaire `(* ... *)` peut s'étendre sur plusieurs lignes et en contenir un autre, et un texte peut courir sur
plusieurs lignes : le lexer prend donc l'état au début d'une ligne, la profondeur des commentaires et s'il est dans un
texte, et donne l'état à sa fin. Du code en train d'être écrit est souvent cassé : ce lexer ne s'arrête jamais sur une
erreur, et un texte ou un commentaire pas fini ne fait que porter son état à la ligne suivante.

Chaque buffer garde l'état au début de chaque ligne, connu jusqu'à une certaine ligne. Une modification à la ligne n oublie
les états après n, et le dessin ne les relit que jusqu'à la dernière ligne de l'écran : taper loin dans un grand fichier ne
lit donc que les lignes que vous voyez. Sur une très longue ligne, l'écran ne demande que les mots qu'il montre, et le
lexer traverse les commentaires et les textes d'avant sans lire le code entre eux.

### Un endroit lointain d'abord, ses couleurs exactes ensuite

Un saut loin des couleurs connues, `M->` à la fin d'un très grand fichier, ou une recherche qui trouve son mot là-bas,
devrait lire chaque ligne d'avant. Cemacs dessine donc l'endroit tout de suite, avec ses couleurs devinées comme si aucun
commentaire ni texte ne s'ouvrait dans les lignes entre les deux, et lit les lignes au-dessus un lot à la fois pendant que
vous regardez. Quand les couleurs connues atteignent l'écran, il est redessiné avec ses couleurs exactes. Un commentaire
ouvert loin au-dessus peut rendre les couleurs de l'écran fausses pendant quelques secondes ; rien d'autre n'est deviné.

## L'indentation

[core/indent] donne la place d'une ligne de code Cesia selon la règle de `cesia fmt`, que
[Édition](editing.md#lindentation-dans-un-fichier-de-cesia) décrit. `cesia fmt` lit un fichier entier depuis sa première
ligne ; un éditeur ne peut pas le faire à chaque touche dans un fichier d'un million de lignes. Une ligne est donc lue à
partir de son ancre : la ligne la plus proche au-dessus d'elle, à la marge gauche, d'où la lecture est sûre de partir hors
de tout bloc et de toute parenthèse, comme un `defn` après une ligne vide. Une ligne coûte les lignes de la définition où
elle est, jamais le fichier entier. Entrée garde sa lecture pour la ligne suivante, et une modification l'oublie à partir de
la ligne qu'elle change.

## La frame

[view.View] fait la frame à partir de l'état : un effacement de la fenêtre, puis chaque pane, son code, sa mode line et le
trait entre les panes, puis la sortie, la bande des hints et la prompt line. Elle ne lit que les lignes de l'écran : un
grand fichier ne coûte donc pas plus à dessiner qu'un petit. [view.FollowState], que la mise à jour appelle en dernier, est
le seul endroit qui déplace l'écran de chaque pane pour garder son curseur en vue.

La frame est refaite entière à chaque événement : le programme dit quoi dessiner, pas ce qui a changé. Ce qui coûte à faire
est gardé, rangé selon ce à partir de quoi il est fait, pour que le garder ne change jamais ce qui est dessiné : les tokens
de chaque ligne de l'écran, dans le `Screen` du buffer, et les textes mis en forme par SDL3_ttf, dans [src/sdl]. Les frames
attendent le rafraîchissement de l'écran : Cemacs ne dessine aucune frame que l'écran ne peut pas montrer.

## La boucle des événements

[sdl.Run] est une boucle des événements :

1. Elle prend chaque événement qui attend : une touche, un texte, la souris, un changement de taille, la fenêtre fermée.
2. Elle appelle la mise à jour sur chacun, dans l'ordre.
3. Si l'état demande des frames à lui, [commands.Moving], elle donne à la mise à jour un tick, dessine une frame, et laisse
   tourner les autres fibers.
4. Sinon, elle ne dessine une frame que si un événement est arrivé, puis dort jusqu'à l'événement suivant, au plus un quart
   de seconde, [sdl.RestMs].

Un éditeur immobile ne dessine rien. La vérification et la sortie d'un programme attendent dans des fibers, des tâches de
Cesia qui tournent chacune à son tour dans le même programme, et chacune envoie ce qu'elle a reçu sur un channel ; à chaque
tick, l'éditeur prend ce que contiennent les channels sans attendre : taper n'attend donc jamais après eux. Le livre de
Cesia décrit les fibers et les channels dans son chapitre sur les fibers.

Une touche passe par [commands.Update] : [keys.Chord] fait son chord ; la question ouverte, la liste, ou sinon le keymap
global la donne à [keys.Lookup], qui trouve une commande, un préfixe qui attend la suite, ou rien ; la commande tourne sur
l'état ; puis [commands.Settled] remet en place les panes et le titre de la fenêtre, comme après chaque touche.

## L'enregistrement

[core/files] écrit un nouveau fichier à côté de l'ancien, puis le renomme par-dessus l'ancien. POSIX dit qu'un `rename`
par-dessus un nom qui existe laisse ce nom mener à l'ancien fichier ou au nouveau, jamais à aucun des deux : aucun lecteur
ne voit donc jamais la moitié d'un fichier. [Fichiers et buffers](files.md#ne-jamais-perdre-le-texte) dit ce que cela
garantit et ce que cela ne garantit pas.
