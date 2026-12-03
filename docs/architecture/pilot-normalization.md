# Normalization of the pilot relations

This appendix covers the 18 roster and assessment relations introduced in migrations
`0016`–`0022`. See the [core normalization analysis](normalization.md) for the base schema
and the definitions of 1NF, 2NF, 3NF and BCNF. Migration `0023` adds a derived query.

| Relation                            | Declared key or alternate keys                                              | Determined facts or relationship                   |
| ----------------------------------- | --------------------------------------------------------------------------- | -------------------------------------------------- |
| `pilot.department`                  | `department_id`; `institution_id, department_code`                          | Department name and identifiers                    |
| `pilot.offering_department`         | `offering_id`                                                               | Reviewing department                               |
| `pilot.offering_duty`               | `offering_id, user_id, duty`                                                | All-key offering-to-user assignment                |
| `pilot.department_duty`             | `department_id, term_id, user_id, duty`                                     | All-key term-scoped assignment                     |
| `pilot.roster_delegation`           | `delegation_id`                                                             | Department, term, grantor, grantee and time window |
| `assessment.offering_policy`        | `offering_id`                                                               | Policy identifier and version                      |
| `assessment.batch`                  | `batch_id`; `offering_id, stage, revision_no`; `author_id, idempotency_key` | Authored revision and creation time                |
| `assessment.mark`                   | `batch_id, enrolment_id, component_code`                                    | One mark or an absence for the component           |
| `assessment.batch_submission`       | `batch_id`                                                                  | Submission time                                    |
| `assessment.validation_delegation`  | `delegation_id`                                                             | Department, term, grantor, grantee and time window |
| `assessment.validation_report`      | `batch_id`                                                                  | Delegation, missing-row count, note and time       |
| `assessment.batch_review`           | `batch_id`                                                                  | Reviewer, verdict, reason and time                 |
| `assessment.publication`            | `publication_id`; `offering_id, kind`                                       | Publisher and time                                 |
| `assessment.publication_input`      | `publication_id, batch_id`                                                  | All-key publication-to-input association           |
| `assessment.publication_attendance` | `publication_id, enrolment_id`                                              | Attendance percentage and eligibility              |
| `assessment.publication_grade`      | `record_id, version_no`; `publication_id, record_id`                        | Publication-to-grade version association           |
| `assessment.pvp_mark`               | `evidence_id, component_code`                                               | Revised mark for the evidence and component        |
| `assessment.final_grade`            | `publication_id, record_id`                                                 | Grade version frozen in the final manifest         |

Each cell stores one domain value in 1NF. In the supported pilot rules the listed determinants
are superkeys. Marks depend on the whole batch, enrolment and component key in 2NF.
The grantee of a validation report is resolved via its delegation, and the proposer of
a revised mark via its evidence. Those joins avoid storing transitive dependencies for
3NF. All-key links have no non-key attributes, and the remaining identified dependencies
have superkey determinants for BCNF. A record occurs at most once in a final manifest under
the supported workflow, which allows one final publication per offering and checks membership.

The migration constraints and guarded routines enforce valid role and stage domains,
nonnegative marks, membership of marks and grade references, delegation windows, and
one review per batch. Attendance requires its own eligibility fact, because the pilot
accepts an explicitly supplied decision and supports unknown percentage.
See the [assessment batch model](assessment-batches.md),
[result publication rules](result-publication.md) and
[paper-viewing correction rules](pvp-corrections.md).
