"""Comprobaciones sin red ni datos del titular para el borrador web."""
import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
from zipfile import ZipFile

from tools import build_website_launch as site
from tools import build_trainer_portal as portal


class PrivacyTests(unittest.TestCase):
    def test_trial_terms_are_isolated_from_commercial_and_existing_privacy_pages(self):
        source = site.public_files()
        pages = site.trial_terms(source)
        self.assertEqual(set(pages), {"legal/index.html", "terms/index.html",
                                      "terms/subscriptions.html", "privacy/trainer.html"})
        site.verify_references({**site.information_files(),
                                "privacidad-app/index.html": site.trial_policy(source), **pages})
        for path, content in pages.items():
            with self.subTest(path=path):
                self.assertNotRegex(content.decode(), r"data-legal-|Pendiente de completar|Borrador|NIF:|Domicilio:")
                self.assertIn(b"../soporte/", content)
                self.assertIn(b"../privacy/trainer.html", content)
                self.assertEqual(content.count(b'aria-current="page"'), 1)
        self.assertIn(b"https://entrenaop.es/privacy/", pages["legal/index.html"])
        self.assertIn("18 años cumplidos", pages["terms/index.html"].decode())
        self.assertIn(b"Las compras reales", pages["terms/subscriptions.html"])
        plans = pages["terms/subscriptions.html"].decode()
        for label in ("Básico", "Profesional", "Completo", "Pro personal"):
            self.assertIn(label, plans)
        self.assertNotRegex(plans, r"€|\d+,\d\d|<button|<form|Stripe")
        self.assertIn("39,99 €", source["terms/subscriptions.html"].decode())
        self.assertIn(b"El anexo es un modelo", pages["privacy/trainer.html"])
        self.assertIn(b'data-legal-field="nif"', source["legal/index.html"])

    def test_trial_terms_reject_unexpected_identity_placeholders(self):
        source = site.public_files()
        source["terms/index.html"] += b'<span data-legal-field="address"></span>'
        with self.assertRaises(ValueError):
            site.trial_terms(source)

    def test_support_works_without_the_commercial_site(self):
        files = site.information_files()
        site.verify_references(files)
        parser = site.References()
        parser.feed(files["soporte/index.html"].decode())
        self.assertIn("mailto:ayuda@entrenaop.es", parser.links)
        self.assertIn("https://entrenaop.es/baja/", parser.links)
        self.assertIn("https://entrenaop.es/privacidad-app/", parser.links)

    def test_public_pages_do_not_link_to_administration(self):
        for path, content in site.public_files().items():
            if path.endswith(".html"):
                with self.subTest(page=path):
                    self.assertNotIn(b"admin.entrenaop.es", content.lower())

    def test_trial_policy_does_not_replace_hosted_policy(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "policy.zip"
            with patch("sys.argv", ["launch", "--politica-prueba", "--output", str(output)]):
                site.main()
            with ZipFile(output) as archive:
                self.assertEqual(archive.namelist(), ["privacidad-app/index.html"])
                page = archive.read("privacidad-app/index.html").decode()
        for text in ("https://entrenaop.es/privacy/", "ayuda@entrenaop.es",
                     "18 años cumplidos", "180 días", "ubicación precisa",
                     "conexiones cifradas", site.PORTAL + "#/account-deletion"):
            self.assertIn(text, page)
        self.assertNotIn("data-legal-", page)

    def test_information_keeps_existing_policy_and_reaches_deletion(self):
        files = site.information_files()
        self.assertEqual(site.verify_references(files)[0], 5)
        self.assertFalse(any(path.startswith(("privacy/", "terms/", "legal/")) for path in files))
        for path in ("index.html", "tgcf.html", "trainers.html"):
            parser = site.References()
            parser.feed(files[path].decode())
            self.assertIn("baja/index.html", parser.links)
            self.assertIn("https://entrenaop.es/privacy/", parser.links)
            self.assertIn("https://entrenaop.es/privacidad-app/", parser.links)
            self.assertNotIn("16 o 17 años", files[path].decode())
        self.assertIn(b'min="18"', files["tgcf.html"])
        page = files["baja/index.html"].decode()
        self.assertIn(site.PORTAL + "#/account-deletion", page)
        self.assertIn("180 días", page)
        self.assertIn("ELIMINAR", page)

    def test_deletion_is_reachable_from_each_public_entry(self):
        files = site.public_files()
        for page in ("index.html", "trainers.html", "tgcf.html"):
            with self.subTest(page=page):
                parser = site.References()
                parser.feed(files[page].decode("utf-8"))
                self.assertIn("privacy/index.html#eliminar-cuenta", parser.links)
        site.verify_deletion_link(files)

    def test_preview(self):
        files = site.public_files()
        site.fill_legal_pages(files, None)
        site.verify_references(files)
        site.verify_deletion_link(files)
        for page in site.LEGAL_PAGES:
            self.assertIn(b"data-legal-preview", files[page])
        for old in (b"eliminar-cuenta", b"#/account-deletion"):
            changed = files["privacy/index.html"].replace(old, b"x")
            with self.assertRaises(ValueError):
                site.verify_deletion_link({"privacy/index.html": changed})

    def test_final_package_requires_a_verified_portal(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "final.zip"
            args = ["launch", "--details", "local.json", "--output", str(output)]
            with patch.object(site, "legal_details", return_value={"name": "Ejemplo"}):
                with patch("sys.argv", args), self.assertRaisesRegex(ValueError, "portal-archive"):
                    site.main()
                with patch("sys.argv", args + ["--portal-archive", "portal.zip"]), \
                        patch.object(portal, "fetch", return_value=b'{"environment":"development"}'), \
                        self.assertRaisesRegex(ValueError, "producción"):
                    site.main()
            self.assertFalse(output.exists())


class PortalTests(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        root = Path(folder.name)
        source = root / "web"
        (source / "canvaskit").mkdir(parents=True)
        (source / "canvaskit/canvaskit.wasm").write_bytes(b"wasm")
        (source / "index.html").write_bytes(b'<script src="flutter_bootstrap.js"></script>')
        (source / "flutter_bootstrap.js").write_bytes(b"_flutter.loader.load();")
        self.project = "x" * 20
        self.code = (f"https://{self.project}.supabase.co sb_publishable_fixture /account-deletion "
                     "request_my_account_deletion get_account_deletion_receipt").encode()
        (source / "main.dart.js").write_bytes(self.code)
        self.archive = root / "trainer.zip"
        portal.package(source, self.archive, "a" * 40, self.project, "sb_publishable_fixture")
        with ZipFile(self.archive) as zipped:
            self.files = {name: zipped.read(name) for name in zipped.namelist()}
        self.files[""] = self.files["index.html"]

    def check(self, files):
        with patch.dict(os.environ, TRAINER_PRODUCTION_PROJECT=self.project), \
                patch.object(portal, "fetch", side_effect=files.__getitem__):
            portal.check_public(self.archive)

    def test_local_and_public_match(self):
        self.check(self.files)
        self.assertIn(self.project.encode(), self.files[".htaccess"])
        self.assertNotIn(portal.DEV.encode(), self.files[".htaccess"])

    def test_metadata_cannot_mask_dev_or_different_build(self):
        for path in ("", "main.dart.js", "flutter_bootstrap.js"):
            with self.subTest(path=path), self.assertRaises(ValueError):
                self.check(self.files | {path: b"old"})
        original = json.loads(self.files["build-info.json"])
        for changes in (dict(environment="development"), dict(host="other.invalid"),
                        dict(supabaseProject=portal.DEV), dict(supabaseProject="y" * 20),
                        dict(sourceTreeDirty=True), dict(revision="")):
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                self.check(self.files | {"build-info.json": json.dumps(original | changes)})

    def test_missing_operations_and_mixed_endpoints_are_rejected(self):
        for value in (b"/account-deletion", b"request_my_account_deletion",
                      b"get_account_deletion_receipt", self.project.encode()):
            with self.subTest(value=value), self.assertRaises(ValueError):
                portal.validate_code(self.code.replace(value, b""), self.project)
        with self.assertRaises(ValueError):
            portal.validate_code(self.code + f" https://{portal.DEV}.supabase.co".encode(), self.project)
        with self.assertRaises(ValueError):
            portal.require_project(portal.DEV)
