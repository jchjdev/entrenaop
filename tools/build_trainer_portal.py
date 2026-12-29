"""Compila y empaqueta Trainer para el portal público. No despliega ni accede a Supabase."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory
from urllib.request import Request, urlopen
from zipfile import ZIP_DEFLATED, ZipFile


ROOT = Path(__file__).resolve().parents[1]
TRAINER = ROOT / "trainer_app"
HOST = "trainer.entrenaop.es"
PORTAL = f"https://{HOST}/"
DEV = "sxbxfjqgoddzhtcyhalw"


def require_project(project):
    if not re.fullmatch("[a-z0-9]{20}", project or "") or project == DEV:
        raise ValueError("Indica el identificador de producción en TRAINER_PRODUCTION_PROJECT.")
    return project


def validate_code(code, project):
    # Una ruta con # no llega al servidor. Un HTTP 200 solo acredita la portada.
    endpoints = set(re.findall(rb"https://([a-z0-9]{20})\.supabase\.co\b", code))
    if endpoints != {require_project(project).encode()}:
        raise ValueError("El JavaScript de Trainer apunta a un proyecto inesperado.")
    for token in (b"/account-deletion", b"request_my_account_deletion", b"get_account_deletion_receipt"):
        if token not in code:
            raise ValueError("Falta la ruta de baja o una operación de solicitud o consulta.")


def package(source, output, revision, project, public_key):
    if not re.fullmatch("[a-f0-9]{40}", revision):
        raise ValueError("Falta la revisión completa.")
    code = (source / "main.dart.js").read_bytes()
    validate_code(code, project)
    if public_key.encode() not in code:
        raise ValueError("La compilación no contiene la clave pública indicada.")
    # La política del servidor debe admitir WebSockets del mismo proyecto que Flutter.
    rules = (TRAINER / "deployment/hostinger-dev.htaccess").read_text(encoding="utf-8")
    if f"wss://{DEV}.supabase.co" not in rules or DEV in rules.replace(f"wss://{DEV}.supabase.co", ""):
        raise ValueError("Revisar la política de conexiones de Trainer.")
    rules = rules.replace(DEV, project)
    if not (source / "canvaskit/canvaskit.wasm").is_file():
        raise ValueError("Falta CanvasKit local.")
    page = (source / "index.html").read_bytes()
    boot = (source / "flutter_bootstrap.js").read_bytes()
    if b'src="flutter_bootstrap.js"' not in page or b"_flutter.loader.load();" not in boot:
        raise ValueError("Ha cambiado el arranque de Trainer.")
    manifest = dict(host=HOST, environment="production", supabaseProject=project,
                    revision=revision, sourceTreeDirty=False, mainJsSha256=sha256(code).hexdigest())
    paths = []
    for path in sorted(source.rglob("*")):
        if path.is_symlink() or path.suffix in (".dart", ".map", ".pem", ".key") or path.name.startswith(".env"):
            raise ValueError("La compilación incluye un archivo no publicable.")
        if path.is_file() and not path.name.startswith("."):
            paths.append(path)
    with ZipFile(output, "x", compression=ZIP_DEFLATED) as archive:
        for path in paths:
            archive.write(path, path.relative_to(source).as_posix())
        archive.writestr(".htaccess", rules)
        archive.write(TRAINER / "deployment/robots.txt", "robots.txt")
        archive.writestr("build-info.json", json.dumps(manifest))


def fetch(path):
    url = PORTAL + path
    with urlopen(Request(url, headers={"Cache-Control": "no-cache"}), timeout=30) as response:
        if response.geturl() != url:
            raise ValueError("El portal ha redirigido la consulta a otro destino.")
        return response.read()


def check_public(archive_path):
    actual = json.loads(fetch("build-info.json"))
    if actual.get("environment") != "production" or actual.get("host") != HOST:
        raise ValueError("El portal de baja no acredita producción. Revisa Trainer y su proyecto.")
    project = require_project(os.environ.get("TRAINER_PRODUCTION_PROJECT"))
    if not archive_path:
        raise ValueError("Indica el ZIP de Trainer verificado mediante --portal-archive.")
    with ZipFile(archive_path) as archive:
        expected = json.loads(archive.read("build-info.json"))
        if (actual != expected or actual.get("supabaseProject") != project
                or actual.get("sourceTreeDirty") is not False
                or not re.fullmatch("[a-f0-9]{40}", actual.get("revision") or "")):
            raise ValueError("El portal activo no coincide con la versión de producción esperada.")
        for path in ("index.html", "flutter_bootstrap.js", "main.dart.js"):
            content = fetch("" if path == "index.html" else path)
            if content != archive.read(path):
                raise ValueError(f"El archivo servido no coincide con el paquete: {path}")
            if path == "main.dart.js":
                if sha256(content).hexdigest() != expected.get("mainJsSha256"):
                    raise ValueError("La huella del JavaScript es incorrecta.")
                validate_code(content, project)


def source_revision():
    scope = ["trainer_app", "packages", "pubspec.yaml", "pubspec.lock", "tools/build_trainer_portal.py"]
    if subprocess.check_output(["git", "status", "--porcelain", "--", *scope], cwd=ROOT):
        raise ValueError("Guarda y valida las fuentes antes de empaquetar Trainer.")
    return subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    options = parser.parse_args()
    project = require_project(os.environ.get("TRAINER_PRODUCTION_PROJECT"))
    key = os.environ.get("TRAINER_PRODUCTION_PUBLISHABLE_KEY", "")
    if not re.fullmatch("sb_publishable_[a-zA-Z0-9_-]+", key):
        raise ValueError("Configura TRAINER_PRODUCTION_PUBLISHABLE_KEY con una clave pública.")
    if key in (TRAINER / "lib/main.dart").read_text(encoding="utf-8"):
        raise ValueError("La clave de desarrollo no es válida para el portal.")
    revision = source_revision()
    flutter = shutil.which("flutter")
    if not flutter:
        raise ValueError("No se encuentra Flutter en PATH.")
    with TemporaryDirectory() as work:
        source = Path(work) / "web"
        subprocess.run([flutter, "build", "web", "--release", "--no-pub", "--csp",
                        "--no-web-resources-cdn", "--no-source-maps", "--no-wasm-dry-run",
                        f"--output={source}", "--dart-define=APP_ENV=production",
                        f"--dart-define=SUPABASE_URL=https://{project}.supabase.co",
                        f"--dart-define=SUPABASE_PUBLISHABLE_KEY={key}"], cwd=TRAINER, check=True)
        if source_revision() != revision:
            raise ValueError("Cambió la revisión durante la compilación.")
        options.output.parent.mkdir(exist_ok=True, parents=True)
        package(source, options.output, revision, project, key)
    print(f"Portal local {revision}. Sin desplegar. Verifica la baja y el justificante antes de publicar.")


if __name__ == "__main__":
    main()
