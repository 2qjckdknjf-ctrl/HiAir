# EVIDENCE_INDEX — 2026-12-05

Directory: `.evidence/dec5-autonomous-2026-12-05/`

| File | Meaning |
|---|---|
| `01-preflight.txt` | task_preflight HIAIR-REL-001 |
| `02*.txt` | production API smoke probes |
| `03*-external-readiness.txt` | credentials/QA/store/legal readiness |
| `04*-ext-evidence*.txt` | EXT evidence-completeness |
| `05-ext-closure-readiness.txt` | EXT closure-readiness |
| `06-core-1202-host-inventory.txt` | Docker/Sandboxes/Dependabot inventory |
| `07-devices.txt` / `10-apps.json` / `11-launch.txt` | physical device connected, 347 installed, early Locked |
| `12-pip-install.txt` | local arm64 venv bootstrap |
| `13*-pytest*.txt` / `14-risk-differential.txt` | targeted pytest |
| `10-locale-pred-tests.log` | locale risk-label + PRED evidence + dependabot pytest |
| `physical-347/` | unlocked installed-app UITest bundles, logs, screenshots |

Docs:

- `docs/audit/CORE_1202_01_HOST_INVENTORY_2026-12-05.md`
- `docs/audit/HIAIR_1202_01_AIFS_AIRMPA_PROTOCOL_2026-12-05.md`
- `docs/execution/autonomous/EXT_MISSING_FIELDS_2026-12-05.md`
- `docs/execution/autonomous/PHYSICAL_QA_347_MATRIX_2026-12-05.md`
- Issue comments on #4/#5/#6 (2026-12-05)
