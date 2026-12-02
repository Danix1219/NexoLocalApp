#!/usr/bin/env python3
"""Comprueba por que un enlace https del dominio abre la pagina web y no la app.

Android abre directo la app (sin pasar por el navegador) solo si el dominio esta *verificado*: el
`assetlinks.json` del dominio debe listar la huella SHA-256 del certificado con el que esta firmada la
app instalada. Con la app de Google Play, esa huella es la de la «clave de firma de la app» de Play,
no la de la clave de subida.

Uso (con el telefono conectado y la app instalada):
    python tools/android/verificar_enlaces.py [--paquete mx.nexolocal.app] [--dominio nexolocalapp.com.mx]

Solo lee: no instala, no desinstala ni cambia nada en el telefono.
"""
import argparse
import json
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.request


def ejecutar(cmd):
    try:
        resultado = subprocess.run(cmd, capture_output=True, text=True, timeout=120)
    except (OSError, subprocess.TimeoutExpired) as error:
        return 1, f"{error}"
    return resultado.returncode, (resultado.stdout or "") + (resultado.stderr or "")


def buscar(nombre):
    ruta = shutil.which(nombre)
    if ruta:
        return ruta
    sdk = pathlib.Path.home() / "AppData/Local/Android/Sdk"
    for patron in (f"platform-tools/{nombre}.exe", f"platform-tools/{nombre}", f"build-tools/*/{nombre}.bat", f"build-tools/*/{nombre}"):
        encontrados = sorted(sdk.glob(patron))
        if encontrados:
            return str(encontrados[-1])
    return None


def huellas_publicadas(dominio):
    url = f"https://{dominio}/.well-known/assetlinks.json"
    peticion = urllib.request.Request(url, headers={"User-Agent": "verificar-enlaces/1.0"})
    with urllib.request.urlopen(peticion, timeout=20) as respuesta:
        datos = json.load(respuesta)
    huellas = set()
    for entrada in datos:
        for huella in entrada.get("target", {}).get("sha256_cert_fingerprints", []):
            huellas.add(huella.upper())
    return huellas


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--paquete", default="mx.nexolocal.app")
    parser.add_argument("--dominio", default="nexolocalapp.com.mx")
    args = parser.parse_args()

    adb = buscar("adb")
    if not adb:
        sys.exit("No encuentro adb. Instala las platform-tools de Android.")

    print(f"== Huellas publicadas en https://{args.dominio}/.well-known/assetlinks.json")
    publicadas = huellas_publicadas(args.dominio)
    for huella in sorted(publicadas):
        print("  ", huella)

    codigo, salida = ejecutar([adb, "shell", "pm", "path", args.paquete])
    rutas = re.findall(r"package:(\S+)", salida)
    if codigo != 0 or not rutas:
        sys.exit(f"\nNo encuentro {args.paquete} en el telefono (¿esta conectado, autorizado y con la app instalada?).")

    print("\n== Estado de verificacion de enlaces en el telefono (Android)")
    _, estado = ejecutar([adb, "shell", "pm", "get-app-links", args.paquete])
    print(estado.strip())

    print("\n== Firma de la app instalada")
    apk = next((r for r in rutas if r.endswith("base.apk")), rutas[0])
    apksigner = buscar("apksigner")
    firmas = set()
    with tempfile.TemporaryDirectory() as carpeta:
        destino = str(pathlib.Path(carpeta) / "base.apk")
        codigo, salida = ejecutar([adb, "pull", apk, destino])
        if codigo != 0:
            sys.exit(f"No pude copiar el APK: {salida.strip()}")
        if not apksigner:
            sys.exit("No encuentro apksigner (build-tools de Android).")
        codigo, salida = ejecutar([apksigner, "verify", "--print-certs", destino])
        for digest in re.findall(r"SHA-256 digest: ([0-9a-fA-F]{64})", salida):
            firmas.add(":".join(digest[i : i + 2] for i in range(0, 64, 2)).upper())
    for firma in sorted(firmas):
        print("  ", firma)

    print("\n== Resultado")
    if not firmas:
        sys.exit("No pude leer la firma del APK.")
    faltantes = firmas - publicadas
    if not faltantes:
        print("La firma de la app SI esta en assetlinks.json. Si aun abre la web, revisa el estado de arriba:")
        print("debe decir «verified»; si dice otra cosa, reinstala la app o ejecuta:")
        print(f"  adb shell pm verify-app-links --re-verify {args.paquete}")
        return
    print("La firma de la app NO esta en assetlinks.json: por eso Android no la verifica y abre la pagina web.")
    print("Agrega esta huella a `public/.well-known/assetlinks.json` de la web y vuelve a publicar:")
    for firma in sorted(faltantes):
        print("  ", firma)


if __name__ == "__main__":
    main()
