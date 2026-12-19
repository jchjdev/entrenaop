import plistlib
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from xcodebuild_signing import app_store_connect_args, session_is_unlocked


class SigningSessionTest(unittest.TestCase):
    def setUp(self):
        self.active_session = {
            "kCGSSessionOnConsoleKey": True,
            "kCGSessionLoginDoneKey": True,
        }

    def test_unlocked_session(self):
        self.assertTrue(session_is_unlocked({"IOConsoleUsers": [self.active_session]}))
        self.assertTrue(session_is_unlocked([{"IOConsoleUsers": [self.active_session]}]))

    def test_locked_session(self):
        self.active_session["CGSSessionScreenIsLocked"] = True
        self.assertFalse(session_is_unlocked({"IOConsoleUsers": [self.active_session]}))

    def test_login_or_console_missing(self):
        self.assertFalse(session_is_unlocked({}))
        self.active_session["kCGSessionLoginDoneKey"] = False
        self.assertFalse(session_is_unlocked({"IOConsoleUsers": [self.active_session]}))
        self.active_session["kCGSessionLoginDoneKey"] = True
        self.active_session["kCGSSessionOnConsoleKey"] = False
        self.assertFalse(session_is_unlocked({"IOConsoleUsers": [self.active_session]}))


@unittest.skipUnless(sys.platform == "darwin", "Permisos de archivos de macOS")
class AppStoreConnectTest(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.directory = Path(temporary.name)
        self.config = self.directory / "entrenaop-release.plist"
        self.key_id = "TESTKEY123"
        self.issuer_id = "00000000-0000-4000-8000-000000000001"
        self.config.write_bytes(plistlib.dumps({"keyID": self.key_id, "issuerID": self.issuer_id}))
        self.config.chmod(0o600)
        self.key = self.directory / "private_keys" / f"AuthKey_{self.key_id}.p8"
        self.key.parent.mkdir(mode=0o700)
        self.key.write_text("clave ficticia")
        self.key.chmod(0o600)

    def test_reads_private_key_configuration(self):
        self.assertEqual(app_store_connect_args(self.directory), [
            "-allowProvisioningUpdates",
            "-authenticationKeyPath", str(self.key),
            "-authenticationKeyID", self.key_id,
            "-authenticationKeyIssuerID", self.issuer_id,
        ])

    def test_rejects_key_readable_by_other_users(self):
        self.key.chmod(0o644)
        with self.assertRaises(ValueError):
            app_store_connect_args(self.directory)

    def test_rejects_invalid_key_identifier(self):
        self.config.write_bytes(plistlib.dumps({"keyID": "../other", "issuerID": self.issuer_id}))
        with self.assertRaises(ValueError):
            app_store_connect_args(self.directory)


if __name__ == "__main__":
    unittest.main()
