
# Format de fichier `.nkref` (NKRF)

Ce document décrit la structure binaire d’une planche enregistrée au format `.nkref`, la gestion du numéro de version pour la rétrocompatibilité, ainsi que ce qui est conservé ou perdu lors d’un cycle d’enregistrement et de réouverture (*round-trip*).

## 1. En-tête et version actuelle

Le format binaire **NKRF v1** est stocké en *little-endian* dans un ordre d’écriture strictement fixe (deux enregistrements successifs de la même planche produisent des octets identiques).

| Champ | Type | Description |
| :--- | :--- | :--- |
| Identifiant magique | `4 octets` | `’N’ ‘K’ ‘R’ ‘F’` |
| Numéro de version | `u32` | `version = 1` |

## 2. Structure binaire détaillée (v1)

1. **Paramètres de la vue**
   - `f32 view.cx, view.cy, view.zoom` : position et zoom de la caméra.
   - `u8 themeSombre` : état du thème sombre.
   - `u8 pad[3]` : octets de bourrage (alignement).
2. **Éléments / images (`u32 nItems`)**
   Pour chaque item :
   - `f32 posX, posY, scale, rotationDeg, opacity` : transformation et opacité.
   - `u8 mirrorX, mirrorY, pad, pad` : symétries horizontale/verticale et alignement.
   - `u32 texW, texH` : taille affichée (post-réduction).
   - `u32 srcLen + octets` : fichier image d’origine intact (embarqué directement ; un collage depuis le presse-papiers est encodé en PNG).
3. **Traits (`u32 nStrokes`)**
   Pour chaque trait :
   - `u8 r, g, b, a` : couleur RGBA.
   - `f32 widthWorld` : épaisseur dans le repère monde.
   - `u32 nPoints + f32 x, y…` : nombre de points et coordonnées.

## 3. Rétrocompatibilité et évolution de version

Lorsque l’équipe ajoute une nouvelle information à une planche (passage à une future `version = 2`) :
- Le lecteur lit en premier les 4 lettres `’N’ ‘K’ ‘R’ ‘F’` puis l’entier `u32 version`.
- Si `version == 1`, le lecteur ne lit que les champs de la v1 et initialise tout nouveau champ de la v2 avec une valeur par défaut sûre.
- Si `version == 2`, le lecteur lit les champs de la v1 puis les nouveaux champs ajoutés à la suite.
- Un test unitaire doit vérifier qu’une ancienne planche `NKRF v1` s’ouvre toujours sans erreur après ajout de nouveaux champs.

## 4. Ce qui est conservé et ce qui est perdu à la réouverture

- **Conservé :**
  - Les octets du fichier image d’origine sont embarqués intacts (`srcLen + octets`). Le plafond d’affichage de `4096 px` ne fait perdre aucune donnée de l’image source.
  - Les transformations, symétries, opacité, paramètres de vue, thème sombre et tous les traits vectoriels.
- **Perdu lors de l’enregistrement / réouverture :**
  - Le chemin d’origine du fichier image sur le disque (jamais enregistré, afin que la planche reste portable d’une machine à l’autre).
  - Tout état purement temporaire en mémoire non présent dans le format binaire (sélection courante, historique d’annulation/rétablissement, etc.).

