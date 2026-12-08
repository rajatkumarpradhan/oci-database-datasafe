# oci-database-datasafe

A free-tier **Autonomous Database** with **Data Safe** registration: 2 ECPU /
20 GB OLTP database on a private endpoint with mTLS required, registered as a
Data Safe target over a Data Safe private endpoint, and a Monitoring CRITICAL
alarm on CPU saturation. Plus a dependency-free Python auditor that checks a
database configuration JSON against guardrails.

## Deployment status (read this first)

Nothing in this repo has been applied to a live OCI tenancy. What has actually
run, in CI and locally:

- 20 Python unit + hygiene tests (`python -m unittest discover -s tests`)
- `terraform fmt -check -recursive`, `init -backend=false`, `validate`
- 6 offline `terraform test` runs against a mocked provider (no cloud calls)

The Python auditor runs offline against JSON documents. The bundled
`audit/sample_database_config.json` is a SIMULATED, hand-written sample,
clearly labeled as such. Real deployment waits on tenancy credentials and
explicit approval; see the bottom of this README.

## Architecture

```
VCN + private subnet (no internet ingress)
        |  private endpoint, mTLS required
        v
Autonomous Database (OLTP, 2 ECPU, 20 GB, free tier)
        |  registered as Data Safe target via Data Safe private endpoint
        v
Data Safe (assessments, auditing)        Monitoring alarm (CPU > 90%) -> ONS -> email
```

| Module | Resources |
|---|---|
| `network` | VCN + private subnet |
| `database` | Autonomous Database (free tier, mTLS, private endpoint) |
| `datasafe` | Data Safe private endpoint + target database registration |
| `monitoring` | ONS topic + CRITICAL alarm on CpuUtilization |

## Python tool: database auditor

`audit/database_auditor.py` validates a database config document: free-tier
shape, private access, auto-scaling off in dev, no admin password in the
config, and Data Safe registration over TLS. Pure standard library, no OCI SDK.

```sh
python audit/database_auditor.py < audit/sample_database_config.json
```

## CI

GitHub Actions (`.github/workflows/ci.yml`) runs the Python test matrix
(3.10-3.12) and the Terraform gates above. Everything runs with no cloud
credentials.

## Real deployment path (not done yet)

1. Fill `terraform/environments/dev/terraform.tfvars` from `.example` (never commit it; prefer vault-sourced secrets).
2. `terraform -chdir=terraform/environments/dev init && apply` with your own tenancy.
3. Connect with the wallet (mTLS) and run a Data Safe security assessment.
4. Only after a verified `apply` may anyone claim this is deployed. No Oracle
   confidential code or customer data is used anywhere in this repo.
