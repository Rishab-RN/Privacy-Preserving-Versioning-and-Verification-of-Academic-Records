# Academic records pilot release guide

The pilot uses 42 local accounts, 28 synthetic students, one course and three sections.
Use CD252IA section AI-A for the full workflow and AI-B or IS-A to show scope boundaries.
The [project journey](../project-journey.md) records what was run and what passed.

## Prepare a local demonstration

Follow the [local setup](local-development.md) for Node 24, npm 11, Docker, PostgreSQL and
MongoDB. Apply the migrations and provision the restricted identities before running the API.

```powershell
npm ci
npm run setup
npm run infra:config
npm run infra:up
npm run db:migrate
npm run access:setup
npm run worker:setup
npm run pilot:setup
npm run zk:setup
npm run build
```

Run `npm run start:api` and `npm run dev:web` in separate terminals. Open the URL printed
by Vite. Use the account IDs in the [pilot walkthrough](pilot-demo.md). Passwords are in the
local ignored pilot accounts file. Keep that file and private witness/signing material out of
recordings, submitted reports and the repository.

The [integrated verification demo](integrated-verification-demo.md) gives the additional
worker, signing, Neo4j and Python setup for the cross-store review. The application already
has a separate synthetic legacy workflow for that demo.

## Acceptance checks

| Goal                          | Reproduce                                                         | Expected result                                                                         |
| ----------------------------- | ----------------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| Database integrity            | `npm run test:db`                                                 | Isolated SQL authority, migration, temporal and concurrency checks pass.                |
| API and role separation       | `npm run test:integration`                                        | Own-record scope, role denial, independent approvals and aggregate-only oversight pass. |
| Marks to results              | `npm run test:web -- tests/browser/pilot.spec.ts`                 | AI-A publishes 12 results, including one revised record in the final manifest.          |
| Private verification          | `npm run test:zk` and the last steps of the pilot walkthrough     | The version 2 threshold proof verifies with public inputs and a fresh challenge.        |
| Tamper verification           | [Signed workflow walkthrough](integrated-verification-demo.md)    | A valid proof checks against the checkpoint. Modified evidence fails verification.      |
| Provenance and anomaly review | [Provenance](provenance-demo.md) and [anomaly](anomaly-demo.md)   | The review shows approval relationships, projection freshness and explained scores.     |
| Recovery                      | [Cross-store recovery scenarios](integrated-verification-demo.md) | Replay restores the affected projection without changing the SQL authority.             |

Use a fresh synthetic pilot for the state-changing browser journey. When AI-A already has
marks, use the resulting state to show the student result, proof and oversight. Use a fresh
CI database for another full journey. The browser captures synthetic screenshots under
`.runtime/frontend-evidence/`.

## Evaluation and deployment boundaries

- The [verification benchmark](verification-benchmark.md) measures Merkle and Groth16
  components. The provenance guide measures graph visibility and catch-up, and the anomaly
  guide defines the synthetic evaluation splits and baselines.
- Signed events cover approved grade corrections and proof issuance. Provisional and final
  pilot publication manifests are separately recorded in append-only SQL relations.
- The case intake package implements eligibility and routing rules. The live pilot's
  revaluation path begins with a registrar recording a reviewed paper-viewing correction.
- Institutional deployment requires policy approval, real identity and source-system
  integration, operational key custody, an independently reviewed ceremony, and evaluation
  on institution-approved records. The synthetic results support a research prototype.
