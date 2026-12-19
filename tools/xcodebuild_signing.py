#!/usr/bin/env python3
"""Ejecuta Xcode con la sesión gráfica desbloqueada durante la firma."""

import os
import plistlib
import subprocess
import sys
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


def main(args):
    if sys.platform != "darwin":
        print("La firma de Xcode requiere macOS.", file=sys.stderr)
        return 2
    if not args:
        print("Uso: python3 tools/xcodebuild_signing.py ARGUMENTOS_DE_XCODEBUILD")
        return 2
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
