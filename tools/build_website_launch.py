"""Prepara un ZIP estático de la web informativa de EntrenaOP.

Los datos legales locales solo se incorporan al paquete de publicación.
Sin ellos se genera una vista previa claramente identificada como borrador.
"""

import argparse
import html
from html.parser import HTMLParser
import json
from pathlib import Path
import posixpath
import re
from urllib.parse import unquote, urlsplit
from urllib.request import urlopen
from zipfile import ZIP_DEFLATED, ZipFile


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "website" / "next"
FIELDS = ("name", "nif", "address")
LEGAL_PAGES = (
    "legal/index.html",
    "privacy/index.html",
    "privacy/trainer.html",
    "terms/index.html",
    "terms/subscriptions.html",
)


class References(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = []
        self.ids = set()

    def handle_starttag(self, tag, attrs):
        for key, value in attrs:
            if not value:
                continue
            if key in ("href", "src", "poster"):
                self.links.append(value)
            elif key == "id":
                self.ids.add(value)


def legal_details(path):
    if path is None:
        return None
    details = json.loads(path.read_text(encoding="utf-8-sig"))
    if not isinstance(details, dict):
        raise ValueError("El fichero de datos legales debe ser un objeto JSON.")
    for field in FIELDS:
        value = details.get(field)
        if not isinstance(value, str) or not value.strip() or "pendiente" in value.lower():
            raise ValueError(f"Completa el campo legal {field} antes de preparar la publicación.")
    return {field: details[field].strip() for field in FIELDS}


def fill_legal_pages(files, details):
    for relative in LEGAL_PAGES:
        content = files[relative].decode("utf-8")
        if 'data-legal-preview' not in content:
            raise ValueError(f"Falta el aviso de preparación en {relative}.")
        if details is not None:
            for field, value in details.items():
                pattern = rf'<span data-legal-field="{field}">[^<]*</span>'
                content = re.sub(pattern, lambda _: html.escape(value), content)
            content = re.sub(
                r'<aside class="legal-notice" data-legal-preview>.*?</aside>\s*',
                "",
                content,
                flags=re.DOTALL,
            )
            if "data-legal-field" in content or "data-legal-preview" in content:
                raise ValueError(f"Quedan datos sin completar en {relative}.")
            files[relative] = content.encode("utf-8")


def public_files():
    files = {}
    for path in sorted(SOURCE.rglob("*")):
        if not path.is_file():
            continue
        relative = path.relative_to(SOURCE).as_posix()
        if relative in ("trainer-pricing.js", "assets/training-hero-v2.png"):
            # La comparativa antigua y la imagen fuente no forman parte de la web servida.
            continue
        if path.suffix not in (".html", ".css", ".js", ".png", ".webp", ".mp4", ".json"):
            continue
        files[relative] = path.read_bytes()
    return files


def verify_references(files):
    pages = {}
    for relative, content in files.items():
        if relative.endswith(".html"):
            parser = References()
            parser.feed(content.decode("utf-8"))
            pages[relative] = parser
    count = 0
    for relative, parser in pages.items():
        for link in parser.links:
            url = urlsplit(link)
            if url.scheme or url.netloc:
                continue
            path = unquote(url.path)
            if not path:
                target = relative
            else:
                target = posixpath.normpath(posixpath.join(posixpath.dirname(relative), path))
                if path.endswith("/"):
                    target = posixpath.join(target, "index.html")
            if target not in files:
                raise ValueError(f"Referencia local inexistente: {relative} → {link}")
            if target in pages and url.fragment and unquote(url.fragment) not in pages[target].ids:
                raise ValueError(f"Ancla local inexistente: {relative} → {link}")
            count += 1
    # Recursos locales cargados desde JavaScript en las páginas informativas.
    for script in ("site.js", "demo-video.js"):
        for reference in re.findall(r"['\"](assets/[^'\"]+)['\"]", files[script].decode("utf-8")):
            if reference not in files:
                raise ValueError(f"Recurso de JavaScript inexistente: {script} → {reference}")
            count += 1
    return len(pages), count


PORTAL = "https://trainer.entrenaop.es/"


def verify_deletion_link(files):
    policy = References()
    policy.feed(files["privacy/index.html"].decode("utf-8"))
    if ("eliminar-cuenta" not in policy.ids or
            PORTAL + "#/account-deletion" not in policy.links):
        raise ValueError("Falta la sección o el enlace de baja de EntrenaOP.")


def verify_portal(metadata):
    if (metadata.get("environment") != "production" or
            metadata.get("host") != urlsplit(PORTAL).hostname or
            not metadata.get("revision") or not metadata.get("supabaseProject") or
            metadata.get("supabaseProject") == "sxbxfjqgoddzhtcyhalw"):
        raise ValueError("El portal de baja no acredita producción. Revisa Trainer y su proyecto.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--details", type=Path, help="JSON local con name, nif y address")
    parser.add_argument("--output", type=Path, help="Ruta del ZIP de salida")
    parser.add_argument("--check-portal", action="store_true",
                        help="Contrasta el destino de baja con la revisión publicada de Trainer")
    args = parser.parse_args()
    details = legal_details(args.details)
    files = public_files()
    verify_deletion_link(files)
    if args.check_portal:
        # Se consulta solo información pública, nunca los datos de identificación.
        url = PORTAL + "build-info.json"
        with urlopen(url, timeout=15) as response:
            if response.geturl() != url:
                raise ValueError("El portal ha redirigido la consulta a otro destino.")
            verify_portal(json.load(response))
        print("Destino de producción identificado. Comprueba el recorrido de baja en el navegador.")
        if args.output is None and details is None:
            return
    else:
        print("Destino de baja sin verificar. Ejecuta --check-portal antes de publicar.")
    fill_legal_pages(files, details)
    pages, references = verify_references(files)
    name = "entrenaop-web-lanzamiento.zip" if details else "entrenaop-web-borrador.zip"
    output = args.output or ROOT / "build" / name
    output.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(output, "x", compression=ZIP_DEFLATED) as archive:
        for relative, content in files.items():
            archive.writestr(relative, content)
    print(f"{pages} páginas, {references} referencias locales verificadas y {len(files)} archivos.")
    print("Paquete con datos legales completos." if details else "BORRADOR: faltan los datos legales definitivos.")
    print(output.resolve())


if __name__ == "__main__":
    main()
