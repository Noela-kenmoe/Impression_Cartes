# Répartition de l'équipe — Sujet AN2-29 : Imprimer un jeu de cartes

## Membres du binôme
- **KENMOE KAMGANG NOELA HERVANE** (GitHub : `Noela-kenmoe`)
- **MANI ZAMBO AUSTIN OLIVIER**

---

## Répartition des manques (liés à `docs/MANQUES.md`)

### 1. KENMOE KAMGANG NOELA HERVANE
- **Manque 1 — Gabarit de carte sur illustration :**
  - Ajout d'un outil / mode gabarit dans le panneau *Propriétés* (dimensions finales en mm, fond perdu, zone de sécurité).
  - Affichage des 3 rectangles concentriques par-dessus l'illustration active et cadrage/recadrage de l'illustration.
- **Manque 2 — Gestion du nombre d'exemplaires :**
  - Ajout du réglage de quantité (nombre d'exemplaires) associé à chaque gabarit de carte.

### 2. MANI ZAMBO AUSTIN OLIVIER
- **Manque 3 — Feuille d'impression A4 / A3 :**
  - Création de la vue / mise en page sur format normalisé A4 (210 × 297 mm) et A3 (297 × 420 mm) avec répétition automatique des exemplaires.
- **Manque 4 — Traits de coupe (*crop marks*) :**
  - Calcul et tracé automatique des traits de coupe alignés sur la taille finale de chaque carte (hors fond perdu).
- **Manque 5 — Export PNG à 300 DPI indépendant du zoom :**
  - Conversion exacte millimètres → pixels à 300 DPI (2480 × 3508 px en A4, 3508 × 4961 px en A3) et export hors écran via `NKImage` sans dépendre de la fenêtre ou du zoom.

---
##  REPARTITION DES TACHES SEMAINES 2
- **NOELA** :**
  - Implementation des test pour de gabarit de carte
  - Rédaction et mise en place du script de non_regression de l'équipe (scripts\non_regression.ps1)pour automatiser la compilation et la vérification des tests.


