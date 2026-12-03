-- Institution-scoped publication progress. No student or offering identifiers leave this function.
CREATE FUNCTION assessment.dean_overview(p_digest text)
RETURNS TABLE(institution_id uuid, department_code text, term_code text,
  awaiting_provisional integer, provisional integer, final integer)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,assessment,pg_temp AS $$
DECLARE actor uuid;
BEGIN
  actor:=workflow.actor_for_session(p_digest);
  IF NOT EXISTS (
    SELECT FROM academic.role_assignment ra
    WHERE ra.user_id=actor AND ra.role_code='dean_academics'
  ) THEN
    RAISE EXCEPTION 'Academic oversight is restricted to dean accounts' USING ERRCODE='42501';
  END IF;

  RETURN QUERY
    SELECT o.institution_id, d.department_code, t.term_code,
      count(*) FILTER (WHERE pp.publication_id IS NULL)::integer,
      count(*) FILTER (WHERE pp.publication_id IS NOT NULL AND fp.publication_id IS NULL)::integer,
      count(*) FILTER (WHERE fp.publication_id IS NOT NULL)::integer
    FROM assessment.offering_policy policy
    JOIN academic.course_offering_context o ON o.offering_id=policy.offering_id
    JOIN pilot.offering_department od ON od.offering_id=o.offering_id
    JOIN pilot.department d ON d.department_id=od.department_id
    JOIN academic.academic_term t ON t.term_id=o.term_id
    LEFT JOIN assessment.publication pp ON pp.offering_id=o.offering_id AND pp.kind='provisional'
    LEFT JOIN assessment.publication fp ON fp.offering_id=o.offering_id AND fp.kind='final'
    WHERE EXISTS (
      SELECT FROM academic.role_assignment ra
      WHERE ra.user_id=actor AND ra.institution_id=o.institution_id AND ra.role_code='dean_academics'
    )
    GROUP BY o.institution_id, d.department_code, t.term_code
    ORDER BY o.institution_id, t.term_code, d.department_code;
END $$;

REVOKE ALL ON FUNCTION assessment.dean_overview(text) FROM PUBLIC;
ALTER FUNCTION assessment.dean_overview(text) OWNER TO academic_assessment_owner;
GRANT EXECUTE ON FUNCTION assessment.dean_overview(text) TO scholarproof_api_access;
