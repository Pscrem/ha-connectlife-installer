#!/bin/sh
set -e

DEST=/homeassistant/custom_components
WORK=/tmp/work

if [ ! -f /homeassistant/configuration.yaml ]; then
  echo "ERRORE: /homeassistant/configuration.yaml non trovato, la cartella di configurazione non e' montata."
  exit 1
fi

mkdir -p "$DEST" "$WORK"
cd "$WORK"

echo "== Scarico ConnectLife (oyvindwe/connectlife-ha) =="
URL=""
if curl -fsSL https://api.github.com/repos/oyvindwe/connectlife-ha/releases/latest -o rel.json; then
  URL=$(grep -o '"zipball_url": *"[^"]*"' rel.json | head -n1 | cut -d'"' -f4)
fi
if [ -z "$URL" ]; then
  echo "Nessuna release trovata, uso il ramo principale."
  URL="https://github.com/oyvindwe/connectlife-ha/archive/refs/heads/main.zip"
fi
curl -fsSL -L "$URL" -o cl.zip
mkdir -p cl
unzip -q cl.zip -d cl
SRC=$(find cl -type d -path '*/custom_components/connectlife' | head -n1)
if [ -z "$SRC" ]; then
  echo "ERRORE: cartella connectlife non trovata nello zip."
  exit 1
fi
rm -rf "$DEST/connectlife"
cp -r "$SRC" "$DEST/connectlife"
echo "OK: installato in $DEST/connectlife"

if grep -q '"install_hacs": *true' /data/options.json 2>/dev/null; then
  echo "== Scarico HACS =="
  curl -fsSL -L https://github.com/hacs/integration/releases/latest/download/hacs.zip -o hacs.zip
  rm -rf "$DEST/hacs"
  mkdir -p "$DEST/hacs"
  unzip -q hacs.zip -d "$DEST/hacs"
  echo "OK: HACS installato in $DEST/hacs"
fi

echo ""
echo "FATTO. Ora riavvia Home Assistant (Impostazioni > Sistema > Riavvia)."
