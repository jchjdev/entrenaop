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
from zipfile import ZIP_DEFLATED, ZipFile

if __package__:
    from .build_trainer_portal import PORTAL, check_public
else:
    from build_trainer_portal import PORTAL, check_public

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


def information_files():
    """Publicación parcial. Mantiene /privacy/ y el alojamiento de Trainer intactos."""
    source = public_files()
    verify_deletion_link(source)
    pages = ("index.html", "tgcf.html", "trainers.html")
    files = {path: data for path, data in source.items()
             if path.startswith("assets/") or ("/" not in path and path.endswith((".css", ".js")))}
    for path in pages:
        page = source[path].decode("utf-8")
        page = re.sub(r'<a href="(?:legal/index|terms/index|terms/subscriptions)\.html">[^<]*</a>', "", page)
        page = re.sub(r'<a\s+href="privacy/index\.html">Privacidad</a>',
                      '<a href="https://entrenaop.es/privacy/">Privacidad web</a>'
                      '<a href="https://entrenaop.es/privacidad-app/">Privacidad app</a>', page)
        page = page.replace('href="privacy/index.html#eliminar-cuenta"', 'href="baja/index.html"')
        if 'href="baja/index.html"' not in page or "https://entrenaop.es/privacy/" not in page:
            raise ValueError(f"Faltan los enlaces de privacidad o baja en {path}")
        files[path] = page.encode()

    files["soporte/index.html"] = source["soporte/index.html"]
    # Una sola fuente para las instrucciones y los plazos del justificante.
    policy = source["privacy/index.html"].decode("utf-8")
    section = re.search(r'<section id="eliminar-cuenta".*?</section>', policy, re.S)
    if not section:
        raise ValueError("No se encuentra el contenido de baja.")
    body = section.group().replace('<h2 id="titulo-baja">', '<h1 id="titulo-baja">').replace("</h2>", "</h1>", 1)
    body = body.replace(' Consulta las <a href="../terms/subscriptions.html">condiciones de suscripción</a>.', "")
    files["baja/index.html"] = f"""<!doctype html>
<html lang="es"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Eliminar mi cuenta y mis datos · EntrenaOP</title>
<link rel="icon" href="../assets/favicon.png"><link rel="stylesheet" href="../styles.css"></head>
<body><header class="site-header"><div class="shell legal-header">
<a class="legal-back" href="../index.html">← Volver a EntrenaOP</a>
<a href="https://entrenaop.es/privacy/">Privacidad</a></div></header>
<main class="shell legal">{body}</main></body></html>""".encode()
    for path, data in files.items():
        if path.endswith(".html") and any(token in data for token in
                (b"data-legal-", b"Pendiente de completar", b"Vista previa de preparaci")):
            raise ValueError(f"Contenido provisional en {path}")
    return files


def trial_policy(files):
    """Reutiliza la política de la app sin sustituir el aviso del sitio alojado."""
    page = files["privacy/index.html"].decode("utf-8")
    start = page.index('<main class="shell legal">')
    end = page.index("</main>", start)
    body = page[start:end]
    body = re.sub(r'<aside class="legal-notice" data-legal-preview>.*?</aside>', "", body, flags=re.S)
    body = re.sub(r'<p>El responsable de EntrenaOP es .*?</p>',
                  '<p>La información del responsable de EntrenaOP se encuentra en '
                  '<a href="https://entrenaop.es/privacy/">Responsable y contacto</a>. '
                  'Para consultar tus datos, ejercer tus derechos o retirar un consentimiento, '
                  'escribe a <a href="mailto:ayuda@entrenaop.es">ayuda@entrenaop.es</a>.</p>', body)
    body = re.sub(r'<p>Consulta <a href="trainer.html">.*?</p>',
                  '<p>Al buscar un preparador, enviamos al servidor el texto y los filtros que '
                  'elijas, como ciudad o especialidad, para mostrarte los resultados. Si marcas '
                  'una ficha como favorita, guardamos esa elección en tu cuenta hasta que '
                  'la retires o se elimine la relación correspondiente.</p>', body)
    body = body.replace(' Consulta las <a href="../terms/subscriptions.html">condiciones de suscripción</a>.', "")
    body = body.replace('<h2>Conservación</h2>', '''<h2>Seguridad y conservación</h2>
      <p>La aplicación utiliza conexiones cifradas para enviar datos a los servicios de EntrenaOP.
      El acceso al historial está limitado a tu cuenta y a las personas autorizadas según las
      funciones que utilices. Para revisar qué datos compartes, comprueba los permisos de
      seguimiento de tu preparador y las conexiones de tus dispositivos.</p>''')
    page = (page[:page.index('<header')] +
            '<header class="site-header"><div class="shell legal-header">'
            '<a class="legal-back" href="../index.html">← EntrenaOP</a>'
            '<a href="../baja/">Eliminar mi cuenta</a></div></header>\n' +
            body + '</main></body></html>')
    if any(token in page for token in ("data-legal-", "Pendiente de completar", "Vista previa de preparación")):
        raise ValueError("Hay campos de revisión en la política de la prueba.")
    return page.encode("utf-8")


