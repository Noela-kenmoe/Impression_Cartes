# Format des planches

NkRef utilise le format binaire NKRF version 1. Cette contribution conserve
le format existant. Les nombres sont écrits dans l’ordre natif des machines
prises en charge par ce projet, little-endian dans la description du code.

Le fichier contient la signature NKRF, la version, la position et le zoom
de la vue, le thème et la grille. Chaque image conserve sa position, son
échelle, sa rotation, son opacité, ses miroirs, ses dimensions affichées et
les octets de son image source. Les traits contiennent leur couleur, leur
épaisseur et leurs points.

Le choix de fichier utilise le même chargement que le glisser-déposer.
L’historique du dernier import existe uniquement pendant la session et
n’est pas enregistré. Une planche rouverte conserve les images et les
traits, mais ne récupère pas cet historique.

Le script tests/verifier-import.ps1 vérifie la lecture et la réécriture
d’une petite planche construite selon le format v1.