# Vitesse

Ce chapitre donne ce que Cemacs coûte en temps et en mémoire, comment chaque nombre a été mesuré, et pourquoi il est ce
qu'il est. Cemacs garde quatre objectifs depuis sa première version, pour un fichier de 20 000 lignes dans une fenêtre de
1920 sur 1080 : une touche jusqu'à sa frame en moins de 16 ms, le temps d'une frame à 60 frames par seconde ; un défilement
à 60 lignes par seconde ; une ouverture en moins de 300 ms ; et aucune frame du tout de la part d'un éditeur qui attend.
Chaque section met Cemacs à côté de GNU Emacs 31.1, Neovim 0.12.6 et Vim 9.2 là où la même chose peut se mesurer sur eux ;
[Cemacs et les autres éditeurs](comparison.md) rassemble les nombres et les fonctions.

## Comment c'est mesuré

- **La machine :** un Intel Core i7-4720HQ, 4 cœurs et 8 threads (fils d'exécution) à 2,6 GHz, sa fréquence laissée au
  système ; 11 GB de mémoire ; Arch Linux, Linux 7.2.11. Cesia 1.0.0+dev, à a548741 pour les nombres qui comparent cette
  version à la précédente, SDL3 3.4.18, SDL3_ttf 3.2.2, Mesa 26.2.6, tmux 3.8.
- **Seul :** chaque mesure a tourné pendant qu'aucune autre tâche lourde de la machine ne tournait, sous un même lock (ce
  qui réserve la machine à une seule tâche lourde à la fois et fait attendre les autres) que partagent les tâches lourdes.
