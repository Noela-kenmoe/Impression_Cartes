# Décisions

## S2 et S3 — Proposition du 18 décembre 2026

Problème observé pendant la prise en main : un fichier copié depuis
l’Explorateur n’a pas été ajouté par Ctrl+V.

Deux options ont été considérées. Étendre le traitement du presse-papiers
aux fichiers de l’Explorateur demanderait de gérer leurs formats. Un choix
de fichier depuis le menu réutilise le chargement d’images de NkRef.

La branche d’Austin propose le second choix et permet d’annuler puis de
rétablir le dernier import. La priorité du besoin et la fusion doivent être
revues avec Noela après la séance avec l’artiste.
## Vérification de l’import proposé

Le script scripts/non_regression.ps1 a été exécuté sur Windows avec la
configuration Debug. L’ajout, l’annulation, le rétablissement et la lecture
de la planche NKRF v1 ont réussi. Le fichier v1 de référence est construit
par le script à partir de la description de NkRefFile.h.

Une copie du commit 68d61f0 a été compilée séparément. Le même script
y a échoué avec le message Nombre d images inattendu, car l’import par
le crochet de test n’existe pas encore. Le sélecteur natif et la prise
en main par l’artiste restent à vérifier manuellement.

Relecture de Noela et validation des besoins : à effectuer avant fusion.
## S3 — Intégration locale et limites

La branche de travail contient les apports du gabarit de Noela et les
calculs A4/A3 d’Austin. Les dimensions de la carte et du fond perdu sont
converties en micromètres pour placer les exemplaires et tracer les repères.
L’aperçu actuel montre une feuille schématique avec des cartes de même taille.
Il ne constitue pas encore un export PNG et ne mémorise pas les réglages.

Le test de l’import exerce l’ajout, l’annulation et le rétablissement.
Le test des traits vérifie aussi l’annulation de gestes à plusieurs points.
Le script de non-régression compile et exécute les tests de l’équipe.
La relecture de la demande de fusion par Noela reste à obtenir avant
la fusion de ces nouveaux changements dans main.

## S4 — Sauvegarde et reprise

Problème — Une coupure peut interrompre la planche ou son écriture. Le
fichier doit aussi conserver le gabarit et le nombre d’exemplaires.

Options — Écrire à chaque geste, ou écrire une copie périodique lorsque la
planche a changé. Une écriture directe risquerait de laisser une copie
incomplète.

Choix — Écrire une copie de reprise toutes les 15 secondes dans un fichier
temporaire, puis remplacer la copie précédente. Enregistrer les nouveaux
champs dans NKRF v2 et conserver la lecture de v1.

Raison — Cette fréquence limite les écritures et la perte possible entre
deux copies. Le remplacement conserve la copie précédente si l’écriture
du temporaire échoue. Une sauvegarde manuelle réussie retire la copie.

Vérification — Sur Windows, une instance de test avec un chemin de reprise
temporaire a été arrêtée de force après création de sa copie. La réouverture
a conservé l’image importée. Cette vérification ne remplace pas une séance
manuelle avec l’artiste ni la relecture de Noela.
