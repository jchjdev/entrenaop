#!/usr/bin/env python3
"""Ejecuta Xcode con firma local o con la API de App Store Connect."""

import os
import plistlib
import re
import stat
import subprocess
import sys
import uuid
from pathlib import Path


def session_is_unlocked(registry):
    if isinstance(registry, list) and len(registry) == 1:
        registry = registry[0]
    if not isinstance(registry, dict):
        return False
    sessions = registry.get("IOConsoleUsers", [])
    if not isinstance(sessions, list):
        return False
    active_sessions = [
        session
        for session in sessions
        if isinstance(session, dict) and session.get("kCGSSessionOnConsoleKey") is True
    ]
    if len(active_sessions) != 1:
        return False
    session = active_sessions[0]
    # macOS omite CGSSessionScreenIsLocked cuando la pantalla está desbloqueada.
    return (
        session.get("kCGSessionLoginDoneKey") is True
        and session.get("CGSSessionScreenIsLocked") in (None, False)
    )


def check_session():
    try:
        console_uid = int(subprocess.check_output(
            ["/usr/bin/stat", "-f", "%u", "/dev/console"], text=True,
        ).strip())
        registry = plistlib.loads(subprocess.check_output(
            ["/usr/sbin/ioreg", "-a", "-n", "Root", "-d1"],
        ))
    except (OSError, ValueError, subprocess.CalledProcessError):
        return False
    return console_uid == os.getuid() and session_is_unlocked(registry)


def private_file(path):
    info = path.stat()
    if not stat.S_ISREG(info.st_mode) or info.st_uid != os.getuid() or info.st_mode & 0o077:
        raise ValueError("El archivo de autenticación debe ser privado y del usuario actual.")
    return path


def app_store_connect_args(directory):
    config = private_file(directory / "entrenaop-release.plist")
    with config.open("rb") as file:
        credentials = plistlib.load(file)
    key_id = credentials["keyID"]
    issuer_id = credentials["issuerID"]
    if not re.fullmatch(r"[A-Z0-9]{10}", key_id):
        raise ValueError("El identificador de clave no tiene el formato esperado.")
    uuid.UUID(issuer_id)
    key = private_file(directory / "private_keys" / f"AuthKey_{key_id}.p8")
    return [
        "-allowProvisioningUpdates",
        "-authenticationKeyPath", str(key),
        "-authenticationKeyID", key_id,
        "-authenticationKeyIssuerID", issuer_id,
    ]


def main(args):
    if sys.platform != "darwin":
        print("La firma de Xcode requiere macOS.", file=sys.stderr)
        return 2
    if not args:
        print("Uso: python3 tools/xcodebuild_signing.py [--app-store-connect] ARGUMENTOS_DE_XCODEBUILD")
        return 2
    if args[0] == "--app-store-connect":
        if len(args) == 1:
            print("Faltan los argumentos de Xcode.", file=sys.stderr)
            return 2
        try:
            auth = app_store_connect_args(Path.home() / ".appstoreconnect")
        except (OSError, ValueError, KeyError, TypeError, AttributeError):
            print("No se puede utilizar la configuración privada de App Store Connect.", file=sys.stderr)
            return 2
        # La distribución con la API usa la autenticación de equipo, sin la cuenta gráfica de Xcode.
        os.execv("/usr/bin/caffeinate", [
            "/usr/bin/caffeinate", "-d", "-i", "/usr/bin/xcrun", "xcodebuild",
            *args[1:], *auth,
        ])
    if not check_session():
        print("La sesión gráfica está bloqueada o no disponible. "
              "Desbloquea el Mac antes de firmar con Xcode.", file=sys.stderr)
        return 75
    if args == ["--check-session"]:
        return 0

    # Mantiene la pantalla activa únicamente mientras se ejecuta Xcode y
    # comprueba de nuevo el bloqueo después de iniciar caffeinate.
    script = str(Path(__file__).resolve())
    os.execv("/usr/bin/caffeinate", [
        "/usr/bin/caffeinate", "-d", "-i", "/bin/bash", "-c",
        '/usr/bin/python3 "$1" --check-session || exit $?; shift; '
        'exec /usr/bin/xcrun xcodebuild "$@"',
        "xcodebuild-signing", script, *args,
    ])


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
