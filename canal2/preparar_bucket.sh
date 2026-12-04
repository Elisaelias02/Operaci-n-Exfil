#!/bin/bash
# preparar_bucket.sh — Canal 2: crea el bucket y firma un enlace de subida (válido 1 h)
# Lo corre el presentador UNA VEZ y reparte el enlace que imprime al final.
set -e
PROYECTO=$(gcloud config get-value project)
BUCKET="exfil-lab-$(date +%s | tail -c 6)"

echo "[*] creando bucket gs://$BUCKET ..."
gcloud storage buckets create "gs://$BUCKET" --location=us-central1 --quiet

echo "[*] preparando identidad de firma (service account 'firmante') ..."
gcloud iam service-accounts create firmante --display-name="firmante exfil lab" --quiet 2>/dev/null || true
CUENTA="firmante@${PROYECTO}.iam.gserviceaccount.com"
gcloud storage buckets add-iam-policy-binding "gs://$BUCKET" \
  --member="serviceAccount:$CUENTA" --role="roles/storage.objectAdmin" --quiet
gcloud iam service-accounts keys create /tmp/firmante.json --iam-account="$CUENTA" --quiet

echo "[*] firmando enlace de escritura (PUT, 1 hora) ..."
gcloud storage sign-url "gs://$BUCKET/tesoro.txt" \
  --private-key-file=/tmp/firmante.json --http-verb=PUT \
  --content-type="text/plain" --duration=1h

echo
echo "[✔] Reparte el enlace de arriba. Al terminar el taller limpia con:"
echo "    gcloud storage rm -r gs://$BUCKET"
echo "    gcloud iam service-accounts delete $CUENTA --quiet"
