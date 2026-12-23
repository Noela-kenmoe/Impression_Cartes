# NkRef : le dépôt de départ

NkRef est un tableau de références d'images, dans l'esprit de PureRef, construit sur le moteur Nkentseu de Rihen.
Ce dépôt est le point de départ du projet de décembre (AN 2) : un membre de l'équipe le fourche sur GitHub, l'autre y
est collaborateur. Les lignes de ce dépôt de départ ne comptent pour aucun membre.

## Ce qu'il te faut

- **Windows 10 ou 11, 64 bits.**
- **NKCode 1.7.1** : <https://github.com/Rihen-Universe/NKCode-Beta/releases/tag/v1.7.1>, l'archive
  `NKCode-win64.zip`. Décompresse-la où tu veux : tu obtiens un dossier `NKCode\`. Il apporte Jenga
  (`NKCode\tools\jenga.cmd`) et le compilateur avec lequel le kit est construit.
- **Le kit NKCanvasReseau 1.0.1** : <https://github.com/Rihen-Universe/Nkentseu-Kits/releases/tag/nkcanvasreseau-v1.0.1>,
  l'archive `NKCanvasReseau-1.0.1-windows-x86_64-clang18-libcxx-statique.zip`. Les empreintes sont dans
  `SHA256SUMS.txt`, sur la même page.

## Construire

1. Clone ta fourche, puis place-toi à sa racine (le dossier qui contient `NkRef.jenga`).
2. Décompresse le kit dans un dossier `Kits\` à la racine : tu dois obtenir `Kits\NKCanvasReseau\`. Le dossier
   `Kits\` n'est pas suivi par git (chaque membre a le sien).
3. Dans une invite de commandes, à la racine, remplace `C:\Outils` par le dossier où tu as décompressé NKCode :

   ```text
   C:\Outils\NKCode\tools\jenga.cmd build --config Debug
   ```

   La première construction prend environ une minute. La version optimisée : `--config Release`.

## Lancer

```text
Build\Bin\Debug-Windows\NkRef\NkRef.exe
```

## Sous Linux (Ubuntu 24.04)

Vérifié sous Ubuntu 24.04, avec le clang 18 d'Ubuntu. Les paquets de la machine d'essai :

```bash
sudo apt install clang lld libx11-dev libxrandr-dev libxext-dev libgl1-mesa-dev
```

1. NKCode 1.7.1 pour Linux : l'archive `NKCode-linux-x86_64.tar.gz`, sur la même page que pour Windows. Décompresse-la
   (`tar -xzf NKCode-linux-x86_64.tar.gz`) : tu obtiens un dossier `NKCode/`.
2. Le kit : l'archive `NKCanvasReseau-1.0.1-linux-x86_64-clang18-libstdcxx-statique.zip`, décompressée dans `Kits/` à
   la racine du dépôt (`Kits/NKCanvasReseau/`).
3. À la racine, remplace `~/Outils` par le dossier où tu as décompressé NKCode :

   ```bash
   ~/Outils/NKCode/tools/jenga build --config Debug
   ./Build/Bin/Debug-Linux/NkRef/NkRef
   ```

Glisse des images dans la fenêtre. La molette zoome sous le curseur ; le clic du milieu, ou Espace et glisser, déplace
la planche ; Ctrl+S enregistre la planche (un fichier `.nkref`), Ctrl+O en ouvre une.

## Ce que contient le dépôt

| Fichier | Ce qu'il fait |
| --- | --- |
| `NkRef.jenga` | L'espace Jenga : le projet NkRef, lié au kit par `usenkcanvasreseau()`. |
| `src/NkRef/main.cpp` | L'application : la fenêtre, les événements, le dessin, le panneau, les crochets d'essai. |
| `src/NkRef/NkRefBoard.h` | La planche : les images, leur place, la sélection, l'ordre. |
| `src/NkRef/NkRefFile.h` | Le format `.nkref` : enregistrer et rouvrir une planche. |
| `src/NkRef/NkRefView.h` | La vue : le zoom et le déplacement. |

## Les règles du projet

- **Aucune bibliothèque standard, nulle part** : ni `std::`, ni `<cstdio>`, ni `<cstring>`. Le moteur a ses
  équivalents : `NkVector`, `NkString`, `NkSnprintf`, `NkPrintfSortie`, le logger. Cherche dans les en-têtes du kit
  (`Kits\NKCanvasReseau\`) avant d'écrire quoi que ce soit.
- Dans les fichiers `.jenga`, les chemins partent de `%{wks.location}`.

## Les crochets d'essai, pour tes tests

NkRef se pilote sans souris ni clavier par des variables d'environnement, lues au démarrage. Chaque geste a lieu à
une image donnée (une image = un tour de la boucle d'affichage) :

| Variable | Valeur | Ce qu'elle fait |
| --- | --- | --- |
| `NK_FENETRE_CACHEE` | `1` | La fenêtre reste cachée. |
| `NK_AGENT_DROP` | `image:x:y:chemin` (plusieurs, séparés par `;`) | Dépose une image au point (x, y). |
| `NK_AGENT_ZOOM` | `image:facteur:x:y` | Zoome autour du point (x, y). |
| `NK_AGENT_SAVEAS` | `image:chemin` | Enregistre la planche dans ce fichier. |
| `NK_AGENT_OPEN` | `image:chemin` | Ouvre cette planche. |
| `NK_AGENT_EXIT` | `image` | Ferme NkRef. |

NkRef écrit ce qu'il fait sur sa sortie, par exemple `[NkRef] planche enregistree -> a.nkref (27740 octets)` ou
`[NkRef] planche ouverte <- a.nkref (1 images)` : un test lit ces lignes, ou le fichier `.nkref` enregistré. Une
capture d'écran d'une fenêtre cachée sort noire : pour un test, préfère la planche enregistrée.

Exemple, dans Git Bash, à la racine :

```bash
NK_FENETRE_CACHEE=1 NK_AGENT_DROP="5:100:100:C:\\images\\chat.png" NK_AGENT_SAVEAS="20:essai.nkref" \
NK_AGENT_EXIT=30 ./Build/Bin/Debug-Windows/NkRef/NkRef.exe
```

## Les versions

- Le kit : **NKCanvasReseau 1.0.1** (Windows x86_64, clang 18, libc++).
- Le compilateur : celui de **NKCode 1.7.1**.
- NkRef : la version 0.3.1 (<https://github.com/Rihen-Universe/NkRef-Releases>), plus les corrections qui ont suivi
  (une planche glissée dans la fenêtre s'ouvre) et le retrait de la bibliothèque standard.

## Vérification de non-régression

Depuis la racine du dépôt, lancez scripts/non_regression.ps1 dans PowerShell.
Assurez-vous que Jenga, fourni avec NKCode 1.7.1, et clang++ sont disponibles.
Ce script compile NkRef, compile chaque test C++, puis exécute toute la suite,
y compris les vérifications d'import, d'annulation, de rétablissement et de
compatibilité avec les planches NKRF version 1.

Dans NkRef, faites un clic droit puis choisissez Ajouter une image.
Sélectionnez le fichier dans la fenêtre de choix. Ctrl+Z annule le dernier
ajout par ce sélecteur et Ctrl+Maj+Z le rétablit.

Après la compilation Debug, lancez depuis PowerShell
    .\tests\verifier-tout.ps1

Le script vérifie l’ajout, l’annulation, le rétablissement et la lecture
d’une planche NKRF v1. Le choix dans la fenêtre native reste à essayer
manuellement. Les besoins et la répartition restent à confirmer avec
l’artiste et Noela. Les observations disponibles sont dans docs/MANQUES.md.