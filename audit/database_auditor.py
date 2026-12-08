"""Autonomous database configuration auditor (dependency-free).

Checks a database configuration document (JSON) against guardrails: free-tier
shape (2 ECPU, 20 GB), private access only, auto-scaling off in dev, no admin
password stored in the config, and Data Safe registration over TLS. Runs
offline; input shape:

  {"database": {"db_workload": "OLTP", "compute_model": "ECPU",
                "compute_count": 2, "storage_gb": 20,
                "is_free_tier": true, "auto_scaling": false,
                "private_endpoint": true},
   "admin": {"password": "not-here"},
   "datasafe": {"registered": true, "connection_type": "PRIVATE_ENDPOINT",
                "tls": true}}

NOTE: this tool does not call OCI. The bundled sample is simulated,
hand-written data, clearly labeled.
"""

import json
import sys

VALID_WORKLOAD = ("OLTP", "DW", "AJD", "APEX")


def validate_database(db):
    """Return problems with the database block."""
    if not isinstance(db, dict):
        return ["database must be a JSON object"]
    problems = []
    if db.get("db_workload") not in VALID_WORKLOAD:
        problems.append("db_workload must be one of %s" % (VALID_WORKLOAD,))
    if db.get("compute_model") != "ECPU":
        problems.append("compute_model must be ECPU for the free-tier shape")
    count = db.get("compute_count")
    if isinstance(count, bool) or not isinstance(count, (int, float)) or count < 1 or count > 2:
        problems.append("compute_count must be 1-2 ECPUs for the free tier")
    storage = db.get("storage_gb")
    if isinstance(storage, bool) or not isinstance(storage, (int, float)) or storage < 20 or storage > 20:
        problems.append("storage_gb must be 20 for the free tier")
    if db.get("is_free_tier") is not True:
        problems.append("is_free_tier must be true for this stack")
    if db.get("auto_scaling") is not False:
        problems.append("auto scaling must stay off in dev")
    if db.get("private_endpoint") is not True:
        problems.append("database must use a private endpoint")
    return problems


def validate_admin(admin):
    """Return problems with the admin block."""
    if not isinstance(admin, dict):
        return ["admin must be a JSON object"]
    problems = []
    if admin.get("password"):
        problems.append("admin password must not be stored in the config; use Vault")
    return problems


def validate_datasafe(ds):
    """Return problems with the datasafe block."""
    if not isinstance(ds, dict):
        return ["datasafe must be a JSON object"]
    problems = []
    if ds.get("registered") is not True:
        problems.append("database must be registered as a Data Safe target")
    if ds.get("connection_type") != "PRIVATE_ENDPOINT":
        problems.append("Data Safe connection must go over a private endpoint")
    if ds.get("tls") is not True:
        problems.append("Data Safe connection must use TLS")
    return problems


def audit_config(cfg):
    """Audit a parsed config document and return a list of findings."""
    findings = []
    findings.extend(validate_database(cfg.get("database", {})))
    findings.extend(validate_admin(cfg.get("admin", {})))
    findings.extend(validate_datasafe(cfg.get("datasafe", {})))
    return findings


def handle(raw):
    """Entry point: raw JSON config -> result dict."""
    try:
        cfg = json.loads(raw)
    except (TypeError, ValueError):
        return {"ok": False, "error": "invalid JSON"}
    if not isinstance(cfg, dict):
        return {"ok": False, "error": "config must be a JSON object"}
    findings = audit_config(cfg)
    return {
        "ok": True,
        "verdict": "pass" if not findings else "fail",
        "findings": findings,
    }


if __name__ == "__main__":
    data = sys.stdin.read()
    print(json.dumps(handle(data), indent=2, sort_keys=True))
