"""Comprobaciones sin red ni datos del titular para el borrador web."""
import unittest

from tools import build_website_launch as site


class PrivacyTests(unittest.TestCase):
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

    def test_portal(self):
        production = dict(host="trainer.entrenaop.es", environment="production",
                          revision="example", supabaseProject="example")
        site.verify_portal(production)
        for changes in (dict(environment="development"), dict(host="other.invalid"),
                        dict(supabaseProject="sxbxfjqgoddzhtcyhalw"), dict(revision="")):
            with self.assertRaises(ValueError):
                site.verify_portal(production | changes)
