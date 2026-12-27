# Format des planches

NkRef utilise le format binaire NKRF. Les nombres sont écrits dans l’ordre
natif des machines prises en charge, little-endian sur Windows x86_64.

Après la signature NKRF et le numéro de version, le fichier contient la
position et le zoom de la vue, le thème, la grille et les images. Chaque
image conserve sa position, son échelle, sa rotation, son opacité, ses
miroirs, ses dimensions et les octets de sa source. Les traits conservent
leur couleur, leur épaisseur et leurs points.

La version 2 ajoute après les traits un gabarit par image, avec son état
d’activation, son origine, ses dimensions, son fond perdu, sa marge sûre et
son nombre d’exemplaires. Le format de feuille A4 ou A3 est écrit ensuite.
Le lecteur reconnaît les versions 1 et 2. Une ancienne planche reçoit les
réglages par défaut à la lecture. Une sauvegarde produit la version 2.

L’historique d’annulation du dernier import reste limité à la session.
La sélection active et l’aperçu ouvert ne sont pas enregistrés. La copie de
reprise utilise le même format et reste séparée du fichier de travail.
Elle est remplacée après écriture dans un fichier temporaire adjacent.

Le script scripts/non_regression.ps1 vérifie notamment la lecture d’une
planche v1 et sa conversion en v2. Le test tests/TestNkrefCompare.cpp
ouvre aussi la planche ancienne fournie dans tests/Fixtures.
