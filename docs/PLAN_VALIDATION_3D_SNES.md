# TIDEWATCH — preuve de concept 3D / Super Nintendo

## Décision de périmètre

Cette branche sert à valider le concept avant toute extension importante du monde.
La démo 3D existante de Port Azur est le banc d'essai : une rue, un personnage contrôlable, des collisions, des véhicules simples, une interaction de commerce et une mission de collecte de trois colis. On ne développe pas de nouvelle zone tant que les tests ci-dessous ne sont pas validés.

## Point technique essentiel

Le projet Godot 4 en 3D ne peut pas être compilé tel quel en ROM Super Nintendo. Godot et son moteur 3D ne ciblent pas le processeur ni les circuits graphiques de la SNES.

La stratégie réaliste est une adaptation parallèle de la même tranche de jeu :
- conserver dans Godot la démo 3D de référence ;
- reconstruire la même rue et la même mission en 2D 16 bits, avec tuiles, palettes, sprites et une caméra adaptée ;
- partager les règles de jeu et les données de conception, mais pas le moteur ni les ressources 3D telles quelles ;
- compiler séparément le prototype SNES avec un SDK dédié comme PVSnesLib, puis le tester dans un émulateur précis.

PVSnesLib est un kit gratuit et open source pour développer en C/assembleur 65816, gérer graphismes, sprites, manette et audio, puis produire une ROM SNES. Documentation : https://alekmaul.github.io/pvsneslib/

## Tranche de jeu à valider

1. Déplacement du personnage dans la rue.
2. Détection des collisions avec les bâtiments et les limites de la chaussée.
3. Ramassage d'un colis à proximité (interaction).
4. Affichage de l'objectif et du compteur de progression.
5. Fin de mission après trois colis.
6. Sur mobile : commandes tactiles utilisables sans clavier.

## Matrice de validation

| Test | Godot 3D | Adaptation SNES |
|---|---|---|
| Déplacement et limites | Vérifier clavier et tactile | Refaire en déplacement 2D sur grille/plan |
| Collisions | Vérifier murs, trottoirs et colis | Définir les zones solides dans la carte de tuiles |
| Mission 3 colis | Vérifier collecte unique et fin | Vérifier compteur, disparition du colis et victoire |
| Lisibilité | Vérifier HUD et repères 3D | Vérifier lisibilité en résolution et palette SNES |
| Performance | Vérifier sur Android réel | Vérifier budget CPU, VRAM, tiles, sprites et ROM |
| Conduite | Hors périmètre de la première validation | Ne pas engager avant validation séparée |

## Contraintes SNES à prendre en compte

- Le décor doit être préparé en tuiles et tilemaps, et non comme une scène 3D libre.
- Les sprites matériels ont des tailles et des palettes limitées ; la documentation PVSnesLib décrit jusqu'à 128 entrées OAM, des sprites 16 couleurs et deux tailles actives.
- Le Mode 7 peut simuler rotation et mise à l'échelle d'un plan, mais ne remplace pas un moteur 3D moderne.
- Les modèles GLB du kit urbain ne sont pas directement utilisables sur SNES : il faudra créer des sprites et des tuiles 2D inspirés des formes et couleurs retenues.
- Le prototype SNES devra être compilé en ROM et testé dans un émulateur avant de conclure à sa faisabilité.

## Critères de décision avant extension

On ne passe pas à une grande ville, à une conduite complexe ou à une longue campagne avant d'avoir :
- validé la boucle de jeu dans la démo 3D ;
- reproduit déplacement, colis et victoire dans un prototype SNES distinct ;
- mesuré les limites de mémoire graphique, de palettes, de sprites et de performance ;
- confirmé une compilation ROM et un lancement dans un émulateur SNES.

## Ce qui n'est pas encore validé

À ce stade, le dépôt contient une démo Godot dont l'import et le lancement de la scène ont été vérifiés en CI. Cela ne prouve pas encore que toutes les interactions sont jouables sans défaut sur téléphone. Aucun binaire ROM SNES n'est produit par cette branche à ce stade.
