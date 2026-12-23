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

Le script scripts/non_regression.ps1 vérifie la lecture et la réécriture
d’une petite planche construite selon le format v1.
## Compatibilité et limites

Les nouveaux calculs de placement et l’aperçu A4/A3 sont temporaires.
La version reste 1 car aucun champ n’a été ajouté au fichier. Les réglages
de gabarit et de feuille ne sont donc pas conservés à la réouverture.
Si ces réglages doivent être enregistrés, il faudra définir une version
suivante et conserver un lecteur pour les fichiers version 1.

Le test tests/TestNkrefCompare.cpp ouvre la planche ancienne fournie dans
tests/Fixtures. Le test scripts/non_regression.ps1 vérifie aussi la lecture
et la réécriture à l’identique d’une petite planche version 1.
