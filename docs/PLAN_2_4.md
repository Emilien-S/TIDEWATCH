# TIDEWATCH 2.4 — Première boucle de gameplay

## Objectif
Passer d'une scène de démonstration à une première expérience jouable, tout en conservant le projet Godot 4 gratuit.

## Contenu prévu
- Une mission courte dans Port Azur : retrouver et récupérer trois colis.
- Des objets interactifs avec retour visuel et compteur de progression.
- Une indication de mission lisible sur l'interface tactile.
- Des interactions cohérentes au clavier et sur écran Android.
- Une vérification automatique de l'import et du lancement dans Godot headless.

## Critères de validation
1. Le projet s'importe sans erreur dans Godot 4.6.1.
2. La scène principale démarre en mode headless.
3. Les objets de mission sont créés au lancement.
4. La collecte ne peut compter deux fois le même objet.
5. La mission affiche un état terminé après trois collectes.

## Limites connues
Cette étape ne fournit pas encore un APK Android. Les modèles de personnages, véhicules et bâtiments restent en grande partie procéduraux ; un véritable saut graphique demandera l'intégration de modèles 3D externes avec licences compatibles.