def trial_plans(page):
    """Conserva las prestaciones y los enlaces de ayuda sin ofrecer contratación."""
    start = page.index("<p>En España, los precios previstos")
    end = page.index("<p>Publicar la ficha", start)
    page = page[:start] + '''<h2 id="trainer">2. Trainer para preparadores</h2>
      <p>Trainer organiza el seguimiento de tus alumnos. Cada plan incluye un número de plazas para alumnos activos.</p>
      <ul>
        <li><strong>Básico.</strong> Gestión de alumnos, planificación y seguimiento. El directorio es opcional.</li>
        <li><strong>Profesional.</strong> Añade Pro para el preparador y la posibilidad de publicar su ficha en el directorio.</li>
        <li><strong>Completo.</strong> Añade a Profesional el acceso Pro para los alumnos con una relación aceptada y activa.</li>
      </ul>
      ''' + page[end:]
    start = page.index("<h2>3. Contratación")
    end = page.index("</main>", start)
    return (page[:start] + '''<h2 id="cambios">3. Durante las pruebas</h2>
      <p>Podrás consultar las tarifas, los cupos y las condiciones de renovación antes de que se abra la contratación.</p>
      <h2 id="cancelar">4. Gestionar una prueba</h2>
      <p>En la app, abre «Mi suscripción» y pulsa «Gestionar o cancelar suscripción». Utiliza la cuenta de la tienda con la que hiciste la prueba.</p>
      <p>Para <a href="../baja/">eliminar tu cuenta</a>, sigue las instrucciones de baja.</p>
      <h2 id="desistimiento">5. Consultas y desistimiento</h2>
      <p>Las pruebas no generan cargos. Si ves un cobro inesperado o necesitas ayuda con una solicitud, <a href="../soporte/">contacta con soporte</a>.</p>
    ''' + page[end:]).replace("Suscripciones y contratación", "Planes de EntrenaOP")


def trial_terms(source):
    """Cuatro páginas de la prueba, sin sustituir la política web ni habilitar ventas."""
    pages = {}
    contact = '<a href="https://entrenaop.es/privacy/">Responsable y contacto</a>'
    for path in ("legal/index.html", "terms/index.html", "terms/subscriptions.html", "privacy/trainer.html"):
        page = source[path].decode()
        notice = "EntrenaOP está en pruebas para mayores de 18 años. Las compras de prueba no generan cargos."
        if path == "legal/index.html":
            start = page.index("<h2>Titular del sitio</h2>")
            end = page.index("<h2>Información y servicios del sitio</h2>", start)
            page = (page[:start] + '<h2>Responsable y contacto</h2>\n'
                    f'      <p>Consulta la identificación del responsable de entrenaop.es en {contact}. '
                    'Para consultas sobre la web o la aplicación, escribe a '
                    '<a href="mailto:ayuda@entrenaop.es">ayuda@entrenaop.es</a>.</p>\n      ' + page[end:])
        elif path == "terms/index.html":
            page = re.sub(r'El titular de EntrenaOP es <span data-legal-field="name">[^<]*</span>, identificado en el ',
                          'Consulta los datos de contacto en el ', page)
        elif path == "privacy/trainer.html":
            notice = ("El anexo es un modelo. Antes de tratar datos por cuenta del preparador, "
                      "ambas partes deben identificar a los firmantes, concretar proveedores y plazos "
                      "y formalizar el acuerdo. Consultar esta página no equivale a firmarlo.")
            page = page.replace("Borrador de 28 de diciembre de 2026", "Información para la fase de pruebas")
            page = page.replace('href="index.html#eliminar-cuenta"', 'href="../baja/"')
            page = page.replace('href="index.html"', 'href="../privacidad-app/"')
        else:
            notice = ""  # La página ya distingue las compras de prueba de las reales.
            page = trial_plans(page)
        page = re.sub(r'<aside class="legal-notice" data-legal-preview>.*?</aside>',
                      f'<aside class="legal-notice"><p>{notice}</p></aside>' if notice else "", page, flags=re.S)
        page = page.replace('href="../privacy/index.html#eliminar-cuenta"', 'href="../baja/"')
        page = page.replace('href="../privacy/index.html"', 'href="../privacidad-app/"')
        current = ' aria-current="page"' if path == "privacy/trainer.html" else ""
        page = page.replace('</nav>', f'<a href="../privacy/trainer.html"{current}>Privacidad Trainer</a>'
                                      '<a href="../soporte/">Ayuda</a></nav>')
        # La edición parcial comparte la hoja ya publicada, sin sustituirla.
        page = page.replace('</head>', '''<style>
      .legal { overflow-wrap: anywhere; }
      @media (max-width: 600px) {
        .legal h1 { font-size: clamp(30px, 8.5vw, 44px); }
        .legal-nav a { padding-block: 6px; }
      }
    </style>
  </head>''')
        if any(token in page for token in ("data-legal-", "Pendiente de completar", "Vista previa", "Borrador de")):
            raise ValueError(f"Quedan campos de revisión en {path}")
        if re.search(r"€|\bEUR\b|<form\b|<button\b|checkout\.stripe|buy\.stripe", page, re.I):
            raise ValueError(f"Tarifa o control comercial en {path}")
        pages[path] = page.encode()
    return pages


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


