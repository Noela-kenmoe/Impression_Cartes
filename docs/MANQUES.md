
 # Analyse des manques — Sujet AN2-29 : Imprimer un jeu de cartes

## Séance d’observation utilisateur
- **Artiste observé€ :** NGONO MBARGA FRANCK-HENRY 
- **Contexte :** Préparation d’une planche d’impression de cartes de jeu de société (format Poker 63,5 × 88,9 mm) sur feuille A4 à partir d’illustrations importées dans NkRef.
- **Ce que permet l’interface actuelle :** 
1. importer des images : l'artiste léa fait en 1 minutes 15s 
2. les déplacer/redimensionner à l’œil, faire un miroir X/Y, ajuster l’opacité, ranger en vrac (`Pack Ctrl+P`) et dessiner à main levée avec l’outil Crayon : l'artiste l'a fait en 2 minutes 30 s.


## Liste des manques constatés (avec mesures)

### Manque 1 : Aucun gabarit de carte calibré (taille finale, fond perdu, zone de sécurité)
- **Dans l’interface actuelle :** L’image sélectionnée n’affiche qu’un cadre de transformation libre en pixels écran. Aucun panneau ni outil ne permet de définir une taille physique en millimètres, un fond perdu (*bleed*) ou une zone de sécurité.
- **Contournement actuel & mesure :** L’artiste doit activer `Mode crayon (D)` et tracer à la main des repères approximatifs autour de l’illustration (~14 gestes : sélection du crayon, choix couleur, tracé de 4 lignes × 3 zones, repositionnement), sans aucune garantie de dimensions réelles (écart constaté à l’œil, ~45 secondes par carte).

### Manque 2 : Impossible d’indiquer le nombre d’exemplaires d’une carte
- **Dans l’interface actuelle :** Le panneau *Image active* ne propose que `Opacite`, `Miroir X`, `Miroir Y` et `Supprimer`. Il n’existe aucun champ **Nombre d’exemplaires**.
- **Contournement actuel & mesure :** Pour obtenir 3 exemplaires d’une même carte, l’artiste doit réimporter le fichier image 3 fois depuis l’explorateur et le recalibrer à chaque fois (~6 clics et glisser-déposer par copie supplémentaire, soit ~25 secondes par exemplaire).

### Manque 3 : Pas de vue « Feuille d’impression » au format A4 ou A3
- **Dans l’interface actuelle :** La planche est un espace infini sans limites de page. Le bouton `Pack (Ctrl+P)` regroupe les images sans contrainte de format papier ISO (A4 : 210 × 297 mm ou A3 : 297 × 420 mm) ni marges d’impression.
- **Contournement actuel & mesure :** L’artiste ne peut pas savoir combien de cartes tiennent réellement sur une feuille A4 ou A3 ni si ses cartes dépassent la zone imprimable (impossibilité totale de vérifier la mise en page avant impression, 100 % d’échec sans logiciel externe).

### Manque 4 : Absence de traits de coupe (*crop marks*)
- **Observation dans l’interface actuelle :** Aucune option ne génère de repères de découpe alignés sur la taille finale des cartes.
- **Contournement actuel & mesure :** L’artiste devrait tracer 8 petits traits par carte à la main avec l’outil Crayon (8 gestes par carte × 6 cartes = 48 gestes manuels), avec un alignement imprécis inutilisable au massicot.

### Manque 5 : Aucun export PNG à 300 DPI indépendant du zoom
- **Dans l’interface actuelle :** L’interface ne possède aucun bouton d’export haute résolution. L’affichage dépend uniquement du zoom courant de la fenêtre (`Glisser le fond = fenetre`).
- **Contournement actuel & mesure :** Le seul moyen de récupérer un fichier image est de faire une capture d’écran système (3 gestes : raccourci capture, sélection de zone, enregistrement), ce qui produit une image à la résolution de l’écran (~96 DPI au lieu de 300 DPI) et fausse complètement les dimensions en millimètres à l’impression.

## Prise en main complémentaire

Austin a également décrit sa prise en main comme étudiant du binôme.
Son déroulement et les limites de ses mesures figurent dans
docs/prise-en-main-austin.md. Cette observation personnelle complète
les informations de la séance indiquée plus haut.