- **La fenêtre :** le dummy driver de SDL, `SDL_VIDEODRIVER=dummy`, qui dessine en mémoire avec le software renderer de SDL
  (le dessin des pixels par le processeur) et ne montre rien. Un vrai écran ajoute le travail du driver graphique et du
  compositor (le programme qui assemble les fenêtres à l'écran), et le vsync, que ce driver n'a pas. Les autres éditeurs ont
  tourné dans un terminal de tmux, de 160 caractères sur 50, qui répond aux questions qu'ils posent à un terminal à leur
  démarrage comme le fait un vrai terminal.
- **Les nombres :** chaque mesure a tourné n fois, comme indiqué à côté d'elle, les éditeurs chacun à leur tour. Le nombre
  donné est la médiane, l'exécution du milieu, qu'une seule exécution lente ne peut pas déplacer comme elle déplace une
  moyenne. L'intervalle à 95 % qui le suit, comme [49,2 ; 50,3], va d'une exécution à une autre de la liste triée, choisies
  pour que la vraie médiane soit entre elles avec une probabilité d'au moins 95 %, quelle que soit la distribution des
  temps : avec $n = 20$, la 6e et la 15e ; avec $n = 10$, la 2e et la 9e. Avec $n = 5$, la plus rapide et la plus lente sont
  ce qu'on peut faire de mieux, à 93,75 % ; avec $n = 3$, seule la médiane est donnée.
- **Les scripts** sont sur cette page ou dans `bench/`, pour que chacun puisse les relancer.

## Le démarrage

De la commande à la première frame de la fenêtre, avec un seul buffer vide. Cemacs tel qu'il est maintenant et `main` à
65ec91c, avant l'indentation et la completion, chacun avec la prochaine version de Cesia et avec Cesia 1.1.0, les quatre
chacun à son tour, $n = 62$, en deux séries de 31 ; les autres dans une série à eux, $n = 20$ :

| Éditeur, tel que lancé | Du lancement à la première frame |
|---|---|
| Cemacs, dans sa fenêtre, dummy driver de SDL, avec la prochaine version de Cesia | 51,3 ms [50,8 ; 51,9] |
| le même avec Cesia 1.1.0 | 57,4 ms [57,0 ; 58,0] |
| Cemacs avant l'indentation et la completion, `main` à 65ec91c, avec la prochaine version de Cesia | 47,9 ms [47,4 ; 48,3] |
| le même avec Cesia 1.1.0 | 51,3 ms [50,8 ; 51,6] |
| GNU Emacs 31.1, `emacs -Q -nw` | 89,1 ms [88,3 ; 92,9] |
| Neovim 0.12.6, `nvim --clean -n` | 13,8 ms [13,6 ; 13,9] |
| Vim 9.2, `vim --clean -n` | 9,3 ms [9,2 ; 9,4] |

```cesia allow=read,write
use std/plot
starts = plot.Bars(["Cemacs", "Cemacs, 1.1.0", "Emacs", "Neovim", "Vim"], [51.3, 57.4, 89.1, 13.8, 9.3])
started = plot.Of([starts], title = "Start to the first frame: milliseconds, median", y = "milliseconds", size = [640, 320])
plot.Save(started, "performance-startup.svg") -->
```

Chaque éditeur a démarré sans configuration de l'utilisateur, et on lui a dit de dessiner son écran et de quitter :
`--eval '(progn (redisplay t) (kill-emacs))'` pour Emacs, `'+redraw!' '+qa!'` pour Neovim et Vim. Chaque exécution est le
temps du processus, de son démarrage à sa fin, tel qu'un programme Python à l'intérieur du terminal l'a chronométré. La
version qui a apporté la recherche chargeait 1,3 ms de plus que la précédente, 51,1 ms [50,9 ; 51,9] contre 49,8 ms [49,5 ;
50,8], $n = 20$ : la recherche, le lecteur des états des couleurs et la recherche dans la rope ajoutent environ 475 lignes de
code, que Cesia lit à chaque démarrage. La vérification de l'UTF-8 de
[Ouvrir un fichier](#ouvrir-un-fichier), un seul appel de Cesia désormais, a retiré 94 lignes de ce que lit Cesia : mesurée plus
tard à côté de la version d'avant elle, à 8ee42e7, chacune à son tour, $n = 11$, 53,2 ms [52,7 ; 54,7] contre 54,1 ms [53,7 ;
55,4], pas plus lente.

Cette version contre la précédente, `main` à b2ab23f, chacune à son tour, $n = 15$ : 53,7 ms [53,4 ; 55,3] contre 54,7 ms
[54,3 ; 55,0]. Les étapes de cette version ont ajouté environ 200 lignes de code, ce qui a allongé le démarrage de 1,9 ms,
56,6 ms [56,2 ; 57,4] ; les widgets de `src/ui` que rien dans Cemacs n'employait, une barre de menus, une barre d'outils, des
curseurs de réglage, des listes et des nœuds de graphe d'un design plus ancien, environ 290 lignes, ont été retirés, et le
démarrage est maintenant plus court de 1 ms qu'avant.

L'indentation du code Cesia, [core/indent], ajoute environ 640 lignes de code, et 980 avec les changements qu'elle apporte
aux autres packages, que Cesia lit à chaque démarrage. Mesurée à côté de `main` à 65ec91c, chacune à son tour, $n = 15$ :
56,9 ms [56,5 ; 59,9] contre 52,3 ms [50,8 ; 53,2] ; à nouveau, $n = 21$ : 59,4 ms [57,5 ; 66,7] contre 53,6 ms [51,3 ;
60,4]. Le seul chargement, les packages qu'emploie Cemacs et `io.Print(1)`, $n = 31$ : 38,0 ms [37,4 ; 41,7] contre 31,1 ms
[29,6 ; 34,5]. Cela fait environ 5 ms pour 640 lignes, là où le reste de Cemacs coûte environ 3,7 µs par ligne : le
chargement de Cesia grandit plus vite que le code qu'il lit, puisque les mêmes 1 000 lignes de petites fonctions prennent
0,85 ms à charger seules et 1,8 ms à côté des packages de Cemacs. La completion ajoute environ 270 lignes de plus, et 2 ms :
dans une série plus tardive, chacune à son tour, $n = 31$, 62,0 ms [59,8 ; 64,6] contre 59,9 ms [58,3 ; 62,4] avec
l'indentation seule et 55,0 ms [53,0 ; 60,6] pour `main` à 65ec91c.

La cause n'était pas la lecture du code par Cesia, qui coûte autant pour chaque ligne, mais le collector d'OCaml (son garbage
collector, la partie qui libère la mémoire que plus rien n'utilise) : les arbres du code (le programme lu, sous forme
d'arbre) vivent aussi longtemps que le programme, et la minor collection (le passage du collector sur le young heap, la
petite partie de la mémoire où naissent les nouvelles valeurs) venue au milieu du chargement copiait vers le major heap (la
grande partie, nettoyée par tranches) les 740 000 mots jeunes à ce moment, environ 11 ms, là où le young heap de 16 MB se
remplissait. Du code ajouté n'importe où la provoquait. La prochaine version de Cesia produit moitié moins de garbage (de
mémoire que plus rien n'emploie) pendant le chargement, 1,84 million de mots pour Cemacs au lieu de 3,38 millions, si bien
que le chargement finit avant que le young heap soit plein et que rien n'est copié pendant le démarrage. Avec elle, chacune
à son tour, $n = 21$ : le seul chargement 24,4 ms [24,2 ; 24,6] contre 38,2 ms [37,7 ; 38,3], et les 1 000 lignes de petites
fonctions coûtent maintenant autant à côté de Cemacs que seules, 0,9 ms. Le démarrage jusqu'à la première frame, dans le
tableau ci-dessus, $n = 62$ : 51,3 ms [50,8 ; 51,9] contre 57,4 ms [57,0 ; 58,0] avec Cesia 1.1.0, et pour `main` à 65ec91c
47,9 ms [47,4 ; 48,3] contre 51,3 ms [50,8 ; 51,6]. Avec la prochaine version de Cesia, l'indentation et la completion
coûtent 3,4 ms au démarrage, et Cemacs démarre dans le même temps qu'avec Cesia 1.1.0 avant elles.

Le dossier de la personne, `user/`, ajoute au démarrage un package de 21 lignes, le `user/config` du template, trois
lectures de la config avec un `match` chacune, et un test du shell dans `bin/cemacs`, `[ -e "$home/user" ]`, qui ne lance
aucun processus. Mesuré à côté de `main` à 158205b, le programme ci-dessous avec le code de chacun, les deux à tour de
rôle, $n = 62$ en deux séries de 31 : 54,5 ms [53,5 ; 55,5] contre 54,8 ms [53,8 ; 55,9], le même temps. `main` lui-même a
pris 54,8 ms ce jour-là contre 51,3 dans la table, sur la même machine : deux versions ne se comparent qu'au sein d'une même
série. `src/cemacs.ce` appelle désormais le `Changed` de `user/config` chaque fois que l'éditeur lit sa config, deux ou
trois fois pour une touche : une pause d'environ 100 µs mise dans `Config()` a allongé `C-f` de 220 à 270 µs. `Config()`
seul, 1 000 appels par passe, 300 passes, $n = 21$ runs à tour de rôle : 1,26 µs [1,25 ; 1,27] contre 0,83 µs [0,82 ; 0,85],
l'appel de `Changed` et la copie du record qui met `?` après les prefix keys. Une touche à travers [commands.Update], sur un
buffer de 1 000 lignes, sans dessin, la médiane de 3 000 passes dans chaque run, $n = 21$ : `C-f` 815,2 µs
[801,1 ; 831,1] contre 810,9 µs [794,2 ; 834,0], une lettre tapée 816,8 µs [809,2 ; 828,0] contre 818,0 µs
[811,1 ; 827,1]. Le 1 µs environ qu'une touche passe dans `Changed` est en dessous de ce que les runs peuvent
distinguer.

L'écran de démarrage, qu'un démarrage sans fichier montre à la place de `*scratch*` (voir
[Premiers pas](first-steps.md#lécran-de-démarrage)), a été mesuré à côté de `main` à c05b665 avec le programme ci-dessous
changé pour faire la config de `src/cemacs.ce` de chaque version et lancer son `Start`, comme le fait `bin/cemacs`, et avec
un `recent.txt` de vingt fichiers et deux projets. Trois programmes à tour de rôle, $n = 21$, sur une voie de quatre processeurs d'une machine occupée par d'autres
travaux, sa charge moyenne autour de 9 : `main`, qui montre `*scratch*`, 41,3 ms [39,9 ; 47,8] ; cette version avec
`StartShows` à `"scratch"`, 43,1 ms [41,5 ; 45,1] ; cette version avec l'écran de démarrage, 43,7 ms [42,9 ; 45,2]. Le temps
de processeur de chaque processus, que les autres travaux déplacent moins, 40,5, 41,8 et 42,6 ms ; le run le plus rapide de
chacun, qu'ils touchent le moins, 39,3, 40,5 et 41,8 ms. Une seconde série, sur une machine plus chargée, a donné 44,4, 48,8
et 48,2 ms, et 40,7, 41,3 et 41,5 pour les plus rapides : sur une telle machine, une différence de moins de 2 ms reste dans
le bruit. Le seul chargement, les
packages et `io.Print(1)`, 14,5 ms [13,8 ; 14,8] contre 15,1 ms [14,8 ; 15,4] : les 700 lignes de `src/dashboard` que Cesia
lit à chaque démarrage. L'écran lui-même coûte donc environ 0,6 ms de plus que `*scratch*`, dont il ne lit pas les couleurs,
et avoir son code environ 1,3 à 1,8 ms, dont 0,6 pour le lire. La première frame n'attend aucun fichier ni aucun binding :
lire `recent.txt`, regarder si les cinq fichiers montrés sont toujours là, et chercher les touches de ses lignes dans les
bindings viennent au premier tick après elle, avec le temps du démarrage. Une première version qui faisait tout cela avant
la première frame prenait 3,1 ms de plus que `main`, 36,5 ms [36,0 ; 37,5] contre 33,4 ms [33,0 ; 34,0], $n = 7$, sur une
machine plus calme : les seuls bindings, que [commands.Bindings] fait avec le `?` après chaque prefix key, prenaient
environ 1 ms avant la première touche.

Où sont passées les 51 ms, avec le dummy driver, avant cette version, chaque partie chronométrée depuis la précédente par le
programme ci-dessous, avec une marque après chaque partie, $n = 20$, médianes :

| Partie | Temps | À qui |
|---|---|---|
| le démarrage propre de Cesia, comme pour `io.Print(1)` | 3,2 ms | Cesia |
| la lecture et la préparation du code : 6 977 lignes de Cemacs et des packages de Cesia qu'il emploie, 29 fichiers | 25,9 ms | Cesia |
| la vidéo de SDL3, la fenêtre, son renderer, et SDL3_ttf avec la première police | 4,0 ms | SDL |
| les deux autres polices | 0,2 ms | SDL |
| la taille d'un caractère, les premiers textes mesurés | 2,8 ms | SDL |
| l'état, son buffer et son écran | 0,3 ms | Cemacs |
| la frame : ses commandes, puis SDL qui les dessine | 10,7 ms | Cemacs et SDL |
| la fermeture de la fenêtre, et la fin du processus | 2,1 ms | SDL et Cesia |

L'essentiel de la frame est SDL3_ttf qui fait les premières images des caractères, qu'il garde ensuite. Charger le code
coûte à Cesia environ 3,7 µs par ligne : le [livre de Cesia](https://www-celestial.github.io/cesia-lang/) dit comment il lit,
vérifie et compile un programme. `--no-spec` et `--no-jit` n'y changent rien : 30,8 et 30,4 ms contre 30,5 pour le seul
chargement, $n = 20$. Chargés seuls, avec ce que chacun emploie, $n = 20$ : les packages de Cesia que Cemacs emploie,
4,3 ms ; `src/ui`, 5,1 ; `src/sdl`, 6,5 ; `core/commands` et tout ce qu'il emploie, 26,6 ; tout Cemacs, 31,1 ms. Ces
nombres ont été mesurés avant cette version ; les widgets de `src/ui` sont partis depuis, et environ 300 lignes de sortes de
dessin de `src/sdl` que seuls ses tests emploient sont encore lues : anneaux, fondus, ombres, images, tuiles, icônes et
courbes.

Dans une vraie fenêtre, le démarrage coûte bien plus, et l'essentiel n'est pas à Cemacs. Mesuré dans une fenêtre Wayland du
driver Wayland de SDL, dans le compositor de GNOME lancé headless (sans écran),
`mutter --headless --wayland --no-x11 --virtual-monitor 1280x720`, qui ne montre rien sur un écran, $n = 10$ : 236 ms [232 ;
241], 237 ms [229 ; 244] pour la version d'avant. Sur ce temps, la vidéo de SDL démarre en environ 80 ms et fait la fenêtre en
environ 60 : sur GNOME, dont le compositor ne dessine pas de barre de titre, SDL demande à libdecor, une bibliothèque qui
dessine la barre dans le programme, et le plugin de libdecor pour GTK démarre GTK. Avec à la place le plugin de libdecor pour
cairo, une barre plus simple, les deux prennent environ 14 et 38 ms ; sans libdecor,
`SDL_VIDEO_WAYLAND_ALLOW_LIBDECOR=0`, 4 ms et 1 ms, et la fenêtre n'a pas de barre de titre du tout. Le renderer, ici
OpenGL, prend environ 40 ms de plus. Emacs, Vim et Neovim dessinent dans un terminal déjà ouvert, et ne paient rien de tout
cela.

Le démarrage de Cemacs a été mesuré avec ce programme, qui fait ce que fait `bin/cemacs` jusqu'à sa première frame, puis
ferme la fenêtre et se termine. Il a été lancé depuis le dossier de Cemacs avec
`cesia run --allow read,write,exec=cesia,env=HOME,env=PWD,env=XDG_DATA_HOME,ffi=SDL3,ffi=SDL3_ttf first-frame.ce . [FILE]` :

```cesia norun
use src/buffers
use src/check
use src/emacs
use src/folders
use src/help
use src/output
use src/project
use src/sdl
use src/ui
use core/commands
use core/text
use core/view
use std/dict
use std/io
use std/list
use std/result
use std/sys

Keys() = help.WithHelp(dict.Merge(dict.Merge(dict.Merge(dict.Merge(dict.Merge(emacs.Keys(), buffers.Keys()), folders.Keys()), project.Keys()), check.Keys()),
  output.Keys()))
Config() = check.Hooked(emacs.Config(Keys))

defn main()
  home = sys.Args[1]
  size = Config().FontSize()
  first = sdl.Open("Cemacs", 1280, 720, "$home/fonts/AdwaitaSans-Regular.ttf", size = size, light = true)?
  second = sdl.AddFont("strong", "$home/fonts/NotoSans-Medium.ttf", size, first, light = true)?
  window = sdl.AddFont("code", "$home/fonts/JetBrainsMono-Regular.ttf", size, second)?
  measured = sdl.Measure(window)
  look = ui.Look(ui.Dark, measured.Width, measured.Height)
  cell = {Width: look.Width("M", "code"), Height: sdl.TextSize("Ag", window, font = "code").Height + view.LineGap}
  empty = view.Start([text.Of("", missing)], look, cell, 1280, 720)
  empty.Window = window
  empty.Config = Config
  empty.Home = home
  state = commands.Settled(commands.OpenAll(list.Skip(1, sys.Args), empty))
  shown = sdl.Frame(view.View(state), window)
  sdl.Close(shown)
  result.Ok(state.Buffers[state.Current].Path)
end

io.Print(main())
```

## Ouvrir un fichier

De la commande à la première frame, avec le fichier donné, $n = 7$, cette version, la version d'avant elle, `main` à
b2ab23f, et les trois autres éditeurs chacun à son tour ; les fichiers sont la bibliothèque standard de Cesia mise bout à
bout, et la dernière ligne contient un mot qu'on ne trouve nulle part ailleurs, pour la [recherche](#recherche) :

| Fichier | Cemacs | Cemacs d'avant | GNU Emacs 31.1 | Neovim 0.12.6 | Vim 9.2 |
|---|---|---|---|---|---|
| 0,79 MB, 22 490 lignes | 66,9 ms [66,2 ; 71,0] | 68,5 ms [66,4 ; 83,9] | 98,4 ms [97,7 ; 109] | 20,5 ms [20,4 ; 42,7] | 18,0 ms [17,4 ; 19,8] |
| 15,9 MB, 449 762 lignes | 97,8 ms [97,1 ; 139] | 123 ms [122 ; 125] | 145 ms [142 ; 149] | 53,2 ms [52,8 ; 61,9] | 51,5 ms [50,4 ; 52,0] |
| 99,9 MB, 2 833 490 lignes | 266 ms [262 ; 281] | 416 ms [413 ; 500] | 393 ms [392 ; 460] | 235 ms [231 ; 317] | 247 ms [241 ; 294] |

```cesia allow=read,write
opens = plot.Bars(["0.79 MB", "15.9 MB", "99.9 MB"], [[66.9, 97.8, 266], [68.5, 123, 416], [98.4, 145, 393],
  [20.5, 53.2, 235], [18.0, 51.5, 247]], label = ["Cemacs", "Cemacs before", "Emacs", "Neovim", "Vim"],
  color = ["#3a5ad9", "#9aaae8", "#000000", "#666666", "#b3b3b3"])
opened = plot.Of([opens], title = "Start and open a file: milliseconds, median of 7 runs", y = "milliseconds",
  size = [640, 360])
plot.Save(opened, "performance-open.svg") -->
```

Les autres éditeurs ne connaissent pas Cesia : ils montrent donc ces fichiers comme du texte simple, là où Cemacs colore les
lignes de l'écran. On a dit à Emacs de ne pas demander avant un grand fichier, `(setq large-file-warning-threshold nil)` ;
Neovim et Vim ont été lancés avec `-n`, qui ne fait pas de swap file (le fichier où ils copient le texte modifié).

Ce que coûte l'ouverture de 99,9 MB, mesurée seule, sans la fenêtre, $n = 7$, les deux versions chacune à son tour :

| Étape | Cette version | La version d'avant |
|---|---|---|
| la lecture du fichier sur le disque, `sys.Read` | 23,5 ms [22,4 ; 27,5] | 24,5 ms [22,6 ; 28,6] |
| la vérification de l'UTF-8 et des octets nuls, [files.IsText] | 63,4 ms [61,2 ; 74,4] | 62,4 ms [62,0 ; 68,9] |
| la rope, [rope.Of] | 105 ms [104 ; 118] | 258 ms [256 ; 352] |
| le pic de mémoire du processus, `VmHWM` | 193 MB | 245 MB |

Ce qui a changé : la rope ne copie plus le fichier. Ses feuilles étaient 97 540 morceaux de 1 024 octets, chacun une copie
de ses octets et un record de six champs, joints par autant de nœuds, environ 195 000 records faits en Cesia, à environ une
microseconde chacun ; ce sont maintenant 6 097 vues de 16 KiB du seul texte lu, sans copie, et autant de nœuds :
[À l'intérieur de Cemacs](internals.md#la-rope). Cesia lui-même lit maintenant un fichier en un seul texte de sa taille, là
où il remplissait un buffer (une zone de mémoire de travail) puis le copiait, et compte les fins de ligne et vérifie l'UTF-8
huit octets à la fois.

Cemacs ouvre maintenant 99,9 MB en 0,68 du temps d'Emacs, et 15,9 MB en 0,68 aussi ; Neovim et Vim ouvrent encore un grand
fichier plus vite, en 0,88 et 0,93 du temps de Cemacs à 99,9 MB, et en environ la moitié à 15,9 MB. Ce qui reste est
surtout à Cesia : le démarrage, environ 55 ms, comme le dit [Le démarrage](#le-démarrage), qui décide en dessous d'environ
20 MB ; la vérification des octets, 63 ms, deux passes huit octets à la fois en OCaml, là où une bibliothèque en C avec les
instructions vectorielles du processeur, comme simdutf, prendrait environ un sixième ; et les 105 ms de la rope, dont le
compte des fins de ligne de chaque vue, sur des slices de 2 KiB, fait environ 70 ms mesuré seul, car Cesia n'a pas d'appel
qui compte dans une partie d'un texte sans slice. Neovim et Vim remplissent des blocs de lignes en C, environ 2,3 ns par
octet en tout ; les battre à 100 MB demande l'un de ces deux appels dans Cesia.

## Taper et faire défiler

`bench/gate.ce` mesure le core et la frame sur un texte de 20 000 lignes, la bibliothèque standard de Cesia répétée telle
que le binaire de Cesia la porte, [cesia.Libraries], dans une fenêtre de 1920 sur 1080 à 13 points, sans vsync : 300 passes
d'un caractère tapé à la ligne 19 000, puis 300 passes d'une ligne défilée, chaque passe faite de `view.FollowState`,
`view.View` et `sdl.Frame`. Il affiche la médiane et la pire passe, et la médiane de chacune des trois parties :

```bash
SDL_VIDEODRIVER=dummy cesia run --allow read,ffi=SDL3,ffi=SDL3_ttf bench/gate.ce
```

Sept exécutions de cette version, chacune à son tour avec l'une de la version d'avant, `main` à b2ab23f, et avec chaque
étape entre elles ; la médiane des médianes des sept exécutions, et son intervalle :

| Version | Un caractère tapé | Une ligne défilée | La vue d'une passe | Premier saut à la ligne 19 000 |
|---|---|---|---|---|
| avant, b2ab23f | 11,7 ms [11,4 ; 11,8] | 18,5 ms [17,8 ; 19,5] | 2,9 ms | 30,6 ms [30,3 ; 49,0] |
| + objets de texte gardés selon leurs mots | 11,3 ms [11,1 ; 11,4] | 11,4 ms [11,0 ; 11,8] | 2,8 ms | |
| + rangées de l'écran gardées | 9,5 ms [9,4 ; 10,0] | 9,2 ms [9,1 ; 9,7] | 0,7 ms | 32,6 ms [31,1 ; 41,0] |
| + couleurs en chunks | 9,1 ms [9,0 ; 9,2] | 9,2 ms [9,0 ; 9,4] | 0,7 ms | 34,5 ms [31,7 ; 55,1] |
| cette version | 9,2 ms [9,0 ; 9,7] | 9,1 ms [8,9 ; 9,5] | 0,7 ms | 30,0 ms [29,7 ; 36,9] |

La deuxième ligne a été mesurée dans une série à elle, avant que Cesia change ses recherches cet après-midi-là, à côté de
11,4 ms [11,4 ; 12,0] et 18,6 ms [18,2 ; 18,9] pour la version d'avant. Une ligne défilée coûte maintenant ce que coûte une
touche, 9,1 ms, 110 lignes par seconde : l'objectif de 60 est atteint, là où il ne l'était pas avant (54 par seconde). Où est
passé le temps, et ce qui a changé :

- **Le shaping.** SDL3_ttf fait le shaping d'un texte (le calcul des glyphes de la police et de leurs places), avec
  HarfBuzz, la première fois qu'il est dessiné avec de nouveaux mots. Ses objets de texte appartenaient à des places dans
  l'ordre de la frame : quand chaque ligne montait d'une rangée, presque chaque objet recevait de nouveaux mots et repassait
  par le shaping, 227 des 232 textes d'une frame défilée, environ 32 µs chacun. Gardés selon leurs mots, ils ne passent
  qu'une fois par le shaping, et une ligne défilée ne fait le shaping que des mots de la ligne qui entre : la frame d'un
  défilement, 14,6 → 7,9 ms.
- **La vue.** Elle lisait chaque ligne de l'écran dans la rope, 55 lectures, et colorait chacune à nouveau ; les rangées
  gardées par [view.Follow] épargnent les deux : 2,9 → 0,7 ms pour une touche.
- **Ce qui reste** est la frame du software renderer de SDL, environ 7,8 ms : le raster (le calcul de chaque pixel) de toute
  la fenêtre de 1920 sur 1080, 8,3 MB de pixels, à chaque frame. Une vraie fenêtre dessine avec la carte graphique : voir
  plus bas.
- Le premier saut à la ligne 19 000 lit une fois l'état des couleurs de chaque ligne au-dessus d'elle : 30,0 ms contre 30,6
  avant. Le gate ne chronomètre là que `view.FollowState`, qui, depuis que les rangées sont gardées, fait aussi les tokens du
  premier écran, 1 à 2 ms que la vue ne fait plus ; les étapes entre les deux ont mesuré de 32,6 à 35,0 ms, avec des
  intervalles qui montent jusqu'à 41 à 58 ms : le gate fait un seul saut par exécution, un seul échantillon, là où une
  touche ou un défilement est la médiane de 300.

Le même gate dans une vraie fenêtre Wayland, avec OpenGL : le compositor de GNOME, `mutter --headless --wayland --no-x11
--virtual-monitor 1920x1080`, SDL sans libdecor, et le llvmpipe de Mesa, qui dessine l'OpenGL avec le processeur, car la
carte graphique de cette machine n'est pas joignable depuis le compositor headless, $n = 7$ :

| Version | Un caractère tapé | Une ligne défilée | Sa frame |
|---|---|---|---|
| avant, b2ab23f | 5,3 ms [5,1 ; 5,8] | 11,9 ms [11,4 ; 13,4] | 1,3 ms, 7,8 ms |
| + les trois étapes de la frame, jusqu'aux couleurs en chunks | 2,6 ms [2,5 ; 3,2] | 2,5 ms [2,4 ; 2,8] | 1,1 ms, 1,3 ms |
| cette version | 2,6 ms [2,6 ; 3,2] | 2,6 ms [2,5 ; 3,1] | 1,1 ms, 1,3 ms |

À côté des autres, chacun chronométrant sa propre touche et sa propre ligne défilée avec son redessin, à l'intérieur du
programme, dans un terminal de tmux, sur le texte du gate écrit dans un fichier, $n = 7$, les trois chacun à son tour dans
une série à eux, le même après-midi :

| Éditeur | Un caractère tapé à la ligne 19 000 | Une ligne défilée |
|---|---|---|
| Cemacs, OpenGL | 2,6 ms [2,6 ; 3,2] | 2,6 ms [2,5 ; 3,1] |
| Cemacs, software renderer de SDL | 9,2 ms [9,0 ; 9,7] | 9,1 ms [8,9 ; 9,5] |
| GNU Emacs 31.1, `(redisplay t)` | 1,06 ms [1,04 ; 1,08] | 1,51 ms [1,49 ; 1,60] |
| Neovim 0.12.6, `redraw` | 0,045 ms [0,042 ; 0,063] | 0,020 ms [0,018 ; 0,030] |
| Vim 9.2, `redraw` | 0,059 ms [0,056 ; 0,068] | 0,052 ms [0,051 ; 0,083] |

La même chose sur une échelle logarithmique, où chaque puissance de dix prend la même longueur ; GL est Cemacs avec
OpenGL, CPU avec le software renderer de SDL :

```cesia allow=read,write
keyed = plot.Of([plot.Points([x - 0.1 for x in 1..5], [2.6, 9.2, 1.06, 0.045, 0.059], label = "character"),
  plot.Points([x + 0.1 for x in 1..5], [2.6, 9.1, 1.51, 0.020, 0.052], label = "line", shape = "square")],
  title = "A key or a scrolled line, with its redraw: ms", y = "milliseconds (log scale)", yscale = "log",
  xticks = 1..5, xlabels = ["Cemacs, GL", "Cemacs, CPU", "Emacs", "Neovim", "Vim"], size = [640, 360])
plot.Save(keyed, "performance-keys.svg") -->
```

Les autres gagnent encore, et de loin pour Vim et Neovim : ils écrivent les quelques cases d'un terminal qui ont changé, en
C, et le terminal, un autre programme, dessine les pixels, ce que leur temps ne compte pas ; l'interface de terminal de
Neovim est même un processus à part. Emacs, dans un terminal lui aussi, compare les rangées qu'il veut avec celles de
l'écran, n'envoie que ce qui diffère, et trouve la façon la moins chère de décaler ses lignes par programmation dynamique,
dans son `src/scroll.c`, la méthode du redisplay de Gosling de 1981. Cemacs fait lui-même le shaping et dessine les pixels,
la frame entière à chaque événement. Une frame de l'écran dure 16,7 ms à 60 Hz : chacun de ces temps, les cinq, tombe dans
la même frame, et l'œil ne peut pas les distinguer. Le temps honnête d'une touche jusqu'à l'écran demande une caméra, ou un
outil qui regarde l'écran comme Typometer, et aucun n'a été employé.

### Une touche dans un grand fichier

Un caractère tapé à la ligne du milieu, 1 416 745, du fichier de 99,9 MB, sans dessin pour Cemacs : 100 touches, chacune
suivie de `view.FollowState` et `view.View`, comme le font la mise à jour et la vue, les couleurs d'abord lues jusqu'à
l'écran ; les autres avec leur redessin, $n = 7$, les versions de Cemacs chacune à son tour, et les autres dans une série à
eux :

| Éditeur | Médiane des médianes des exécutions | La pire touche des exécutions |
|---|---|---|
| Cemacs | 1,57 ms [1,41 ; 1,97] | 2,45 ms [2,23 ; 4,17] |
| Cemacs, avec seulement les couleurs en chunks | 1,37 ms [1,20 ; 1,96] | 2,28 ms [1,65 ; 3,59] |
| Cemacs d'avant, b2ab23f | 43,7 ms [40,8 ; 48,0] | 92,5 ms [70,9 ; 100,1] |
| GNU Emacs 31.1 | 1,05 ms [1,04 ; 1,10] | 23,3 ms [22,9 ; 23,3] |
| Neovim 0.12.6 | 0,042 ms [0,042 ; 0,053] | 0,25 ms [0,23 ; 0,33] |
| Vim 9.2 | 0,057 ms [0,052 ; 0,060] | 0,12 ms [0,09 ; 0,14] |

La même chose sur une échelle logarithmique ; chunks est Cemacs avec seulement les couleurs en chunks, before est
b2ab23f :

```cesia allow=read,write
large = plot.Of([plot.Points([x - 0.1 for x in 1..6], [1.57, 1.37, 43.7, 1.05, 0.042, 0.057], label = "median"),
  plot.Points([x + 0.1 for x in 1..6], [2.45, 2.28, 92.5, 23.3, 0.25, 0.12], label = "worst", shape = "square")],
  title = "A key at line 1,416,745 of 99.9 MB: ms", y = "milliseconds (log scale)", yscale = "log",
  xticks = 1..6, xlabels = ["Cemacs", "chunks", "before", "Emacs", "Neovim", "Vim"], size = [640, 360])
plot.Save(large, "performance-large.svg") -->
```

Les couleurs gardaient l'état au début de chaque ligne dans une seule liste plate, coupée et prolongée par des copies à
chaque modification : à la ligne 1,4 million, deux copies de 1,4 million d'états, 22 MB de garbage (de mémoire que plus rien
n'emploie), à chaque touche. En chunks de 1 024 lignes, une modification copie la liste de 1 384 chunks et un chunk :
[À l'intérieur de Cemacs](internals.md#les-couleurs). La taille du fichier ne compte plus : la touche coûte à peu près ce
qu'elle coûte à la ligne 19 000 du gate sans son dessin, et les deux lignes de Cemacs diffèrent de moins que leurs
intervalles. La touche médiane d'Emacs fait environ les deux tiers de celle de Cemacs, et sa pire touche dix fois la pire de
Cemacs ; Vim et Neovim, qui changent une ligne de leur memline et écrivent quelques cases du terminal, restent 30 fois plus
rapides.

### Une touche sur une très longue ligne

Une touche sur une ligne de 100 KB et d'un mégaoctet dans un fichier de Cesia, après son premier caractère, en son milieu et
à sa fin : `press.Press` de la touche, qui suit l'écran, puis `view.View`, depuis le même état à chaque fois, dans une
fenêtre de 800 sur 600, 90 colonnes ; $n = 21$, cette version et la version d'avant, `main` à 48311e8, chacune à son tour.
`hello` est cinq lettres tapées. La ligne est un seul mot, `a` répété puis ` b`, comme une data URI (un fichier entier écrit
dans une adresse), ou du code, `f(a, "b c", 12) + x.y (* z *) ` répété, comme un fichier minifié (du code dont on a enlevé
les espaces et les fins de ligne). La version d'avant n'a pu prendre la ligne de code qu'une fois, à 100 KB seulement : une
touche à sa fin y prenait 21 s, et le temps croît comme le carré de la ligne. Médianes en millisecondes, avant →
maintenant ; la plus lente des 21 exécutions reste sous 1,2 fois la médiane, sauf quelques-unes qui vont jusqu'à 1,6 fois :

| Ligne, endroit | `C-e` | `x` | backspace | `hello` |
|---|---|---|---|---|
| un mot de 100 KB, début | 41,3 → 9,3 | 113 → 3,2 | 2,8 → 1,1 | 571 → 12,3 |
| un mot de 100 KB, milieu | 41,1 → 8,6 | 22,7 → 7,1 | 21,7 → 5,4 | 111 → 31,4 |
| un mot de 100 KB, fin | 1,0 → 0,5 | 43,7 → 10,2 | 43,3 → 11,2 | 216 → 50,7 |
| un mot de 1 MB, début | 490 → 81,8 | 1 344 → 19,6 | 11,2 → 12,0 | 6 853 → 89,6 |
| un mot de 1 MB, milieu | 499 → 79,6 | 247 → 55,0 | 245 → 53,1 | 1 186 → 260 |
| un mot de 1 MB, fin | 10,9 → 6,4 | 478 → 88,6 | 477 → 89,5 | 2 394 → 427 |
| du code de 100 KB, début | 22 302 → 18,1 | 143 → 10,1 | 75,2 → 9,3 | 644 → 46,8 |
| du code de 100 KB, milieu | 21 124 → 21,7 | 5 196 → 18,9 | 5 163 → 19,2 | 26 164 → 88,6 |
| du code de 100 KB, fin | 3,8 → 0,6 | 20 934 → 26,2 | 21 501 → 25,6 | 107 533 → 128 |
| du code de 1 MB, début | 167 | 84,3 | 77,1 | 410 |
| du code de 1 MB, milieu | 167 | 163 | 160 | 797 |
| du code de 1 MB, fin | 6,3 | 238 | 239 | 1 197 |

Le backspace au début d'une ligne d'un mégaoctet a pris 12,3, 13,1 et 12,3 ms avant et 11,8, 12,5 et 12,0 maintenant dans
trois autres séries de 41 exécutions : le même temps. Ce qui a changé, dans
[À l'intérieur de Cemacs](internals.md#les-couleurs) :

- Le lexer faisait un texte de chaque caractère de la ligne, 0,2 s pour un mégaoctet avant le premier token, et joignait
  chaque mot ordinaire au précédent par une copie de la liste des tokens et des mots : une ligne de code coûtait le carré de
  ses mots. Il parcourt maintenant les octets, et coupe une seule slice (un morceau du texte) pour une suite de mots
  ordinaires.
- L'écran ne fait que les tokens de ses propres colonnes, depuis l'octet où commence la première : la ligne d'avant est
  traversée par ses commentaires et ses textes, chacun cherché en code natif, et son code n'est pas lu. À la fin du
  mégaoctet de code, les 64 500 commentaires et textes d'avant l'écran prennent 147 ms ; l'état à la fin de la ligne, pour
  les lignes en dessous, 63 ms ; le reste est la touche et sa frame. Un mot d'un mégaoctet se parcourt un octet à la fois,
  65 ms : un appel de [text.Byte] coûte 56 ns, le plancher d'un parcours par octets en Cesia.
- L'état à la fin d'une ligne, [color.StateAfter], cherchait à nouveau depuis chaque texte une barre oblique inverse qu'une
  ligne de code n'avait pas, en relisant chaque fois le reste de la ligne : 6,9 s pour le mégaoctet de code, 63 ms
  maintenant.
- Une lettre tapée au début d'une ligne coupait toute la ligne en caractères, pour savoir si son premier mot la déplace :
  elle lit maintenant le début de la ligne, 1 344 ms → 19,6 ms sur la ligne d'un mégaoctet.

Sur un fichier de lignes ordinaires, rien n'est plus lent : les tokens des 1 065 lignes de `core/view/view.ce` prennent 11,1
et 11,5 ms au lieu de 28,7 et 29,3, une touche à sa ligne 500 avec sa vue 0,5 à 2,9 ms dans les deux versions, et à la ligne
19 000 du texte du gate, une touche tapée avec sa vue 1,55 ms dans les deux (trois séries de 301), une ligne qui défile
2,2 ms au lieu de 2,9.

La rangée d'une ligne à l'écran garde maintenant aussi les stops de sa traversée,
[À l'intérieur de Cemacs](internals.md#les-couleurs), si bien qu'une touche à l'extrémité d'une ligne de code ne traverse que
ce qui suit le dernier stop avant sa modification. Les touches du tableau ci-dessus sur les lignes de code, cette version et
`main` à 02a2baf chacune à son tour, $n = 21$, médianes en millisecondes, avant → maintenant ; les autres lignes et endroits
prennent ce qu'ils prenaient :

| Ligne, endroit | `C-e` | `x` | backspace | `hello` |
|---|---|---|---|---|
| du code de 100 KB, fin | 0,5 → 0,6 | 25,7 → 15,7 | 25,5 → 15,6 | 125 → 75,0 |
| du code de 1 MB, début | 165 → 169 | 83,6 → 80,7 | 75,6 → 76,8 | 404 → 398 |
| du code de 1 MB, milieu | 168 → 96,8 | 162 → 91,3 | 160 → 90,9 | 797 → 447 |
| du code de 1 MB, fin | 6,3 → 7,5 | 242 → 93,4 | 238 → 98,0 | 1 182 → 452 |

`C-e` à la fin, là où le curseur est déjà, prend 7,3 à 7,7 ms avant et 7,3 à 7,8 maintenant quand on le mesure seul, trois
séries de 41 chacune à son tour : le même temps. Au milieu, `C-e` traverse depuis le dernier stop de la rangée qu'il quitte.
À la fin du mégaoctet de code, ce qu'une lettre prend encore est l'état à la fin de la ligne, pour les lignes en dessous,
63 ms, les 64 KB au plus traversés depuis le dernier stop, et la touche et sa frame. Sur un fichier de 99,9 MB fait de lignes
d'un mégaoctet de code, les 28 rangées de l'écran gardent 392 stops, 36 KB, moins de 0,01 % des 595 MB que le processus
occupe après 20 lettres tapées là, 644 MB avec la version d'avant.

Enter, Tab, `C-j` et `end` tapés sur des lignes des deux mêmes sortes, indentées de deux espaces dans un bloc, `if a`
au-dessus d'elles et `end` en dessous, pour que `end` déplace sa ligne et qu'Enter et Tab lisent le bloc ; mesurés comme les
touches ci-dessus, cette version et `main` à 02a2baf chacune à son tour, $n = 21$, médianes en millisecondes, avant →
maintenant :

| Ligne, endroit | Enter | Tab | `C-j` | `end` |
|---|---|---|---|---|
| un mot de 100 KB, début | 79,2 → 10,2 | 17,4 → 9,9 | 0,5 → 0,5 | 18,4 → 14,7 |
| un mot de 100 KB, milieu | 72,1 → 10,7 | 17,6 → 10,0 | 0,5 → 0,5 | 19,5 → 20,0 |
| un mot de 100 KB, fin | 62,2 → 11,0 | 21,7 → 14,1 | 0,5 → 0,5 | 33,3 → 30,2 |
| un mot de 1 MB, début | 1 065 → 86,9 | 174 → 88,5 | 5,2 → 5,3 | 159 → 115 |
| un mot de 1 MB, milieu | 930 → 91,0 | 169 → 84,7 | 5,0 → 5,5 | 158 → 155 |
| un mot de 1 MB, fin | 813 → 89,9 | 193 → 95,2 | 5,0 → 5,4 | 267 → 255 |
| du code de 100 KB, début | 133 → 9,4 | 62,7 → 39,9 | 0,5 → 0,5 | 83,1 → 27,8 |
| du code de 100 KB, milieu | 147 → 28,9 | 63,6 → 39,4 | 0,5 → 0,5 | 52,8 → 52,3 |
| du code de 100 KB, fin | 116 → 46,0 | 63,9 → 39,4 | 0,5 → 0,5 | 76,3 → 45,7 |
| du code de 1 MB, début | 1 540 → 80,1 | 581 → 374 | 5,4 → 5,4 | 757 → 250 |
| du code de 1 MB, milieu | 1 625 → 269 | 577 → 373 | 5,7 → 5,3 | 478 → 268 |
| du code de 1 MB, fin | 1 279 → 436 | 581 → 366 | 5,3 → 5,2 | 705 → 268 |

`C-j` n'avait pas de commande dans Cemacs lors de cette mesure, avant de devenir celle d'Enter, comme dans Emacs : c'était le suivi de l'écran et la frame d'une touche qui ne change rien. Sur les lignes
d'un mégaoctet, c'est la médiane de cinq autres séries de 41, chacune à son tour, car les séries de 21 avaient des exécutions
de 3 ms et de 6 ms dans les deux versions ; au milieu et à la fin du mot d'un mégaoctet, il prend 0,4 à 0,5 ms de plus dans
chacune des cinq. Ce qui a changé, dans
[À l'intérieur de Cemacs](internals.md#lindentation) :

- Enter découpait la ligne en ses caractères, un texte chacun, pour la couper au curseur, et les relisait pour la place de
  la nouvelle ligne : 1,5 s sur le mégaoctet de code. Il coupe maintenant la ligne à l'octet du curseur et la lit par ses
  octets, et la place de la nouvelle ligne ne lit que ses deux premiers tokens. Ce qui reste au début de la ligne de code est
  l'état des couleurs à la fin de la ligne, qui descend, 63 ms ; au début du mot, son premier token, un nom d'un mégaoctet,
  parcouru un octet à la fois. Avant le curseur, l'indentation lit la ligne entière, pour les parenthèses, textes et
  commentaires ouverts là et les blocs que la ligne ouvre et ferme : à la fin du mégaoctet de code, ses 233 000 tokens
  prennent 0,3 s, à environ 300 ns l'octet, et les blocs 0,08 s.
- Tab lisait son statement deux fois quand le curseur était au bout d'un mot, une fois pour savoir s'il fallait le
  compléter, et par ses caractères ; une seule fois maintenant, par ses octets. Il lit le statement entier où que soit le
  curseur, car `cesia fmt` place un statement comme un tout : 0,37 s sur le mégaoctet de code. Sur une ligne de 10 000 if,
  chaque if cherchait les flèches dans le reste de la ligne, des secondes ; la ligne n'est plus parcourue qu'une fois.
- `end` : chaque lettre tapée dans les premières colonnes d'une ligne lisait tous les caractères du reste de la ligne, deux
  fois, pour savoir si son premier mot déplace la ligne ; elle ne les lit plus que jusqu'à ses espaces et six caractères. À
  la fin de la ligne de code, les lettres prennent ce que les lettres y prennent, ci-dessus.

À la ligne 500 de `core/view/view.ce`, à sa première colonne et à sa dixième, trois séries de 41 chacune à son tour, Enter
prend 1,0 à 1,1 ms, Tab 1,0 à 1,2 ms, `C-j` 0,5 ms et `end` 1,6 à 2,0 ms, dans les deux versions ; `x` et backspace 0,8 à 0,9
ms, `C-e` 0,5 ms et `hello` 2,5 à 2,6 ms, dans les deux aussi. Les tokens de ses 1 065 lignes prennent 11,2 à 11,4 ms avant et
11,4 à 11,6 maintenant dans ces séries, et 11,4 à 11,8 ms dans les deux versions sur trois séries de 201 des tokens seuls.

Les couleurs gardent maintenant des stops pour l'état à la fin d'une longue ligne aussi, [À l'intérieur de
Cemacs](internals.md#les-couleurs) : après une touche, l'état dont partent les lignes sous la ligne se lit depuis le dernier
stop avant la modification, là où la ligne entière était relue. Les touches sur la ligne d'un mégaoctet de code dans un bloc,
comme dans le tableau ci-dessus, `x` et backspace aussi, cette version et `main` à 03e7a09 chacune à son tour, $n = 21$, trois
séries, le milieu de leurs médianes en millisecondes, avant → maintenant :

| Endroit sur le code de 1 MB | `x` | backspace | `end` | Enter | Tab |
|---|---|---|---|---|---|
| début | 80,3 → 80,5 | 75,7 → 76,0 | 244 → 245 | 80,6 → 16,5 | 377 → 376 |
| milieu | 94,0 → 66,1 | 94,0 → 65,5 | 278 → 191 | 267 → 238 | 374 → 375 |
| fin | 94,8 → 27,1 | 94,9 → 27,2 | 279 → 74,6 | 443 → 379 | 374 → 374 |

À l'extrémité, l'état à la fin de la ligne lit au plus 64 KB, 2,5 ms au lieu de 67, et les stops de la rangée et ceux des
couleurs sont regardés depuis le premier et le dernier, qui tient là : deux slices (des copies d'un morceau) de la ligne au
lieu de quatre. Ce qu'une lettre y prend maintenant est la traversée de la rangée depuis son dernier stop, la touche et sa
frame. Enter au début descend la ligne telle qu'elle est, et ses stops tiennent : 16,5 ms au lieu de 80,6. Au milieu, l'état
à la fin lit la moitié de la ligne après la modification. Au début, une lettre et backspace changent les premiers octets de
la ligne, et `end` et Tab la déplacent, donc aucun stop ne tient et la ligne est lue entière pour l'état à sa fin, comme
avant ; Enter et Tab à l'extrémité sont l'indentation, qui lit la ligne entière.

Sur un fichier de lignes usuelles rien n'est plus lent : à la ligne 500 de `core/view/view.ce`, les touches des deux tableaux
prennent ce qu'elles prenaient, 0,5 à 2,5 ms, et les tokens de ses lignes 11,8 à 12,2 ms dans les deux versions. Les états de
45 650 lignes de Cesia, lus par [color.ColoredTo] sans aucun de connu, comme un saut à la fin d'un grand fichier les lit,
prennent 60 à 62 ms au plus rapide dans les deux versions, les deux modules dans un même processus chacun à son tour ;
[color.StateAfter] seul sur chacune prend 2 à 3 % de plus, un appel de plus, et seul un écran dont les couleurs sont devinées
lit ses lignes avec lui. Sur le fichier de 99,9 MB de lignes d'un mégaoctet de code, les couleurs gardent une ligne, avec son
texte, et 14 stops : le processus occupe 562 MB après 20 lettres à l'extrémité de sa ligne 50, 589 MB avec la version d'avant,
car chaque lettre laissait derrière elle une lecture de la ligne entière.

Le lexer des couleurs, l'indentation et `M-f` sautent maintenant en code natif le reste d'un nom ou d'une suite d'espaces,
après son premier octet ou ses deux premiers, avec [text.ByteFindAny], et traversent un texte par une seule recherche native
de ses guillemets et barres obliques inverses, [À l'intérieur de Cemacs](internals.md#les-couleurs). Les touches des
tableaux ci-dessus sur les deux lignes d'un mégaoctet dans un bloc, cette version et `main` à f87d2fd chacune à son tour,
$n = 21$, trois séries, le milieu de leurs médianes en millisecondes, avant → maintenant :

| Ligne, endroit | `x` | backspace | `end` | Enter | Tab |
|---|---|---|---|---|---|
| un mot de 1 MB, début | 15,4 → 15,7 | 11,5 → 10,6 | 117 → 46,2 | 83,1 → 15,8 | 84,5 → 16,9 |
| un mot de 1 MB, milieu | 54,6 → 21,7 | 54,0 → 21,0 | 159 → 59,2 | 87,7 → 20,7 | 85,9 → 17,3 |
| un mot de 1 MB, fin | 90,1 → 23,4 | 90,0 → 23,6 | 264 → 66,3 | 90,4 → 22,8 | 97,6 → 30,2 |
| code de 1 MB, début | 76,0 → 68,6 | 71,9 → 64,5 | 228 → 208 | 15,5 → 15,2 | 349 → 325 |
| code de 1 MB, milieu | 63,5 → 58,2 | 62,4 → 56,9 | 184 → 167 | 220 → 205 | 350 → 325 |
| code de 1 MB, fin | 26,7 → 26,1 | 27,0 → 25,6 | 73,0 → 70,7 | 353 → 332 | 349 → 329 |

Sur le mot, l'écran montre ses dernières colonnes, et le lexer lit le mot depuis son début pour savoir où commencent les
tokens qui y sont, car un nom n'a pas d'endroit en son milieu d'où partir : un octet à la fois, 66 ms pour un mégaoctet, en
code natif maintenant, 2,1 ms avec le reste de sa rangée. L'indentation lit le mot en 1,0 ms au lieu de 83, si bien qu'Enter
et Tab y prennent ce que prennent la touche et sa frame. `x` et backspace au début du mot prennent ce qu'ils prenaient, car
ils n'ont jamais parcouru le mot un octet à la fois. Sur le code, les 233 000 tokens de la ligne, de quatre octets chacun en
moyenne, se lisent un par un comme avant, et une suite de quelques octets gagne peu : les touches prennent jusqu'à 10 % de
moins, grâce aux noms et aux espaces de plus de deux octets et aux textes. `C-a` puis `M-f` à travers le mot, avec leur suivi
de l'écran, prennent 19,6 ms au lieu de 303 ; `C-a` seul prenait 3,4 ms avant et 4,3 maintenant dans ces séries, mesuré après
`M-f` dans le même processus, et 4,1 à 4,6 ms dans les deux versions mesuré seul, deux séries de 41 chacune à son tour.

Sur un fichier de lignes usuelles rien n'est plus lent : à la ligne 500 de `core/view/view.ce`, à sa première colonne et à
sa dixième, Enter, Tab, `C-j` et `end` prennent 0,7 à 1,8 ms, et `x`, backspace, `C-e` et `hello` 0,5 à 2,4 ms, dans les deux
versions ; les tokens de ses 1 115 lignes prennent 10,9 ms au lieu de 11,5, et les états de 47 149 lignes de Cesia, lus par
[color.ColoredTo] sans aucun de connu, 54,8 ms au lieu de 58,9, et par [color.StateAfter] sur chaque ligne 45,3 au lieu de
49,3.

### Enter et Tab dans un fichier de Cesia

Une touche dans un fichier de Cesia, sans dessin : [commands.Update] de la touche, qui lance sa commande puis
[view.FollowState], depuis le même état à chaque fois, les couleurs de l'écran exactes ; 15 touches par exécution, deux
exécutions de cette version et deux de la version d'avant, `main` à 65ec91c, chacune à son tour, $n = 30$. La version
d'avant indentait une nouvelle ligne comme la ligne du dessus et tapait deux espaces avec Tab. `small.ce` est
`core/commands/commands.ce`, 52 KB ; `big100.ce`, les fichiers de Cesia mis bout à bout, 100,5 MB, 2,47 millions de lignes ;
la ligne est un statement (une instruction) dans le corps d'une fonction.

| Fichier, ligne | Enter, avant | Enter | Enter à nouveau sur la nouvelle ligne, avant et maintenant | Tab, avant : deux espaces | Tab | Une lettre tapée, avant et maintenant |
|---|---|---|---|---|---|---|
| `small.ce`, 692 | 0,712 ms [0,469 ; 0,876] | 0,734 ms [0,701 ; 0,819] | 0,291 et 0,323 ms | 0,616 ms [0,367 ; 0,692] | 0,677 ms [0,651 ; 0,695] | 0,585 et 0,451 ms |
| `small.ce`, 1 375, près de sa fin | 0,299 ms [0,290 ; 0,313] | 0,596 ms [0,579 ; 0,605] | 0,193 et 0,228 ms | 0,265 ms [0,258 ; 0,275] | 0,553 ms [0,537 ; 0,568] | 0,265 et 0,292 ms |
| `big100.ce`, 1 237 251 | 0,551 ms [0,536 ; 0,562] | 0,832 ms [0,812 ; 0,859] | 0,305 et 0,358 ms | 0,468 ms [0,452 ; 0,484] | 0,790 ms [0,779 ; 0,810] | 0,435 et 0,500 ms |
| `big100.ce`, 2 474 497 | 0,449 ms [0,439 ; 0,471] | 0,660 ms [0,654 ; 0,694] | 0,352 et 0,415 ms | 0,407 ms [0,386 ; 0,425] | 0,499 ms [0,488 ; 0,522] | 0,393 et 0,447 ms |

La place d'une ligne coûte de 0,1 à 0,3 ms de plus que la copie de l'indentation de la ligne du dessus : la lecture depuis
l'anchor (la ligne à la marge, plus haut, d'où la lecture part à coup sûr), les lignes de la fonction au-dessus du curseur.
Enter à nouveau sur la nouvelle ligne repart de la lecture que le premier Enter a gardée, et coûte de 0,03 à 0,06 ms de plus
qu'avant. Une lettre tapée vérifie si elle forme un mot qui déplace la ligne : au début d'une ligne seulement, si bien qu'au
milieu d'une ligne elle coûte de 0,03 à 0,06 ms de plus. La taille du fichier ne compte pas : une ligne se lit depuis son
anchor, quelques lignes plus haut.

À côté d'Emacs et de Neovim, qui n'ont pas de mode pour Cesia, sur des fichiers Python d'à peu près les mêmes tailles :
`small.py`, le `argparse.py` de Python, 107 KB, et `big100.py`, la bibliothèque standard de Python mise bout à bout,
104,7 MB ; un statement dans le corps d'une fonction, au milieu du fichier et à sa fin ; le python-mode d'Emacs 31.1,
`newline-and-indent` et `indent-for-tab-command`, en batch (lancé par un script, sans écran), et le `A<CR>` et le `==` de
Neovim 0.12.6, son indentation de Python, `python#GetIndent()`, en headless (sans écran), chacun depuis le même état encore
et encore, un premier appel pour le chauffer, $n = 30$. Leurs nombres n'ont pas de redessin ; ceux de Cemacs comprennent le
suivi de l'écran.

| Fichier, endroit | Cemacs, Enter | Emacs, Enter | Emacs, Tab | Neovim, Enter | Neovim, `==` |
|---|---|---|---|---|---|
| petit, milieu | 0,734 ms [0,701 ; 0,819] | 0,197 ms [0,191 ; 0,211] | 0,148 ms | 18,8 ms [18,2 ; 19,2] | 18,3 ms |
| petit, fin | 0,596 ms [0,579 ; 0,605] | 0,290 ms [0,283 ; 0,328] | 0,248 ms | 19,1 ms [18,9 ; 19,5] | 16,0 ms |
| 100 MB, milieu | 0,832 ms [0,812 ; 0,859] | 201 ms [200 ; 205] | 218 ms | 3,78 ms [3,70 ; 3,86] | 3,49 ms |
| 100 MB, fin | 0,660 ms [0,654 ; 0,694] | 409 ms [406 ; 411] | 441 ms | 15,8 ms [15,2 ; 16,6] | 15,5 ms |

Emacs gagne sur le petit fichier, deux à quatre fois plus rapide que Cemacs, sans redessin dans son nombre. Dans le fichier
de 100 MB, sa touche coûte de 0,2 à 0,4 s, d'autant plus que la ligne est loin dans le fichier, et sa première touche de 5 à
10 s, le temps que les états de son parser (la partie qui lit la structure du code), `syntax-ppss`, soient lus depuis le
début du fichier. L'indentation de Python de Neovim, une fonction en Vimscript qui remonte jusqu'à 50 lignes pour trouver la
parenthèse où se trouve une ligne, et teste les couleurs de la syntaxe à chaque parenthèse qu'elle rencontre, coûte de 3,5 à
19 ms par touche ; ses modifications simples coûtent 0,02 ms. La touche de Cemacs coûte moins d'une milliseconde à toutes
les tailles : sa lecture part de l'anchor, la ligne à la marge au-dessus.

### La completion

Tab au bout d'un mot dans un fichier de Cesia, [Édition](editing.md#la-completion), mesuré comme les touches ci-dessus, depuis
le même état à chaque fois : une nouvelle ligne ouverte dans une fonction et un début de mot tapé dessus, `s`, `co` ou
`val` ; $n = 30$, deux exécutions de cette version et de la version d'avant, chacune à son tour. Avant, Tab tapait deux
espaces.

| Fichier, début | Mots | Tab qui ouvre la liste | Tab, avant | `C-n` | Tab qui met le mot | Une lettre, la liste ouverte | Le premier Tab |
|---|---|---|---|---|---|---|---|
| `small.ce`, `s` | 100 | 4,47 ms [2,98 ; 5,24] | 0,25 ms | 0,21 ms | 0,40 ms | 1,49 ms | 14,3 ms |
| `small.ce`, `co` | 40 | 0,81 ms [0,79 ; 0,83] | 0,25 ms | 0,14 ms | 0,30 ms | 0,63 ms | 8,8 ms |
| `small.ce`, `val` | 3 | 0,69 ms [0,64 ; 0,70] | 0,22 ms | 0,14 ms | 0,31 ms | 0,59 ms | 8,7 ms |
| `big100.ce`, `s` | 100 | 3,66 ms [3,61 ; 3,75] | 0,26 ms | 0,16 ms | 0,47 ms | 1,11 ms | 10,4 ms |
| `big100.ce`, `co` | 74 | 1,43 ms [1,39 ; 1,47] | 0,29 ms | 0,15 ms | 0,42 ms | 0,85 ms | 8,8 ms |
| `big100.ce`, `val` | 6 | 1,16 ms [1,04 ; 1,23] | 0,27 ms | 0,18 ms | 0,49 ms | 0,83 ms | 8,5 ms |

L'essentiel d'une completion est de trouver les mots : chaque endroit où le début tapé commence un mot, dans les 128 KB
autour du curseur, trouvé par [text.ByteFind], et le mot lu après lui ; un début d'une seule lettre, trouvé à un millier
d'endroits, coûte donc le plus. Une lettre tapée pendant que la liste est ouverte trouve à nouveau les mots pour le début
plus long. Le premier Tab d'une session lit aussi les noms de Cesia, [complete.Names], de 8 à 10 ms, une seule fois. Une
lettre tapée sans liste coûte ce qu'elle coûtait avant, à 0,03 ms près.

À côté d'Emacs et de Neovim, sur les fichiers Python de l'indentation ci-dessus, à la ligne du milieu : le
`dabbrev--find-all-expansions` d'Emacs 31.1, les mots de tout le buffer que liste `dabbrev-completion`, et `dabbrev-expand`,
`M-/`, qui met le mot le plus proche en place sans liste ; le `o`, le début et `Ctrl-N` de Neovim 0.12.6, sa completion des
mots de ses buffers, avec l'indentation de Python coupée, puisqu'elle coûte plus que la completion ; $n = 30$, et $n = 3$
pour Emacs et 7 pour Neovim dans le fichier de 100 MB.

| Fichier, début | Cemacs, Tab | Emacs, chaque mot | Emacs, `M-/` | Neovim, `Ctrl-N` |
|---|---|---|---|---|
| petit, `s` | 4,47 ms [2,98 ; 5,24] | 15,3 ms [15,0 ; 26,4] | 0,035 ms | 2,49 ms [2,46 ; 2,55] |
| petit, `co` | 0,81 ms [0,79 ; 0,83] | 4,07 ms [4,00 ; 4,12] | 0,114 ms | 1,51 ms [1,15 ; 1,85] |
| petit, `val` | 0,69 ms [0,64 ; 0,70] | 2,91 ms [2,76 ; 3,05] | 0,040 ms | 0,63 ms [0,62 ; 0,65] |
| 100 MB, `co` | 1,43 ms [1,39 ; 1,47] | 23,2 s | 0,147 ms | 948 ms [918 ; 995] |
| 100 MB, `val` | 1,16 ms [1,04 ; 1,23] | 13,2 s | 0,227 ms | 379 ms [348 ; 477] |

Neovim gagne sur un début d'une lettre, 2,5 ms contre 4,5, et est aussi rapide sur trois ; le `M-/` d'Emacs, qui ne cherche
qu'un seul mot, gagne partout. Dans le fichier de 100 MB, Emacs et Neovim lisent tout le buffer, et trouvent donc plus de
mots, 686 pour `co` là où Cemacs offre ses 100 premiers pris dans 128 KB, mais ils prennent de 0,4 à 23 s ; le Tab de Cemacs
reste sous 1,5 ms.

#### Les noms des packages

Avec l'index des noms des packages, Tab classe aussi les noms que le fichier a, et ceux des packages du projet et de std/,
chacun avec son package et la première ligne de sa documentation : [Les noms des
packages](editing.md#les-noms-des-packages). Mesuré dans un seul processus par `bench/tab.ce`, Tab 30 fois depuis le même
état, les noms de Cesia lus avant, sur deux fichiers de Cemacs, `src/project/project.ce` (53 lignes, 9 use) et
`core/commands/commands.ce` (1 885 lignes, 18 use), une nouvelle ligne ouverte dans une fonction : la version d'avant sur le
Cesia d'avant les imports par nom ; celle-ci sans l'index, comme avant qu'il soit fait ou hors d'un projet ; et celle-ci
avec l'index de l'app des factures de Centauri, 1 519 noms : ses 52 à elle, 666 de Centauri, Ceres et Cepheus dans
`deps/`, et 801 de std/. Médianes des médianes des runs, 11 runs de chacune, dans un ordre qui tourne, sur deux cœurs à
elles, charge de 2,8 à 3,6 ; les mots proposés à côté, avant / avec l'index :

| Fichier, début | Avant | Maintenant, sans index | Maintenant, avec l'index | Mots |
|---|---|---|---|---|
| `project.ce`, `s` | 0,36 ms [0,34 ; 0,42] | 0,36 ms [0,33 ; 0,39] | 0,41 ms [0,38 ; 0,44] | 96 / 100 |
| `project.ce`, `co` | 0,28 ms [0,26 ; 0,47] | 0,28 ms [0,26 ; 0,29] | 0,20 ms [0,20 ; 0,22] | 31 / 54 |
| `project.ce`, `val` | 0,22 ms [0,21 ; 0,23] | 0,22 ms [0,21 ; 0,23] | 0,09 ms [0,08 ; 0,09] | 4 / 5 |
| `project.ce`, `Ta` | 0,16 ms [0,16 ; 0,17] | 0,17 ms [0,16 ; 0,17] | 0,12 ms [0,12 ; 0,13] | 11 / 23 |
| `commands.ce`, `s` | 2,52 ms [2,39 ; 2,63] | 2,54 ms [2,45 ; 3,00] | 2,57 ms [2,50 ; 2,81] | 100 / 100 |
| `commands.ce`, `co` | 0,75 ms [0,63 ; 0,98] | 0,68 ms [0,63 ; 0,80] | 0,65 ms [0,61 ; 0,84] | 70 / 99 |
| `commands.ce`, `val` | 0,41 ms [0,38 ; 0,68] | 0,42 ms [0,41 ; 0,46] | 0,30 ms [0,28 ; 0,33] | 4 / 6 |
| `commands.ce`, `Ta` | 0,27 ms [0,25 ; 0,29] | 0,26 ms [0,25 ; 0,28] | 0,27 ms [0,24 ; 0,31] | 15 / 29 |

Sans l'index, Tab coûte ce qu'il coûtait avant : aucune différence ne passe le test de Mann-Whitney, qui dit si deux
séries de temps diffèrent plus que le hasard ne l'explique (p de 0,10 à 0,84, où une différence demanderait moins de
0,05). Avec lui, Tab propose jusqu'à deux fois plus de mots, et coûte de 0,13 ms de moins à 0,05 ms de plus : l'index
est une liste triée des noms, lue par moitiés, dont la lecture s'arrête une fois 100 mots trouvés, et il les trouve
souvent plus tôt que les noms de Cesia. Les lignes use du fichier sont lues une fois, en un seul `cesia.Definitions`, et
gardées d'un Tab au suivant tant que les lignes jusqu'à la première ligne de code restent les mêmes ; le premier Tab
après qu'elles changent le paie, de 2 ms de moins à 4,5 ms de plus (`Ta` dans `project.ce` : 7,7 ms contre 3,3). Tab
coûte toujours moins que les 0,7 à 1,4 ms du tableau ci-dessus pour deux et trois lettres, et que ses 3,7 à 4,5 ms pour
une. L'index se fait loin des touches, par `tools/index.ce` dans un processus à lui, à la première pause après le
démarrage : 0,36 s la première fois pour un petit projet avec std/, 0,33 s pour l'app des factures, puis de 23 à 53 ms
depuis le dossier des caches ; un fichier enregistré est relu en 1 ms environ.

## Recherche

Une recherche d'un mot qu'on ne trouve que sur la dernière ligne du fichier, depuis son début : les autres chacun dans un
processus, le fichier chargé, le `search-forward` d'Emacs dans `emacs --batch`, le `search()` de Neovim dans
`nvim --headless`, le `search()` de Vim dans `vim -es` ; Cemacs sans fenêtre, le fichier ouvert, puis `C-s` et le mot tapé
comme un seul texte à travers [commands.Update], jusqu'à l'état qui montre l'endroit ; $n = 7$, tous chacun à son tour :

| Mesure | 15,9 MB | 99,9 MB |
|---|---|---|
| GNU Emacs 31.1, `search-forward` | 7,6 ms [7,4 ; 7,9] | 48,4 ms [47,8 ; 51,6] |
| Neovim 0.12.6, `search()` | 28,3 ms [27,7 ; 29,6] | 181 ms [179 ; 265] |
| Vim 9.2, `search()` | 33,6 ms [32,4 ; 36,8] | 300 ms [290 ; 315] |
| Cemacs, trouver l'endroit, [rope.Find] seul | 7,6 ms [7,4 ; 7,9] | 48,8 ms [48,4 ; 53,5] |
| Cemacs d'avant, b2ab23f, la même chose | 92,5 ms [89,7 ; 144] | 583 ms [573 ; 596] |
| Cemacs, `C-s` et le mot, jusqu'à l'endroit montré | 45,9 ms [45,2 ; 49,4] | 87,6 ms [86,7 ; 88,6] |
| Cemacs d'avant, la même chose | 767 ms [762 ; 816] | 5 457 ms [5 302 ; 5 823] |
| Cemacs, la même chose tapée une lettre à la fois | 293 ms [288 ; 306] | 341 ms [338 ; 348] |
| Cemacs d'avant, la même chose | 767 ms [758 ; 831] | 5 591 ms [5 419 ; 5 864] |

```cesia allow=read,write
searches = plot.Bars(["Emacs", "Neovim", "Vim", "Cemacs, Find", "Cemacs, C-s"], [[7.6, 28.3, 33.6, 7.6, 45.9],
  [48.4, 181, 300, 48.8, 87.6]], label = ["15.9 MB", "99.9 MB"])
searched = plot.Of([searches], title = "A word on the last line: milliseconds, median of 7 runs", y = "milliseconds",
  size = [640, 340])
plot.Save(searched, "performance-search.svg") -->
```

Le mot n'a pas de majuscule : chaque recherche ici fait donc le case folding. Trouver l'endroit coûte à Cemacs ce que coûte
un seul appel au [text.ByteFind] de Cesia sur le texte du fichier, en place, huit octets à la fois, avec la casse traitée
dans la même passe : [Recherche](search.md#comment-elle-trouve). Il joignait chaque fenêtre de la rope en un seul texte, le mettait
en minuscules, puis le cherchait, un octet à la fois. Emacs cherche dans son buffer en place, en C, avec une recherche de
Boyer–Moore dont les tables font le case folding : elle compare le mot depuis sa fin et saute en avant d'après les tables, si
bien que la plupart des octets ne sont jamais regardés ; Neovim et Vim font passer leur moteur de regular expressions sur
leurs lignes. Cemacs trouve maintenant le mot aussi vite qu'Emacs, dans les intervalles, et 4 et 6 fois plus vite que Neovim
et Vim. Pour passer sous Emacs, la recherche elle-même devrait lire plus de huit octets par pas, avec les instructions
vectorielles du processeur, SIMD, qu'OCaml ne donne pas : une version en C avec SSE2, 16 octets par pas, a pris 8,8 ms pour
99,9 MB quand la recherche de Cesia a été conçue. Taper le mot une lettre à la fois coûte plus que le taper d'un coup :
chacune de ses neuf lettres cherche à nouveau depuis l'endroit où la recherche a commencé, comme le fait l'incremental search
d'Emacs, et chaque recherche qui trouve son endroit loin en bas relit le texte jusque-là.

Montrer l'endroit prenait bien plus que le trouver : les couleurs de l'écran dépendent de l'état de chaque ligne d'avant,
1,3 µs par ligne. Un endroit lointain est maintenant montré tout de suite avec ses couleurs devinées, et elles deviennent
exactes au fil des ticks suivants, [view.ColorBatch] lignes par tick :
[À l'intérieur de Cemacs](internals.md#un-endroit-lointain-dabord-ses-couleurs-exactes-ensuite). `M->` seul, l'endroit montré avec les
commandes de sa frame, puis les ticks de 16 ms jusqu'à ce que les couleurs soient exactes, chacun avec ses commandes,
$n = 7$ :

| Mesure | 15,9 MB | 99,9 MB |
|---|---|---|
| Cemacs, `M->`, l'endroit montré | 38,5 ms [37,7 ; 129] | 36,1 ms [35,4 ; 41,7] |
| Cemacs, les couleurs exactes | 673 ms [637 ; 1 173], 17 ticks | 4 072 ms [3 957 ; 4 259], 113 ticks |
| Cemacs, le tick le plus lent d'une exécution | 40,6 ms [38,2 ; 114] | 60,0 ms [45,0 ; 69,2] |
| Cemacs d'avant, b2ab23f, l'endroit montré, ses couleurs exactes | 699 ms [671 ; 737] | 4 615 ms [4 518 ; 4 800] |

Un tick lit 25 000 lignes en environ 36 ms avec les commandes de sa frame, le temps d'une exécution divisé par ses ticks ;
son plus lent, environ 60 ms, reste sous le dixième de seconde. Une touche tapée pendant ce temps lit aussi un lot : elle
attend donc jusqu'à autant de plus avant que les couleurs soient exactes ; et un commentaire ou un texte ouvert loin au-dessus
peut colorer l'écran de travers pendant ces secondes. Emacs, Neovim et Vim ont montré ces fichiers sans couleurs, car ils ne
connaissent pas Cesia. Dans un langage qu'il connaît, Vim colore à partir d'une supposition faite quelques lignes au-dessus
de l'écran, son `syntax sync` ; Emacs ne colore que ce qui est montré, son jit-lock, à partir de l'état de son parser, que
`syntax-ppss` lit depuis l'endroit le plus proche où il en a gardé un.

## Coller, annuler et enregistrer

Un collage de 1 MB à la ligne du milieu du fichier, son annulation, puis un enregistrement par-dessus le fichier, qui
contient alors le texte qu'il avait ; Cemacs sans fenêtre, les commandes de la frame faites après chaque étape, les couleurs
d'abord lues jusqu'à l'écran ; les autres dans un terminal de tmux, chaque étape chronométrée à l'intérieur avec son
redessin ; $n = 7$, tous chacun à son tour :

| Étape | Cemacs | Cemacs d'avant | GNU Emacs 31.1 | Neovim 0.12.6 | Vim 9.2 |
|---|---|---|---|---|---|
| collage de 1 MB, 15,9 MB | 52,4 ms [52,2 ; 69,8] | 67,2 ms [62,4 ; 67,6] | 42,9 ms [41,9 ; 44,1] | 2,71 ms [2,64 ; 2,81] | 2,57 ms [2,46 ; 2,72] |
| son annulation, 15,9 MB | 1,60 ms [1,52 ; 1,72] | 14,5 ms [13,8 ; 14,8] | 46,5 ms [45,4 ; 47,3] | 13,4 ms [13,3 ; 13,9] | 2,92 ms [2,68 ; 4,04] |
| enregistrement, 15,9 MB | 64,0 ms [42,9 ; 102] | 30,8 ms [29,2 ; 31,8] | 131 ms [125 ; 131] | 85,6 ms [73,8 ; 107] | 83,4 ms [76,7 ; 127] |
| collage de 1 MB, 99,9 MB | 44,7 ms [44,5 ; 46,7] | 93,6 ms [89,3 ; 125] | 238 ms [234 ; 250] | 2,82 ms [2,77 ; 2,96] | 2,84 ms [2,80 ; 3,04] |
| son annulation, 99,9 MB | 1,47 ms [1,45 ; 1,52] | 49,1 ms [47,9 ; 57,1] | 230 ms [228 ; 244] | 61,0 ms [60,6 ; 61,5] | 3,11 ms [3,07 ; 3,18] |
| enregistrement, 99,9 MB | 274 ms [250 ; 636] | 599 ms [380 ; 887] | 584 ms [578 ; 589] | 764 ms [449 ; 1 424] | 851 ms [580 ; 901] |

```cesia allow=read,write
use std/list
steps = ["paste", "undo", "save", "paste", "undo", "save"]
edits = [
  {Name: "Cemacs", Ms: [52.4, 1.60, 64.0, 44.7, 1.47, 274], Shape: "circle", Color: "#3a5ad9"},
  {Name: "Cemacs before", Ms: [67.2, 14.5, 30.8, 93.6, 49.1, 599], Shape: "circle", Color: "#9aaae8"},
  {Name: "Emacs", Ms: [42.9, 46.5, 131, 238, 230, 584], Shape: "square", Color: "#000000"},
  {Name: "Neovim", Ms: [2.71, 13.4, 85.6, 2.82, 61.0, 764], Shape: "triangle", Color: "#000000"},
  {Name: "Vim", Ms: [2.57, 2.92, 83.4, 2.84, 3.11, 851], Shape: "cross", Color: "#000000"}]
editDots = [plot.Points([p + (k - 3) * 0.1 for p in 1..6], edits[k].Ms, label = edits[k].Name, shape = edits[k].Shape,
  color = edits[k].Color, size = 7) for k in 1..5]
pasted = plot.Of(list.Append(plot.Rule(x = 3.5, label = "99.9 MB", dash = "dotted"), editDots),
  title = "Paste 1 MB, undo, save in 15.9 MB, then 99.9 MB: ms", y = "milliseconds (log scale)", yscale = "log",
  xticks = 1..6, xlabels = steps, size = [660, 380])
plot.Save(pasted, "performance-paste.svg") -->
```

Cette version appelle `fsync` avant de dire `Saved`, comme le font Neovim et Vim et non Emacs, là où la version d'avant ne le
faisait pas : [Fichiers et buffers](files.md#ne-jamais-perdre-le-texte). La même version sans lui enregistrait les 15,9 MB en
7,4 ms [6,8 ; 7,6] : le disque prend donc le reste ; son temps varie avec ce que le système de fichiers a encore à écrire,
comme le montrent les larges intervalles des quatre éditeurs qui l'attendent. Elle reste plus rapide que les autres, parce
que le texte enregistré ici est le texte lu, après l'annulation : les vues de la rope couvrent encore le seul texte du
fichier, qui est donc écrit tel quel, là où la version d'avant joignait d'abord ses 97 540 feuilles en un nouveau texte. Un
buffer qui a été modifié est joint une fois, puis écrit.

- **L'annulation** prend environ 1,5 ms aux deux tailles, la plus rapide des quatre : l'historique garde des états entiers,
  des valeurs qui ne changent jamais, si bien qu'en reprendre un est en $O(1)$, 0,1 ms ; le reste, ce sont les commandes de
  la frame. Elle coûtait avant les copies des états des couleurs, 49 ms à 99,9 MB. Vim efface les lignes que le collage a
  ajoutées ; Emacs efface la region, en déplaçant son gap, une copie pouvant aller jusqu'au fichier entier.
- **Un collage** de 1 MB coûte environ 45 ms aux deux tailles, un tiers de ce qu'il coûtait à 99,9 MB, et le temps d'Emacs à
  15,9 MB est encore plus bas. L'essentiel, ce sont les couleurs des lignes collées jusqu'au curseur, 28 000 d'entre elles,
  dont les 25 000 premières sont lues tout de suite et le reste au tick suivant, et la découpe du texte collé en ses lignes
  pour placer le curseur après lui, `str.Split` ; la modification de la rope elle-même et la découpe prennent de 11 à
  15 ms. Vim et Neovim ajoutent les lignes à leurs blocs en C : 2,7 ms.

Un enregistrement d'un fichier de Cesia passe par `cesia fmt`, comme le dit
[Fichiers et buffers](files.md#enregistré-comme-cesia-fmt-lécrit) : pour 2 000 lignes, 60,3 ms contre 8,1 ms sans lui,
$n = 21$ : le démarrage de `cesia fmt` et sa double lecture du fichier, et seulement à l'enregistrement.

## Le gestionnaire de dossiers

Un dossier de 10 000 fichiers, le buffer du premier fichier courant, médianes de 21 passes, chacune avec
`commands.Settled` tel que l'éditeur l'appelle après chaque événement, cette version et `main` à 3cc0974, avant les touches
de Dired, à tour de rôle :

| Étape | Cette version : médiane de 21 | La plus rapide, la plus lente | Avant |
|---|---|---|---|
| l'ouverture du dossier, `C-x d` | 102 ms | 100, 114 ms | 98 ms |
| `/` puis la première lettre, `9`, qui garde 3 439 rangées ; avant, la lettre seule | 9,4 ms | 8,8, 11,2 ms | 11,3 ms |
| une deuxième lettre, `9` à nouveau, qui filtre les rangées montrées | 4,2 ms | 3,9, 5,3 ms | 4,0 ms |
| `m`, la première marque, qui fait la rangée de chaque nom | 10,8 ms | 8,4, 19,3 ms | |
| `m`, une deuxième marque | 5,2 ms | 4,7, 11,8 ms | |
| `t`, 10 000 marques d'un coup | 63 ms | 50, 82 ms | |
| `s`, les rangées triées par date, à partir des entrées lues | 68 ms | 63, 73 ms | |

Le script a fait le dossier, 10 000 fichiers nommés de `file-1.ce` à `file-10000.ce`, puis a chronométré [folders.Open] avec
[commands.Settled], et les touches à travers [commands.Update], comme la fenêtre les envoie. L'ouverture lit le dossier une
fois : une liste et un regard sur chacune des 10 000 entrées, puis les rangées et leurs couleurs. Le mode, que les rangées
montrent depuis cette version, coûte 4 ms des 102 : [folders.Rows] fait la partie de chaque mode, taille et âge une seule
fois, pour la première rangée qui l'a, et les rangées la partagent, là où une partie faite pour chaque rangée coûtait 20 ms
de plus. Une lettre filtre les rangées lues alors, à partir de celles déjà montrées quand le filtre n'a fait que grandir ;
[Un cas : trouver un fichier à partir de quelques lettres](finding.md#la-vitesse--chaque-lettre-répond-tout-de-suite) mesure le filtre
sur 1 933 rangées : 288 lettres tapées en 210 ms contre 402 avant qu'il cherche chaque lettre en code natif. Une marque
refait sa rangée, et la liste son texte, sans relire le dossier.

Les touches de Dired ajoutent environ 1 900 lignes à `src/folders`, que Cemacs charge à son démarrage : le démarrage jusqu'à
la première frame, avec le driver dummy de SDL (un faux écran), les packages de `src/cemacs.ce`, $n = 21$, à tour de rôle,
30,0 ms [29,8, 30,3] contre 29,0 ms [28,9, 29,3] pour `main` à 3cc0974. Le corps de leurs fonctions n'est lu qu'à leur
premier appel, comme le dit
[How Cesia works](https://www-celestial.github.io/cesia-lang/internals.html#the-cache-of-loaded-packages), donc la
milliseconde est la lecture de leurs noms et de leurs paramètres.

## La vérification

`cesia check --json --stdin` de `core/commands/commands.ce`, 1 160 lignes, tel que Cemacs le lance, $n = 10$ : 28,8 ms
[26,7 ; 31,5]. Les marques d'une erreur arrivent donc environ 30 ms après la demi-seconde de pause qui lance la vérification.
Elle tourne dans son propre processus, depuis une fiber : l'éditeur ne l'attend pas, et la frappe continue.

## Les questions de src/ide

Les touches de [Noms](names.md), de [la recherche dans un projet](search.md#chercher-dans-un-projet), de [Git](git.md) et
des [tests](running.md#les-tests) demandent chacune soit à `cesia lsp`, qui tourne depuis la première d'entre elles, soit à
un programme, que Cesia démarre, charge et lance : le coût d'une touche est ce message ou ce processus, en arrière-plan,
jamais une touche qui tape. Chaque question telle que Cemacs la pose, sur le code de Cemacs lui-même, le nom `text.Place`
dans la ligne `b = text.Place(at.Line, at.Column, current(s))` de `core/commands/commands.ce`, un fichier de 1 636 lignes,
$n = 21$, chacune à son tour, la médiane et le plus rapide :

| Question | Demandée à | Médiane | Le plus rapide |
|---|---|---|---|
| `M-.`, la définition | `cesia lsp`, qui tourne | 0,80 ms | 0,71 ms |
| `C-c c i`, la documentation, et la signature d'un appel | `cesia lsp`, qui tourne | 0,70 ms | 0,65 ms |
| la même après que le texte du buffer a changé : le serveur le relit | `cesia lsp`, qui tourne | 8,79 ms | 2,97 ms |
| la première question de la session, le démarrage du serveur compris | `cesia lsp` | 20,6 ms, une fois | |
| `M-?`, les références : 33 endroits dans 13 fichiers | `cesia lsp`, puis `tools/lookup.ce` | 154,6 ms | 123,8 ms |
| `C-x p g`, les lignes qui contiennent `text.Place` | `tools/grep.ce` | 11,2 ms | 9,7 ms |
| `C-x g`, l'état de Git | `tools/git.ce` | 11,6 ms | 10,5 ms |
| `C-c g l`, le log | `tools/git.ce` | 15,6 ms | 14,1 ms |
| `C-c t t`, quoi tester, avant que `cesia test` tourne | `tools/testing.ce` | 4,8 ms | 4,4 ms |

Demandée à un programme à chaque touche, une définition prenait 17,2 ms, 16,0 au plus rapide : `cesia lsp`, qui tourne
pour la session, répond vingt fois plus vite, et c'est la façon de Cesia lui-même de dire où un nom est défini. Environ 3 ms
de chaque programme sont le démarrage de Cesia, et l'essentiel du reste le chargement de son package. Les références lisent
chaque fichier du projet qui contient le nom, et chaque définition du haut d'un fichier qui le contient une fois de plus pour
chacune de ses lectures, comme le dit [Noms](names.md#les-références) : c'est là que va leur temps, un sixième de seconde
pour un nom lu dans 13 fichiers.

Ces programmes et leurs packages tiennent environ 2 000 lignes de Cesia, que l'éditeur ne charge pas du tout à son
démarrage. Construits d'abord comme des apps chargées au démarrage, ils le rendaient 8,7 ms plus long, le plus rapide de 21
démarrages 96,5 ms contre 87,9 ms pour la version d'avant eux, car le chargement de Cesia croît plus vite que le code qu'il
lit. Demandés à chaque touche, ils ne laissent au démarrage que leurs touches et l'app qui demande, [src/ide], 460 lignes,
avec l'historique et la completion de la prompt, 130 lignes de [core/commands] : le démarrage le plus rapide 82,0 ms contre
79,1 ms, la médiane 88,7 ms contre 85,1 ms, $n = 21$, chacun à son tour, le heavy lock tenu (le verrou qui fait passer les
mesures une à une) sur une machine partagée avec d'autres travaux. Une touche tapée dans un fichier de Cesia de 2 000
lignes, la mise à jour, la vue et la frame d'une fenêtre de 1280 sur 720 sans vsync, 21 échantillons de 50 touches :
5,72 ms contre 5,86 ms, la même chose.

## Au repos

Un éditeur au repos, un seul buffer vide, 3 secondes après son démarrage ; la mémoire de chaque processus de l'éditeur,
$n = 5$ :

| Éditeur | RSS | PSS |
|---|---|---|
| Cemacs, `bin/cemacs`, dummy driver | 46,5 MB [46,4 ; 46,6] | 41,8 MB [41,7 ; 41,9] |
| GNU Emacs 31.1, `emacs -Q -nw` | 55,8 MB [55,7 ; 56,0] | 49,0 MB [48,0 ; 49,1] |
| Neovim 0.12.6, `nvim --clean -n` | 20,3 MB [20,3 ; 20,4] | 10,1 MB [9,8 ; 10,2] |
| Vim 9.2, `vim --clean -n` | 10,6 MB [10,5 ; 10,8] | 7,8 MB [7,7 ; 8,0] |

```cesia allow=read,write
resting = plot.Bars(["Cemacs", "Emacs", "Neovim", "Vim"], [[46.5, 55.8, 20.3, 10.6], [41.8, 49.0, 10.1, 7.8]],
  label = ["RSS", "PSS"])
rest = plot.Of([resting], title = "Memory at rest, empty: MB, median", y = "MB", size = [640, 320])
plot.Save(rest, "performance-rest.svg") -->
```

La RSS, la resident set size, est la mémoire d'un processus qui est en RAM, les bibliothèques qu'il partage avec d'autres
programmes comptées en entier ; la PSS, la proportional set size, compte une page partagée divisée par le nombre de
processus qui la partagent, ce qui est plus juste entre programmes. Cemacs contient le runtime de Cesia (la partie de Cesia
qui fait tourner le programme), SDL3, SDL3_ttf, ses trois polices et la fenêtre.

Avec un grand fichier ouvert, 8 secondes après le démarrage, $n = 7$, les éditeurs chacun à son tour : la RSS du processus
propre de l'éditeur, et de tous ses processus, ce qui, pour Cemacs, compte la vérification, `cesia check`, quand le fichier
est un fichier Cesia ; puis le processeur pendant les 10 secondes qui suivent :

| Éditeur, fichier de 99,9 MB | RSS, son propre processus | RSS, tous ses processus | Processeur |
|---|---|---|---|
| Cemacs, le fichier nommé `.txt`, pas de vérification | 219,5 MB [219,4 ; 219,6] | 219,5 MB | 2,9 % [1,8 ; 3,2] |
| Cemacs d'avant, b2ab23f, `.txt` | 269,6 MB [269,5 ; 269,8] | 269,6 MB | 2,6 % [2,4 ; 2,9] |
| Cemacs, le fichier nommé `.ce` | 220,0 MB [219,8 ; 220,1] | 220,0 MB | 2,7 % [2,6 ; 2,9] |
| Cemacs avec seulement la limite de la vérification, `.ce` | 270,0 MB [269,8 ; 270,1] | 270,0 MB | 2,6 % [2,5 ; 2,7] |
| Cemacs d'avant, `.ce` | 463,0 MB [462,9 ; 463,1] | 475,3 MB [475,3 ; 475,5] | 48,1 % [46,1 ; 51,4] |
| GNU Emacs 31.1 | 151,4 MB [151,1 ; 151,5] | 151,4 MB | 0,0 % [0,0 ; 0,0] |
| Neovim 0.12.6 | 9,7 MB [9,6 ; 9,8] | 137,4 MB [137,1 ; 137,6] | 0,0 % [0,0 ; 0,0] |
| Vim 9.2 | 133,0 MB [132,9 ; 133,0] | 133,0 MB | 0,0 % [0,0 ; 0,0] |

Deux choses sont parties, mesurées toutes deux sur le même fichier sous ses deux noms :

- **La vérification du grand fichier**, qui gardait une fois de plus le texte entier pour `cesia check`, dont le processus
  grandissait en le lisant, et occupait un cœur à moitié, 48 % sur les 10 secondes : un buffer Cesia de plus de 1 MB n'est
  plus vérifié, [Les erreurs dans les lignes](check.md#quand-elle-tourne). 475 → 270 MB, et le processeur comme pour un texte
  simple.
- **La copie du fichier dans la rope** : ses feuilles sont des vues du texte lu, si bien que les 99,9 MB ne sont gardés
  qu'une fois, là où 97 540 feuilles en gardaient une copie, à côté du texte lu que le collector (le garbage collector, la
  partie qui libère la mémoire que plus rien n'emploie) n'avait pas encore libéré. 270 → 220 MB.

Les autres gardent encore moins : Vim et Neovim environ le fichier et quelques octets par ligne, 133 et 137 MB, Emacs le
fichier dans son gap buffer, 151 MB. Le processus propre de Neovim est son interface de terminal ; son éditeur est un second
processus, qui garde le fichier. Sur les 220 MB de Cemacs, environ 46 MB sont l'éditeur vide (le runtime de Cesia, le code
qu'il a préparé, SDL et ses polices) et environ 100 MB le fichier ; le reste, ce sont les 12 000 records de la rope, et de
la mémoire que le collector d'OCaml a libérée ou va libérer mais que le processus garde : la mémoire de Cesia est gérée par
ce collector, qui libère peu à la fois, à un rythme fixé par ce que le programme fabrique, et un éditeur au repos ne fabrique
presque rien. Le processeur de Cemacs au repos est celui du dummy driver de SDL, qui cherche un événement chaque
milliseconde ; dans une vraie fenêtre, l'éditeur dort, comme le dit la table ci-dessous.

Le processeur au repos, pendant 10 secondes, 3 secondes après le démarrage, un seul buffer vide, en pour cent d'un cœur,
$n = 5$. Le temps est celui que le système a compté pour chaque processus de l'éditeur, en centièmes de seconde : 0,0 % veut
donc dire moins de 0,1 % :

| Éditeur, où | Processeur au repos | Avant que Cemacs dorme dans SDL |
|---|---|---|
| Cemacs, dans une fenêtre Wayland | 0,0 % [0,0 ; 0,0] | 1,4 % [0,9 ; 1,5] |
| Cemacs, dummy driver de SDL | 0,8 % [0,8 ; 1,2] | 0,7 % [0,7 ; 0,8] |
| GNU Emacs 31.1, dans tmux | 0,0 % [0,0 ; 0,0] | |
| Neovim 0.12.6, dans tmux | 0,0 % [0,0 ; 0,0] | |
| Vim 9.2, dans tmux | 0,0 % [0,0 ; 0,0] | |

Un Cemacs immobile dort maintenant dans SDL jusqu'à l'événement suivant, 250 ms au plus, comme le dit
[À l'intérieur de Cemacs](internals.md#la-boucle-des-événements) ; avant, il en cherchait un toutes les 5 millisecondes, et dormait
entre-temps. La fenêtre Wayland était une vraie fenêtre, du driver Wayland de SDL, dans un compositor à elle qui ne montrait
rien sur un écran : `mutter --headless --wayland --no-x11 --virtual-monitor 1280x720`, le compositor de GNOME, dans un
session bus à lui, `dbus-run-session`. Le dummy driver de SDL ne peut pas attendre un événement : SDL en cherche donc un
chaque milliseconde, là, en C ; les tests l'emploient, une personne jamais. Les autres dorment jusqu'à ce que le système les
réveille avec un événement, et ne coûtent rien pendant que vous lisez. Pendant que quelque chose attend, une vérification à
faire ou qui tourne, une prefix key et sa bande des hints, *scratch* à garder, Cemacs dort aussi, jusqu'au tick dont l'attente
a besoin, et ne dessine une frame que quand ce que montre l'écran a changé : voir [Après le départ](#après-le-départ). Un
programme qui tourne et écrit reçoit un tick à chaque tour.

D'une touche à l'éditeur, dans cette fenêtre Wayland, $n = 120$ touches, 40 dans chacune de 3 exécutions, une touche toutes
les 0,25 à 0,5 secondes :

| De la touche envoyée à | Cette version | Avant |
|---|---|---|
| son événement lu par la mise à jour | 0,72 ms [0,71 ; 0,74] | 3,08 ms [2,45 ; 3,48] |
| les commandes de sa frame faites | 1,13 ms [1,12 ; 1,14] | 3,39 ms [2,83 ; 3,91] |

Les touches ont été envoyées comme un bureau à distance les envoie, par l'interface `RemoteDesktop` de mutter sur D-Bus, et
le temps de chacune commence juste avant cet appel : il contient donc l'appel, mutter, Wayland et SDL. L'éditeur se réveille
dès que la touche arrive, là où il pouvait dormir jusqu'à 5 ms avant. Le buffer était vide : faire les commandes de la frame
était donc court ; les dessiner prend ensuite le renderer de SDL, comme dans [Taper et faire défiler](#taper-et-faire-défiler).

## Les limites

- Un fichier de plus de 1 GiB ne s'ouvre pas : un fichier de 1 GiB prend environ deux fois sa taille en mémoire à son pic.
- L'historique d'annulation garde 1 000 états par buffer, et la sortie d'un programme ses 1 000 dernières lignes.
- SDL garde au plus 8 192 textes passés par le shaping ; au-delà, il les oublie tous et refait le shaping de ce que
  dessinent les frames suivantes.
- Un buffer Cesia de plus de 1 000 000 octets n'est pas vérifié : voir [Les erreurs dans les lignes](check.md#quand-elle-tourne).
- Une seule vérification tourne à la fois, pour un seul buffer.
- Une touche à l'extrémité d'une ligne d'un mégaoctet prend 0,03 s, que la ligne soit du code ou un seul mot : les couleurs
  d'une ligne sont lues depuis son début jusqu'à l'écran, car un commentaire ou un texte ouvert avant les change, par ses
  commentaires et ses textes, depuis le dernier endroit gardé avant la modification, et un long mot en code natif, huit
  octets à la fois ; l'état à la fin de la ligne se lit aussi depuis le dernier endroit gardé avant la modification, si bien
  qu'une lettre au début d'une ligne de code, qui change la ligne depuis son début, la lit entière pour lui, 0,07 s ; voir
  [Une touche sur une très longue ligne](#une-touche-sur-une-très-longue-ligne). Au début d'une ligne d'un seul mot, une
  touche prend ce qu'elle prend sur une ligne courte, moins de 20 ms avec la frame, et `M-f` traverse un mot d'un million de
  lettres en 20 ms. Dans un fichier de Cesia, Enter prend 0,02 s au début d'une ligne de code et partout dans un mot, et
  jusqu'à 0,33 s à la fin du code, et Tab 0,02 à 0,03 s dans un mot et 0,33 s dans le code : l'indentation lit la ligne par
  ses octets, jusqu'au curseur pour Enter et entière pour Tab, car `cesia fmt` place un statement comme un tout, à environ
  300 ns l'octet de code, un token à la fois, et un mot d'un coup.
