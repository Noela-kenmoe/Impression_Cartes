#!/usr/bin/env bash
set -euo pipefail

NKREF_EXE="Build/Bin/Debug-Windows/NkRef/NkRef.exe"
IMG_PATH="tests/Fixtures/test.png"
OUT_NKREF="essai.nkref"

rm -f "$OUT_NKREF"

# 1. Deposer une image, enregistrer et fermer (fenetre cachee)
LOG_SAVE=$(
  NK_FENETRE_CACHEE=1 \
  NK_AGENT_DROP="5:100:100:${IMG_PATH}" \
  NK_AGENT_SAVEAS="20:${OUT_NKREF}" \
  NK_AGENT_EXIT="30" \
  "$NKREF_EXE" 2>&1
)
echo "$LOG_SAVE"

if ! echo "$LOG_SAVE" | grep -q "\[NkRef\] planche enregistree -> ${OUT_NKREF}"; then
  echo "[ECHEC] Enregistrement non confirme sur la sortie moteur"
  exit 1
fi

if [ ! -s "$OUT_NKREF" ]; then
  echo "[ECHEC] Fichier ${OUT_NKREF} absent ou vide"
  exit 1
fi

# 2. Rouvrir la planche et verifier la sortie moteur
LOG_OPEN=$(
  NK_FENETRE_CACHEE=1 \
  NK_AGENT_OPEN="5:${OUT_NKREF}" \
  NK_AGENT_EXIT="15" \
  "$NKREF_EXE" 2>&1
)
echo "$LOG_OPEN"

if ! echo "$LOG_OPEN" | grep -q "\[NkRef\] planche ouverte <- ${OUT_NKREF} (1 images)"; then
  echo "[ECHEC] Reouverture non confirmee (1 image attendue)"
  exit 1
fi

echo "[SUCCES] Cycle depot -> sauvegarde -> reouverture valide."

