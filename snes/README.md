# TIDEWATCH — prototype SNES

Ce dossier contient une première preuve de concept en C destinée à PVSnesLib.

## Contenu

- `src/main.c` : petite scène de rue en vue de dessus, personnage `@`, trois colis numérotés.
- Déplacement : croix directionnelle.
- Ramassage : bouton A à proximité d'un colis.
- Collision : limites de la rue et empreintes de bâtiments.
- Objectif : ramasser les trois colis et afficher la fin de mission.

## Compiler

1. Installer PVSnesLib depuis le dépôt officiel : https://github.com/alekmaul/pvsneslib
2. Configurer la variable d'environnement `PVSNESLIB_HOME` vers le dossier d'installation.
3. Depuis ce dossier `snes`, lancer `make clean`, puis `make`.
4. Le Makefile s'appuie sur les règles officielles `devkitsnes/snes_rules`. La ROM attendue est `tidewatch_snes_test.sfc`.
5. Ouvrir la ROM dans un émulateur SNES et tester les quatre directions, les collisions et la collecte des trois colis.

Sous Windows, utiliser le terminal MSYS2 UCRT64 fourni/recommandé par la documentation PVSnesLib.

## Limites de cette première version

Cette version est volontairement un prototype de logique et d'entrée manette avec affichage texte sur la console SNES. Ce n'est pas encore la version pixel-art finale : les tuiles de décor, les sprites animés, les palettes dédiées et les sons viendront après validation du fonctionnement de base.

La ROM n'a pas encore été compilée ni testée dans un émulateur dans cette étape. Il faut installer PVSnesLib pour produire le fichier `.sfc`.
