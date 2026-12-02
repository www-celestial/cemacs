# Installation

Il faut trois choses à Cemacs : Cesia, les deux bibliothèques C qui dessinent sa fenêtre, et son propre code. Il n'a pas
d'étape de build (de compilation préalable) : Cesia exécute sa source telle quelle.

## Ce qui le fait tourner

Cemacs est essayé sous Linux : à la main sur Arch Linux sous Wayland, et sur Ubuntu 22.04 par sa CI (les tests que GitHub
lance à chaque changement), avec le dummy driver de SDL (le pilote factice, qui dessine en mémoire au lieu de dessiner sur
un écran). Rien dans son code n'est propre à Linux, mais aucun autre système n'est essayé : macOS peut marcher avec les
bibliothèques de Homebrew, et Windows n'a pas de `bash` pour `bin/cemacs`.

## Cesia

Cemacs est un programme Cesia : Cesia vient donc en premier. Son livre dit comment l'installer, à
https://www-celestial.github.io/cesia-lang/install.html. `cesia` doit être dans votre `PATH`, car Cemacs le lance pour
vérifier votre code (`cesia check`) et pour exécuter vos programmes (`cesia run` et `cesia do`). `git`, en version 2.31 ou
plus, dans le `PATH`, donne la liste des fichiers d'un projet, `C-x p f` ; sans lui, cette liste dit que git ne peut pas
tourner, et le reste marche. Le gestionnaire de dossiers lance `gzip`, `tar`, `zip`, `unzip` et `git` pour `Z`, `c` et `=`,
quand ils sont dans le `PATH` : voir [Lancer des programmes](files.md#lancer-des-programmes).

La ligne `cesia` du `cesia.toml` de Cemacs nomme la plus ancienne version de Cesia dont il a besoin :

```toml
[project]
name = "cemacs"
cesia = "1.3"
src = ["core", "src", "user"]
native = ["SDL3", "SDL3_ttf"]
```

Un Cesia plus ancien s'arrête aussitôt, avec `This project needs Cesia 1.3 or later, and this is ...: run cesia upgrade.`
(ce projet demande Cesia 1.3 ou plus, et celui-ci est en version ... : lancez cesia upgrade). `cesia version` dit laquelle
vous avez.

## SDL3 et SDL3_ttf

La fenêtre de Cemacs est dessinée par deux bibliothèques C : [SDL3](https://www.libsdl.org/), qui ouvre la fenêtre, lit
les touches et la souris et dessine des rectangles, et [SDL3_ttf](https://github.com/libsdl-org/SDL_ttf), qui dessine du
texte à partir de polices TrueType. Une bibliothèque C, ici, est un shared object (un fichier comme `libSDL3.so.0`, qu'un
programme charge pendant qu'il tourne) ; Cesia la charge par [std/c](https://www-celestial.github.io/cesia-lang/c.html),
sa façon d'appeler du C, et Cemacs appelle ensuite ses fonctions. Cesia n'apporte pas ces deux bibliothèques : installez-les
avec le gestionnaire de paquets de votre système :

```bash
sudo pacman -S sdl3 sdl3_ttf     # Arch Linux
brew install sdl3 sdl3_ttf       # macOS, untried
```

SDL doit être en version 3.2 ou plus : une plus ancienne n'ouvre rien, et Cemacs dit `This program needs SDL 3.2 or later.`
(ce programme demande SDL 3.2 ou plus).

Sur un système dont les paquets ne les ont pas encore, `tools/sdl-libs.sh` construit les deux à partir de leurs sources,
SDL 3.2.24 et SDL3_ttf 3.2.2 avec FreeType et HarfBuzz dedans, dans un dossier. Il lui faut `curl`, `git`, `cmake` et un
compilateur C, et, sous Linux, les fichiers de développement de X11 et de Wayland, les deux systèmes d'affichage ; la CI de
Cemacs les installe sur Ubuntu avec :

```bash
sudo apt-get install -y cmake libx11-dev libxext-dev libxrandr-dev libxcursor-dev libxi-dev libxss-dev \
  libxkbcommon-dev libwayland-dev wayland-protocols libegl1-mesa-dev libgl1-mesa-dev libdrm-dev libgbm-dev
```

Construisez-les ensuite, et dites au système où elles sont avec `LD_LIBRARY_PATH`, la liste des dossiers où Linux cherche
les shared objects avant les siens :

```bash
tools/sdl-libs.sh ~/.sdl
export LD_LIBRARY_PATH=~/.sdl/lib
```

Les licences des deux bibliothèques sont copiées dans `~/.sdl/lib/licenses/`.

## Les polices

Cemacs apporte ses trois polices dans `fonts/` : il n'y a donc rien à installer. Adwaita Sans pour la mode line et les
messages, Noto Sans Medium pour les titres, et JetBrains Mono pour le code, une police monospace (où chaque caractère a la
même largeur, pour que les colonnes s'alignent). Les trois sont sous la SIL Open Font License 1.1, dont les textes sont à
côté d'elles. La fenêtre les lit dans le dossier de Cemacs quand elle s'ouvre, à la taille de [emacs.FontSize].

## Le code

Cemacs est un projet Cesia, avec un dépôt à lui. Clonez sa release v0.1.0 n'importe où :

```bash
git clone --branch v0.1.0 https://github.com/www-celestial/cemacs
cd cemacs
```

Une release de Cemacs (une version publiée) est un tag, comme `v0.1.0`, avec ses notes, que prépare `tools/release.sh` :
il n'y a pas de binaire à télécharger, puisque Cesia exécute le code du tag tel quel, sur le Cesia que nomme son
`cesia.toml`. Les versions avant v1.0.0 sont expérimentales : les touches et l'API de votre dossier peuvent encore changer
avec ce qu'apprend un vrai usage. Une release plus récente, c'est `git fetch --tags` puis `git checkout v0.2.0`. `main`,
que prend un clone sans `--branch` et qu'apporte `git pull`, est le code le plus récent : il peut demander un Cesia pas
encore publié, comme le dit son `cesia.toml`.

## Votre dossier, user/

La première fois que Cemacs démarre, par `bin/cemacs` ou `cesia do dev`, il crée le dossier `user/` à partir du template
(le modèle) `tools/user-template/` : votre config, `user/config/config.ce`, où entrent vos réglages, vos touches et vos
apps, comme le dit [Modifier Cemacs](customising.md#votre-dossier-user). Il n'écrit plus jamais dans `user/`, et ne copie rien
quand il est là. `.gitignore` contient `/user/` : git laisse donc le dossier de côté, `git pull` apporte le nouveau code de
Cemacs sans toucher à vos changements, et `git status` ne les montre pas.

Pour garder leur historique, ou les avoir sur une autre machine, faites de `user/` un dépôt git à lui :

```bash
cd user
git init
git add .
git commit -m "My changes to Cemacs"
```

Sur une autre machine, clonez Cemacs, puis votre dépôt comme `user/`, avant le premier démarrage de Cemacs :

```bash
git clone https://github.com/www-celestial/cemacs
cd cemacs
git clone YOUR-REPOSITORY user
```

Puisqu'un `user/` présent n'est jamais touché, Cemacs démarre sur le vôtre. `cesia.toml` nomme `user` parmi les dossiers du
code, et Cesia s'arrête quand l'un d'eux manque : jusqu'au premier démarrage, ou jusqu'à `tools/user.sh`, qui le crée seul,
`cesia test`, `cesia check` et `cesia doc` disent dans le dossier de Cemacs
`cesia.toml:4:1: The source folder "user" doesn't exist.` (le dossier de code « user » n'existe pas).

## Le lancer

`bin/cemacs` ouvre les fichiers qu'on lui donne, ou sans fichier son [écran de démarrage](first-steps.md#lécran-de-démarrage),
où une touche mène à un fichier récent, un dossier, un projet ou `*scratch*` (le brouillon), un buffer où Cesia tourne tout
de suite (un buffer est le texte qu'un pane montre et que l'on modifie, souvent celui d'un fichier) :

```bash
bin/cemacs notes.ce
```

Les options viennent avant les fichiers : `bin/cemacs --app sim.ce` ouvre un fichier de cells comme une petite app, son
code caché et ses cells lancées, comme le dit [Cells](cells.md#la-vue-dune-app). Un mot qui commence par `--` avant le
premier fichier est une option, et `--` les termine, si bien que `bin/cemacs -- --app` ouvre un fichier nommé `--app` ;
une option qu'aucune app ne prend arrête Cemacs avant que sa fenêtre s'ouvre, avec `cemacs: unknown option --x (known:
--app)` (option inconnue) sur la sortie d'erreur et le code de sortie 2.

C'est un petit script `bash`. Il garde l'instant où il a démarré, pris dans `EPOCHREALTIME` de Bash, ce qui ne lance aucun
processus, trouve le dossier de Cemacs à partir de sa propre place, même à travers un lien symbolique, crée `user/` par
`tools/user.sh` s'il manque, et lance :

```bash
cesia run --allow read,write,exec=cesia,exec=git,env=HOME,env=PWD,env=SHELL,env=XDG_DATA_HOME,ffi=SDL3,ffi=SDL3_ttf --allow "exec=$(readlink -f "$(command -v cesia)")" \
  "$home/src/cemacs.ce" "$home" ${started:+"--started=$started"} "$@"
```

`--started=` donne cet instant à Cemacs, dont l'[écran de démarrage](first-steps.md#lécran-de-démarrage) se sert pour dire
ce qu'a pris tout le démarrage ; un Bash plus ancien que la 5.0, qui n'a pas `EPOCHREALTIME`, n'en donne pas, et l'écran de
démarrage n'affiche alors aucun temps.

Le test de `user/` est un test du shell lui-même, `[ -e "$home/user" ]`, qui ne lance aucun processus : seul le premier
démarrage lance `tools/user.sh`, qui copie le template à côté de `user/` puis le renomme, pour qu'une copie interrompue ne
laisse pas de dossier à moitié fait.

Un programme Cesia n'a aucune permission tant qu'on ne lui en donne pas : la liste `--allow` les nomme une à une, comme
l'explique le chapitre de Cesia sur les [permissions](https://www-celestial.github.io/cesia-lang/permissions.html). Cemacs
demande celles-ci :

| Permission | Pourquoi Cemacs en a besoin |
|---|---|
| `read`, `write` | pour ouvrir et enregistrer tout fichier que vous choisissez, et pour lister les dossiers |
| `exec=cesia` | pour lancer `cesia check` sur votre code, `cesia run --allow read tools/lookup.ce` pour les [noms](names.md), et `cesia run` ou `cesia do` sur vos programmes |
| `exec=` le vrai chemin de `cesia` | pour démarrer la session d'un fichier de [cells](cells.md) (un fichier coupé en cellules de code) avec le même `cesia` que celui qui lance Cemacs |
| `exec=git` | pour lister les fichiers d'un projet, `git ls-files`, pour `C-x p f`, pour y chercher, `git grep`, pour `C-x p g`, et pour [Git](git.md), `C-x g` : aucun autre programme |
| `env=HOME` | `~/` dans le gestionnaire de dossiers, et la corbeille |
| `env=PWD` | le dossier où vous avez lancé Cemacs : un chemin relatif, et le `cesia.toml` dont la tâche exécute un fichier |
| `env=SHELL` | le shell que lance [le buffer du shell](shell.md), `C-c o t` : Cemacs ne le lance jamais lui-même |
| `env=XDG_DATA_HOME` | la place de la corbeille, comme le dit la spécification de freedesktop.org |
| `ffi=SDL3`, `ffi=SDL3_ttf` | pour charger les deux bibliothèques de la fenêtre |

Faites un lien vers le script dans un dossier de votre `PATH` pour lancer Cemacs de n'importe où :

```bash
ln -s "$PWD/bin/cemacs" ~/.local/bin/cemacs
```

Un chemin relatif que vous lui donnez se lit à partir du dossier où vous êtes, pas à partir du dossier de Cemacs.

### Depuis son dossier, avec rechargement

`cesia do dev`, depuis le dossier de Cemacs, lance la tâche `dev` de son `cesia.toml` : le même programme et les mêmes
permissions, sous `--watch`, pour qu'un changement du code de Cemacs, ou de `user/`, se recharge dans la fenêtre qui
tourne. Elle ouvre
l'écran de démarrage, et lit ses polices dans `./fonts` : elle doit donc partir de ce dossier. Voir
[Modifier Cemacs](customising.md#recharger-cemacs-pendant-quil-tourne).

```toml
[tasks.dev]
run = ["tools/dev.sh"]
```

`tools/dev.sh` crée `user/` s'il manque, comme le fait `bin/cemacs`, puis montre la commande qu'il lance, et la lance, avec
le dossier `.` et l'instant où il a démarré, comme les donne `bin/cemacs` :

```bash
cesia run --allow ffi=SDL3,ffi=SDL3_ttf,read,write,exec=cesia,exec=git,env=HOME,env=PWD,env=SHELL,env=XDG_DATA_HOME --allow "exec=$(readlink -f "$(command -v cesia)")" --watch src/cemacs.ce . ${started:+"--started=$started"}
```

La tâche est un script et pas le programme lui-même, puisque Cesia lit les dossiers du code avant de lancer un programme,
et s'arrête quand `user/` manque ; `cesia do` lance un script sans les lire.

## Vérifier l'installation

`cesia do test` lance toute la suite de tests de Cemacs, `tests/run.sh` : les tests de chaque package de Cemacs, dans
`core/` et `src/`, sur les deux chemins de Cesia, avec et sans ses versions d'une fonction par type, puis les tests qui
ouvrent de vrais fichiers, exécutent de vrais programmes et ouvrent de vraies fenêtres. Elle crée d'abord `user/` s'il
manque, et ne le teste jamais : `cesia test user` lance les tests de vos propres apps. Avec le dummy driver de SDL, aucune fenêtre ne s'affiche :

```bash
SDL_VIDEODRIVER=dummy cesia do test
```

Elle s'arrête au premier échec et le nomme. Un de ses tests, `tests/color-std.ce`, colore chaque package de la bibliothèque
standard de Cesia, dont le binaire de Cesia porte les sources : la suite n'a donc besoin de rien d'autre que Cemacs et un
Cesia installé. `tests/start-check.sh` seul vérifie seulement que Cemacs démarre, à la fois par `bin/cemacs` et par
`cesia do dev`, et, dans une nouvelle copie de Cemacs, que les deux créent `user/` à partir du template quand il manque et
le laissent tel quel ensuite, que le template ne change rien, et que `Start` tourne une fois, après l'ouverture des
fichiers donnés.

Si Cemacs ne démarre pas, [Dépannage](troubleshooting.md#au-démarrage) liste ce qu'il affiche et que faire.
