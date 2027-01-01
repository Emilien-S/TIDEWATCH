# Ressources 3D gratuites — TIDEWATCH

Le projet peut récupérer un premier lot de modèles GLB issus du **Low Poly City Kit** de kayquer.

- Source : https://github.com/kayquer/kit-cidade-lowpoly
- Licence annoncée par l'auteur : CC0 1.0
- Usage : personnel et commercial, modification et redistribution autorisées selon la licence CC0.
- Formats : GLB (glTF 2.0), importables dans Godot 4.

## Télécharger les modèles

Depuis la racine du dépôt, exécuter :

```bash
bash tools/fetch_assets.sh
```

Les fichiers sont placés dans `assets/cc0_city_kit/`. Le script conserve aussi la licence et les informations de citation du kit.

## Ressources sélectionnées

Le lot comprend des commerces, maisons, routes, trottoirs, passages piétons, lampadaires, végétation et voitures.

## Étape d'intégration

Les fichiers sont d'abord récupérés et importés. Avant de remplacer les meshes procéduraux dans les scènes, chaque modèle doit être contrôlé dans Godot : dimensions, orientation, point d'origine, matériaux, collisions et performances mobiles. Cette vérification évite les bâtiments démesurés, les objets inversés ou les modèles trop lourds.
