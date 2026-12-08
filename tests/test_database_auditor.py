import json
import unittest

from audit import database_auditor as auditor

GOOD = {
    "database": {
        "db_workload": "OLTP", "compute_model": "ECPU", "compute_count": 2,
        "storage_gb": 20, "is_free_tier": True, "auto_scaling": False,
        "private_endpoint": True,
    },
    "admin": {},
    "datasafe": {"registered": True, "connection_type": "PRIVATE_ENDPOINT", "tls": True},
}


def good():
    return json.loads(json.dumps(GOOD))


class TestHandle(unittest.TestCase):
    def test_invalid_json(self):
        self.assertEqual(auditor.handle("{nope")["error"], "invalid JSON")

    def test_non_object(self):
        self.assertEqual(auditor.handle("[1]")["error"], "config must be a JSON object")

    def test_good_passes(self):
        out = auditor.handle(json.dumps(GOOD))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "pass")
        self.assertEqual(out["findings"], [])


class TestDatabase(unittest.TestCase):
    def test_bad_workload(self):
        c = good()
        c["database"]["db_workload"] = "GRAPH"
        self.assertTrue(any("db_workload" in f for f in auditor.audit_config(c)))

    def test_too_many_ecpus(self):
        c = good()
        c["database"]["compute_count"] = 8
        self.assertTrue(any("compute_count" in f for f in auditor.audit_config(c)))

    def test_wrong_storage(self):
        c = good()
        c["database"]["storage_gb"] = 1024
        self.assertTrue(any("storage_gb" in f for f in auditor.audit_config(c)))

    def test_public_endpoint(self):
        c = good()
        c["database"]["private_endpoint"] = False
        self.assertTrue(any("private endpoint" in f for f in auditor.audit_config(c)))

    def test_auto_scaling_on(self):
        c = good()
        c["database"]["auto_scaling"] = True
        self.assertTrue(any("auto scaling" in f for f in auditor.audit_config(c)))


class TestAdminAndDatasafe(unittest.TestCase):
    def test_password_stored(self):
        c = good()
        c["admin"]["password"] = "s3cret"
        self.assertTrue(any("Vault" in f for f in auditor.audit_config(c)))

    def test_not_registered(self):
        c = good()
        c["datasafe"]["registered"] = False
        self.assertTrue(any("Data Safe target" in f for f in auditor.audit_config(c)))

    def test_no_tls(self):
        c = good()
        c["datasafe"]["tls"] = False
        self.assertTrue(any("TLS" in f for f in auditor.audit_config(c)))


if __name__ == "__main__":
    unittest.main()
