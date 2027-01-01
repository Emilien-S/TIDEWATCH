#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$ROOT/assets/cc0_city_kit"
BASE="https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main"

mkdir -p "$DEST"
FILES=(
  "comercial/loja_esquina.glb"
  "comercial/loja_simples.glb"
  "comercial/mercado.glb"
  "residencial/casa_simples.glb"
  "residencial/casa_sobrado.glb"
  "ruas/asfalto_reta.glb"
  "ruas/calcada.glb"
  "ruas/asfalto_faixa_pedestre.glb"
  "mobiliario/poste_luz.glb"
  "mobiliario/banco_praca.glb"
  "vegetacao/arbustos.glb"
  "vegetacao/ipe_amarelo.glb"
  "veiculos/carro.glb"
  "veiculos/carro_eletrico.glb"
)

for file in "${FILES[@]}"; do
  mkdir -p "$DEST/$(dirname "$file")"
  echo "Téléchargement : $file"
  curl --fail --location --retry 3 "$BASE/models/$file" --output "$DEST/$file"
done

curl --fail --location --retry 3 "$BASE/LICENSE" --output "$DEST/LICENSE"
curl --fail --location --retry 3 "$BASE/CITATION.cff" --output "$DEST/CITATION.cff"

cat > "$DEST/ASSETS_README_FR.txt" <<'EOF'
TIDEWATCH — ressources 3D externes
Kit : Low Poly City Kit, kayquer
Source : https://github.com/kayquer/kit-cidade-lowpoly
Licence : CC0 1.0 (domaine public)
Les fichiers GLB sont téléchargés séparément par tools/fetch_assets.sh.
Le kit source est indépendant du projet TIDEWATCH. Vérifier les dimensions et
l'orientation de chaque modèle avant son intégration dans une scène.
EOF

echo "Import terminé : $DEST"
