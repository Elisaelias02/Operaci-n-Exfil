# Deploy del teamserver (presentador) — T-1h

```bash
cd c2
gcloud run deploy exfil-ops --source . --region us-central1 --allow-unauthenticated
```

Abre la URL `https://exfil-ops-xxx.run.app` → verás la consola EXFIL-OPS.
Ponla a pantalla completa: es el centro de mando del taller.

**Plan B sin nube:** `python3 c2/c2.py` y la sala apunta a `http://TU-IP:8443`.

**Limpieza (al terminar):**

```bash
gcloud run services delete exfil-ops --region us-central1
```
