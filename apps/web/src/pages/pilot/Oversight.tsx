import { useEffect, useState } from 'react';
import type { PilotPublicationProgress } from '@scholarproof/contracts';
import { message } from '../../api.js';
import type { Api } from '../../types.js';
import { Alert, Empty, Panel } from '../../ui.js';

const statuses = [
  ['awaitingProvisional', 'Awaiting publication'],
  ['provisional', 'Provisional'],
  ['final', 'Final'],
] as const;

export function Oversight({ api }: { api: Api }) {
  const [departments, setDepartments] = useState<PilotPublicationProgress[] | null>(null);
  const [error, setError] = useState('');
  useEffect(() => {
    let active = true;
    void api<{ departments: PilotPublicationProgress[] }>('/pilot/oversight')
      .then((response) => {
        if (active) setDepartments(response.departments);
      })
      .catch((reason) => {
        if (active) setError(message(reason));
      });
    return () => {
      active = false;
    };
  }, [api]);

  if (error) return <Alert>{error}</Alert>;
  if (!departments) return <p role="status">Loading publication progress…</p>;
  if (!departments.length)
    return (
      <Empty title="No pilot offerings">
        Publication progress will appear when offerings are configured.
      </Empty>
    );

  const multipleInstitutions =
    new Set(departments.map(({ institutionId }) => institutionId)).size > 1;
  return (
    <Panel title="Publication progress" subtitle="Offering counts by department and term">
      <div className="pilot-cards">
        {departments.map((row) => (
          <article
            className="pilot-card pilot-progress"
            key={`${row.institutionId}/${row.departmentCode}/${row.termCode}`}
          >
            <header>
              <h3>
                {row.departmentCode} · {row.termCode}
              </h3>
              {multipleInstitutions && <small>{row.institutionId}</small>}
            </header>
            <div className="pilot-progress-bar" aria-hidden="true">
              {statuses.map(([status]) => (
                <span key={status} data-status={status} style={{ flexGrow: row[status] }} />
              ))}
            </div>
            <dl>
              {statuses.map(([status, label]) => (
                <div key={status}>
                  <dt>{label}</dt>
                  <dd>{row[status]}</dd>
                </div>
              ))}
            </dl>
          </article>
        ))}
      </div>
    </Panel>
  );
}
