#!/bin/bash
# generar-url.sh — Paso 2: crea un bucket y una signed URL de escritura (1h)
# La audiencia NO ejecuta esto: el presentador reparte la URL resultante.
set -e
PROYECTO=$(gcloud config get-value project)
BUCKET="exfil-lab-${PROYECTO##*-}-$(date +%s | tail -c 5)"

echo "[*] creando bucket gs://$BUCKET ..."
gcloud storage buckets create "gs://$BUCKET" --location=us-central1 --quiet

echo "[*] creando service account exfil-sa ..."
gcloud iam service-accounts create exfil-sa --display-name="exfil demo" --quiet 2>/dev/null || true
SA="exfil-sa@${PROYECTO}.iam.gserviceaccount.com"
gcloud storage buckets add-iam-policy-binding "gs://$BUCKET" \
  --member="serviceAccount:$SA" --role="roles/storage.objectAdmin" --quiet

echo "[*] firmando URL de escritura (válida 1 hora) ..."
gcloud iam service-accounts keys create /tmp/exfil-sa.json --iam-account="$SA" --quiet
gcloud storage sign-url "gs://$BUCKET/passwords.txt" \
  --private-key-file=/tmp/exfil-sa.json --http-verb=PUT \
  --content-type="text/plain" --duration=1h

echo
echo "[✔] Reparte la URL de arriba. Al terminar el taller:"
echo "    gcloud storage rm -r gs://$BUCKET"
echo "    gcloud iam service-accounts delete $SA --quiet"
