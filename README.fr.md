# Cemacs

Cemacs est un éditeur de texte pour [Cesia](https://github.com/www-celestial/cesia-lang), écrit en Cesia, avec les
touches d'Emacs. Une bande montre à quoi chaque touche peut mener, les erreurs s'affichent dans les lignes pendant que vous
tapez, les programmes tournent et s'arrêtent à leurs breakpoints dans la fenêtre, et vous modifiez Cemacs lui-même, en
Cesia, pendant qu'il tourne.

**Documentation : https://www-celestial.github.io/cemacs/** (commencez par
[First steps](https://www-celestial.github.io/cemacs/first-steps.html)). Les mêmes pages, en français, sont dans
[docs/fr/book/](docs/fr/book/).

## Installation

Cemacs est essayé sous Linux. Il lui faut [Cesia](https://www-celestial.github.io/cesia-lang/install.html) 1.3 dans votre
`PATH`, et SDL3 et SDL3_ttf, en version 3.2 ou plus, les deux bibliothèques C qui dessinent sa fenêtre
(`sudo pacman -S sdl3 sdl3_ttf` sous Arch Linux ; sur un système qui n'a pas ces paquets, `tools/sdl-libs.sh ~/.sdl`
construit les deux à partir de leurs sources). Puis récupérez son code :

```bash
git clone --branch v0.1.0 https://github.com/www-celestial/cemacs
```

Il n'y a pas d'étape de build : Cesia exécute le code tel quel, et ses polices viennent avec lui. Le
[chapitre d'installation](https://www-celestial.github.io/cemacs/install.html) donne les détails : les versions, les autres
systèmes, les permissions avec lesquelles Cemacs tourne.

## Un premier fichier

Ouvrez un nouveau fichier :

```bash
cemacs/bin/cemacs hello.ce
```

Tapez ces deux lignes, avec Entrée entre les deux :

```cesia
use std/io
io.Print("Hello, Cemacs")
```

`C-x C-s` enregistre le fichier (gardez Contrôle enfoncé et appuyez sur `x`, puis sur `s`), et `C-c c r` le lance : la
sortie s'ouvre sous le code, avec la commande lancée et `Hello, Cemacs`. Pas besoin d'apprendre les touches d'abord :
appuyez sur `C-c` et attendez une demi-seconde, et la bande des hints montre chaque groupe de touches, `c` pour le code,
`f` pour les fichiers, `q` pour quitter.

![Cemacs sur main.ce après un lancement : le code avec ses numéros de ligne, la mode line avec main.ce, 1:0 et Cesia, la sortie terminée avec le code 0 et les trois lignes que le programme a affichées, et la prompt line qui dit Running et le chemin du fichier.](docs/book/images/first-steps-window.png)

## Comment il s'insère

Cemacs est une pièce d'une petite famille qui travaille ensemble. [Cesia](https://www-celestial.github.io/cesia-lang/) est
le langage qu'il édite et dans lequel il est écrit. [Cepheus](https://www-celestial.github.io/cepheus/) est la base de
données, [Centauri](https://www-celestial.github.io/centauri/) le framework web et
[Ceres](https://www-celestial.github.io/ceres/) l'interface, tous écrits en Cesia : Cemacs vérifie, lance et débogue leur
code comme n'importe quel autre ; et [Ceti](https://www-celestial.github.io/ceti/) teste dans Firefox les apps web qu'ils
font.

## Pour aller plus loin

- [Premiers pas](docs/fr/book/first-steps.md) : en dix minutes, de rien jusqu'à éditer, lancer et déboguer un fichier.
- [L'édition](docs/fr/book/editing.md), [les fichiers et les buffers](docs/fr/book/files.md),
  [la recherche](docs/fr/book/search.md) et [chaque touche](docs/fr/book/keys.md).
- [Lancer et déboguer](docs/fr/book/running.md), [les erreurs dans les lignes](docs/fr/book/check.md),
  [les noms](docs/fr/book/names.md) et [Git](docs/fr/book/git.md).
- [Modifier Cemacs](docs/fr/book/customising.md) et [les recettes](docs/fr/book/recipes.md) : le premier démarrage crée
  `user/`, le dossier de vos changements, que `git pull` ne touche jamais ; vos réglages, vos touches et vos commandes y
  vont, et se rechargent pendant que Cemacs tourne.
- [Le dépannage](docs/fr/book/troubleshooting.md), quand quelque chose ne marche pas.

## Licence

MIT, voir [LICENSE](https://github.com/www-celestial/cemacs/blob/main/LICENSE). Les polices sont sous la SIL Open Font
License 1.1, dont les textes sont à côté d'elles, dans `fonts/`.
