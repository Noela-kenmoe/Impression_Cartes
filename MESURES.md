# Mesures

## Référence S1

Austin a confirmé la compilation Debug et le lancement de NkRef sur Windows.
La durée et la mémoire de la tâche habituelle n’ont pas été relevées.
La machine et les mesures de référence restent à renseigner par chaque membre.

## Protocole proposé

Utiliser une planche de travail de l’artiste avec son accord. Noter la date,
la machine, le commit, la taille de la planche, la méthode et les résultats.
Mesurer le temps entre le début de l’ouverture et la planche utilisable.
Répéter dans les mêmes conditions après la modification.
## Mesure locale du 18 décembre 2026
Machine : AUSTIN_MANI / Microsoft Windows NT 10.0.26300.0 / AMD64 Family 23 Model 160 Stepping 0, AuthenticAMD
Configuration : Windows x86_64, Debug, NKCode 1.7.1 et kit 1.0.1.
Base : commit 68d61f0, compilé dans une copie temporaire. Après : branche austin/import-image, modifications locales.
Méthode : tests/mesurer-demarrage.ps1, trois lancements cachés de 30 images. Le temps inclut le lancement, les images et la fermeture. La mémoire est le maximum échantillonné toutes les 20 ms.

| Version | Essai | Durée en ms | Mémoire en Mio |
| --- | --- | --- | --- |
| Base | 1 | 2853 | 131.83 |
| Base | 2 | 1959 | 131.74 |
| Base | 3 | 1951 | 131.7 |
| Après | 1 | 2954 | 131.6 |
| Après | 2 | 2110 | 131.66 |
| Après | 3 | 1913 | 121.58 |

## Prise en main personnelle d’Austin

Sur Windows, la compilation Debug et le lancement ont réussi.
Le collage d’un fichier depuis l’Explorateur n’a pas donné d’ajout visible.
Le glisser dans NkRef a permis l’ajout, puis le déplacement et le zoom.
Le temps de cette action et le nombre de gestes n’ont pas été mesurés.
Pour une prochaine séance, noter le fichier utilisé, le début, la fin,
les gestes et les hésitations avec l’accord de l’artiste.