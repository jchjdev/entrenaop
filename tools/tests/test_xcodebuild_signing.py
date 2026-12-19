import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from xcodebuild_signing import session_is_unlocked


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


if __name__ == "__main__":
    unittest.main()
