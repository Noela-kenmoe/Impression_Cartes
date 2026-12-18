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

Le script tests/verifier-tout.ps1 a été exécuté sur Windows avec la
configuration Debug. L’ajout, l’annulation, le rétablissement et la lecture
de la planche NKRF v1 ont réussi. Le fichier v1 de référence est construit
par le script à partir de la description de NkRefFile.h.

Une copie du commit 68d61f0 a été compilée séparément. Le même script
y a échoué avec le message Nombre d images inattendu, car l’import par
le crochet de test n’existe pas encore. Le sélecteur natif et la prise
en main par l’artiste restent à vérifier manuellement.

Relecture de Noela et validation des besoins : à effectuer avant fusion.