def verify_deletion_link(files):
    policy = References()
    policy.feed(files["privacy/index.html"].decode("utf-8"))
    if ("eliminar-cuenta" not in policy.ids or
            PORTAL + "#/account-deletion" not in policy.links):
        raise ValueError("Falta la sección o el enlace de baja de EntrenaOP.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--condiciones-prueba", action="store_true",
                        help="Solo aviso, condiciones, suscripciones y privacidad profesional de la prueba.")
    parser.add_argument("--politica-prueba", action="store_true",
                        help="Prepara solo la política de la app para acompañar a la web informativa.")
    parser.add_argument("--informativa", action="store_true",
                        help="Solo presentación, calculadora, entrenadores y baja. Conserva /privacy/.")
    parser.add_argument("--details", type=Path, help="JSON local con name, nif y address")
    parser.add_argument("--output", type=Path, help="Ruta del ZIP de salida")
    parser.add_argument("--check-portal", action="store_true",
                        help="Contrasta el destino de baja con la revisión publicada de Trainer")
    parser.add_argument("--portal-archive", type=Path,
                        help="ZIP de producción generado con build_trainer_portal.py")
    args = parser.parse_args()
    if args.condiciones_prueba:
        if args.details or args.check_portal or args.portal_archive or args.informativa or args.politica_prueba:
            parser.error("Prepara las condiciones de la prueba por separado.")
        source = public_files()
        pages = trial_terms(source)
        verify_references({**information_files(), "privacidad-app/index.html": trial_policy(source), **pages})
        output = args.output or ROOT / "build" / "EntrenaOP-condiciones-prueba.zip"
        output.parent.mkdir(parents=True, exist_ok=True)
        with ZipFile(output, "x", compression=ZIP_DEFLATED) as archive:
            for path, content in pages.items():
                archive.writestr(path, content)
        print(output.resolve())
        return
    if args.politica_prueba:
        if args.details or args.check_portal or args.portal_archive or args.informativa:
            parser.error("Prepara la política de prueba por separado.")
        files = information_files()
        page = trial_policy(public_files())
        verify_references({**files, "privacidad-app/index.html": page})
        output = args.output or ROOT / "build" / "EntrenaOP-privacidad-app.zip"
        output.parent.mkdir(parents=True, exist_ok=True)
        with ZipFile(output, "x", compression=ZIP_DEFLATED) as archive:
            archive.writestr("privacidad-app/index.html", page)
        print(output.resolve())
        return
    if args.informativa:
        if args.details or args.check_portal or args.portal_archive:
            parser.error("La edición informativa es independiente de la entrega comercial.")
        files = information_files()
        pages, references = verify_references(files)
        output = args.output or ROOT / "build" / "entrenaop-informativa.zip"
        output.parent.mkdir(parents=True, exist_ok=True)
        with ZipFile(output, "x", compression=ZIP_DEFLATED) as archive:
            for relative, content in files.items():
                archive.writestr(relative, content)
        print(f"{pages} páginas, {references} referencias locales. Mantener /privacy/ en el servidor.")
        print(output.resolve())
        return
    details = legal_details(args.details)
    files = public_files()
    verify_deletion_link(files)
    if details is not None and not args.portal_archive:
        raise ValueError("Para preparar la web final indica --portal-archive con el ZIP de Trainer.")
    if args.check_portal or args.portal_archive:
        # Se consulta solo información pública, nunca los datos de identificación.
        check_public(args.portal_archive)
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
