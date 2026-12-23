# Rôle des fichiers du projet

Ce registre explique pourquoi les fichiers de la branche d’Austin existent.
Il distingue les livrables liés aux consignes, les fichiers nécessaires pour
les réaliser et les documents de suivi choisis par l’équipe.

Le professeur demande des résultats à chaque jalon. Il n’a pas imposé tous
les noms de fichiers ci-dessous. Une mention « soutien » indique un choix
d’organisation, pas une exigence supplémentaire du cours.

## Fichiers ajoutés dans la branche

| Fichier | Rôle | Justification |
| --- | --- | --- |
| src/NkRef/Austin/ImportImage.h | Déclare l’historique d’annulation et de rétablissement du dernier import. | Nécessaire pour séparer cette contribution du gros fichier de l’application. |
| src/NkRef/Austin/main.cpp | Implémente cet historique. Malgré son nom, ce fichier ne contient pas le point d’entrée de l’application. | Le point d’entrée reste dans src/NkRef/main.cpp. Cette séparation rend la contribution repérable. |
| src/NkRef/Austin/README.md | Explique où se trouve le code d’Austin et comment il se relie à NkRef. | Soutien à la lecture du code, choisi par l’équipe. |
| src/NkRef/Austin/PrintSheet.h | Déclare les formats de feuille, les dimensions, le placement et les traits de coupe. | Supporte les manques A4/A3 et traits de coupe attribués à Austin dans EQUIPE.md. |
| src/NkRef/Austin/PrintSheet.cpp | Calcule le placement des cartes et les repères de coupe. | Implémente le calcul derrière l’aperçu de feuille. |
| tests/PrintSheetTest.cpp | Vérifie le placement A4/A3, les limites de placement et les traits de coupe. | Preuve automatisée du calcul ajouté. Le test n’est pas le lanceur de toute la suite. |
| tests/TestCardTemplate.cpp | Vérifie les zones trim, bleed, safe et la conversion millimètres-pixels du gabarit. | Le fichier de test était auparavant sous src/NkRef. Il a été déplacé ici pour que son main de test ne fasse pas partie de l’application NkRef. |
| tests/mesurer-demarrage.ps1 | Mesure trois démarrages de NkRef et son pic mémoire. | Soutien aux mesures avant/après. Les résultats consignés sont dans MESURES.md. |
| CREDITS.md | Attribue l’origine du projet, de l’aide de Codex et des apports des membres. | Soutien à la transparence des contributions. Ce fichier n’est pas un livrable nommé par le professeur. |
| MESURES.md | Consigne la mesure de référence disponible et ses limites. | Sert à garder les mesures et leur protocole ensemble. Les mesures de chaque membre restent à compléter selon le travail demandé. |
| MODE_EMPLOI.md | Présente les gestes actuels de NkRef et l’aperçu de feuille. | Sert au mode d’emploi demandé au jalon 4. Le jalon 4 demande le résultat, pas ce nom de fichier particulier. |
| docs/prise-en-main-austin.md | Décrit l’essai personnel d’Austin avec l’installation, le collage et le glisser-déposer. | Documente une prise en main complémentaire. Elle ne remplace pas la séance d’observation d’un artiste demandée par le projet. |

## Fichiers du dépôt déjà présents et modifiés

| Fichier | Rôle du fichier dans le projet | Pourquoi il a été modifié |
| --- | --- | --- |
| src/NkRef/main.cpp | Point d’entrée et boucle de l’application NkRef. | Relie l’import, l’annulation, le rétablissement et l’aperçu au menu et au clavier. |
| scripts/non_regression.ps1 | Lanceur de la suite de non-régression de l’équipe. | Centralise la compilation de NkRef, la compilation des tests C++ et leur exécution, puis vérifie l’import et le format v1. Il ajoute aussi le dossier des DLL de clang au PATH pendant le test. |
| README.md | Installation, compilation et aperçu du dépôt. | Explique comment lancer le script de non-régression. |
| FORMAT.md | Description du fichier de planche NKRF. | Précise que la version reste 1 et où la compatibilité est vérifiée. |
| DECISIONS.md | Choix de conception et résultats de vérification. | Relie les essais actuels au script central et explique les limites de l’aperçu. |
| EQUIPE.md | Répartition des manques entre Austin et Noela. | Sert de référence pour le travail attribué à chacun. |
| docs/MANQUES.md | Observations et manques relevés pour l’usage des cartes. | Contient les besoins de l’équipe et renvoie à la prise en main complémentaire d’Austin. |

## Scripts de test regroupés

La suite est lancée par scripts/non_regression.ps1. Les fichiers suivants
ont été retirés quand leurs vérifications ont été reprises dans ce script :

- tests/verifier-equipe.ps1
- tests/verifier-import.ps1
- tests/verifier-impression.ps1
- tests/verifier-tout.ps1

Les fichiers source des tests restent dans tests. Ils contiennent les
vérifications particulières. Le script central les compile puis lance tous
les tests au même endroit.

## Règle de suivi pour la suite

Avant d’ajouter un fichier ou un dossier, noter ici son rôle, la consigne
qu’il soutient et la raison pour laquelle un fichier déjà présent ne suffit
pas. Si le professeur n’a pas demandé directement ce fichier, l’indiquer
comme choix de soutien de l’équipe. Après chaque changement, vérifier que
ce registre correspond aux fichiers réellement présents dans Git.