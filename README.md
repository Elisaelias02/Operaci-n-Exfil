# Operación Exfil — kit del taller

**Sacar los datos sin que nadie levante la vista. Todo en GCP, todo con Python stdlib.**

Tres canales de exfiltración, de menos a más sigiloso. La sala los construye
en orden y al final mira sus propios logs: ¿cuáles habrían detectado?

| Paso | Canal | Servicio GCP | ¿Qué ve el firewall? |
|------|-------|--------------|----------------------|
| 1 | Subida directa al C2 | Cloud Run (`exfil-ops`) | HTTPS a `*.run.app` |
| 2 | Signed URL a un bucket | Cloud Storage | HTTPS a `storage.googleapis.com` — una app normal |
| 3 | Fragmentos en consultas DNS | VM e2-micro (buzón UDP 53) | "solo DNS"… que no es solo DNS |

## Estructura

- `c2/` — teamserver con consola EXFIL-OPS (el presentador lo despliega a Cloud Run)
- `paso1/` — agente con beacon + exfil automática al C2
- `paso2/` — exfil por signed URL (el presentador genera la URL con `generar-url.sh`)
- `paso3/` — exfil por DNS: `agente_dns.py` + `servidor_dns.py` (el buzón)

## Requisitos

Solo Python 3. El paso 2 necesita que el presentador tenga `gcloud`.

## Flujo de la sala

1. **Paso 1 (10 min):** la sala edita `C2 = "..."` en `paso1/agente.py` y lo corre.
   La consola se llena de agentes y el loot empieza a caer solo.
2. **Paso 2 (10 min):** el presentador corre `paso2/generar-url.sh` y pega la signed URL
   en pantalla/chat. La sala: `python3 agente_gcs.py "<url>"`.
3. **Paso 3 (10 min):** demo del presentador (o en parejas): `servidor_dns.py` en la VM
   y `agente_dns.py` apuntando a su IP. El archivo se reensambla "desde el aire".

## Nota ética

Este kit es para aprender defensa construyendo. Los "datos robados" son archivos
señuelo (`passwords.txt` falso) y todo viaja entre tus propias máquinas y tu propio
proyecto GCP. Úsalo solo en tus propias cuentas y laboratorios.

## Limpieza total

```bash
gcloud run services delete exfil-ops --region us-central1
gcloud storage rm -r gs://exfil-lab-*            # bucket del paso 2
gcloud iam service-accounts delete exfil-sa@PROYECTO.iam.gserviceaccount.com --quiet
gcloud compute instances delete buzon-dns --zone=us-central1-a   # VM del paso 3
```
