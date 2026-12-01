-- Raccordement du carnet à l'application de la V1, sans changer son interface.
-- À appliquer après 01 à 04 ; ne touche pas au schéma portfolio de la V1.
BEGIN;
ALTER TABLE atelier_sd.dossier
    ADD COLUMN periode_principale_id uuid REFERENCES atelier_sd.periode(id),
    ADD COLUMN statut text NOT NULL DEFAULT 'en_cours' CHECK (statut IN ('en_cours', 'termine')),
    ADD COLUMN demarre_le date,
    ADD COLUMN depot_url text CHECK (depot_url ~ '^https?://[^[:space:]]+$'),
    ADD COLUMN livrable_url text CHECK (livrable_url ~ '^https?://[^[:space:]]+$'),
    ADD COLUMN description_donnees text;
CREATE INDEX dossier_periode_principale_idx ON atelier_sd.dossier (periode_principale_id);

CREATE VIEW public.portfolio_v2_snapshot WITH (security_invoker = true) AS
WITH dossiers_publics AS (
    SELECT * FROM atelier_sd.dossier WHERE publication = 'public'
), formation AS (
    SELECT s.* FROM atelier_sd.seance s
    JOIN dossiers_publics d ON d.id = s.dossier_id
    WHERE d.categorie = 'formation' AND s.publie
), outils AS (
    SELECT dor.dossier_id, jsonb_agg(o.nom ORDER BY o.nom) AS noms
    FROM atelier_sd.dossier_outil dor JOIN atelier_sd.outil o ON o.id = dor.outil_id
    GROUP BY dor.dossier_id
), mobilisations AS (
    SELECT s.dossier_id, a.code
    FROM atelier_sd.seance s JOIN atelier_sd.repartition rp ON rp.seance_id = s.id
    JOIN atelier_sd.axe a ON a.id = rp.axe_id
    JOIN atelier_sd.referentiel rf ON rf.id = a.referentiel_id AND rf.code = 'SD-CARNET'
    WHERE s.publie
    UNION
    SELECT l.dossier_id, a.code
    FROM atelier_sd.livrable l JOIN atelier_sd.argumentation ar ON ar.livrable_id = l.id
    JOIN atelier_sd.objectif ob ON ob.id = ar.objectif_id
    JOIN atelier_sd.axe a ON a.id = ob.axe_id
    JOIN atelier_sd.referentiel rf ON rf.id = a.referentiel_id AND rf.code = 'SD-CARNET'
    WHERE l.publie AND ar.publie
), heures AS (
    SELECT v.axe_code, sum(v.minutes_ponderees) / 60 AS total
    FROM atelier_sd.v_ventilation v JOIN formation f ON f.id = v.seance_id
    JOIN atelier_sd.axe a ON a.id = v.axe_id
    JOIN atelier_sd.referentiel rf ON rf.id = a.referentiel_id AND rf.code = 'SD-CARNET'
    WHERE v.qualite_duree = 'sourcee' GROUP BY v.axe_code
)
SELECT jsonb_build_object(
    'version', 2, 'dataModel', 'atelier_sd',
    'projects', coalesce((SELECT jsonb_agg(jsonb_build_object(
        'slug', d.slug, 'title', d.titre, 'summary', d.resume,
        'semester', p.semestre,
        'origin', CASE d.categorie WHEN 'alternance' THEN 'alternance' WHEN 'personnel' THEN 'personnel' ELSE 'but' END,
        'status', d.statut, 'published', true,
        'context', coalesce(d.contexte, 'À renseigner'),
        'contribution', coalesce(d.contribution, 'À renseigner'),
        'result', coalesce(d.resultat, 'À renseigner'),
        'dataSource', coalesce(d.description_donnees, 'Source à préciser'),
        'startedAt', d.demarre_le, 'repositoryUrl', d.depot_url, 'deliverableUrl', d.livrable_url,
        'technologies', coalesce(o.noms, '[]'::jsonb),
        'competences', coalesce((SELECT jsonb_agg(m.code ORDER BY m.code)
            FROM mobilisations m WHERE m.dossier_id = d.id AND m.code IN ('C1','C2','C3','C4')), '[]'::jsonb)
    ) ORDER BY d.cree_le DESC, d.slug)
    FROM dossiers_publics d LEFT JOIN atelier_sd.periode p ON p.id = d.periode_principale_id
    LEFT JOIN outils o ON o.dossier_id = d.id WHERE d.categorie <> 'formation'), '[]'::jsonb),
    'formationMinutes', (SELECT sum(duree_minutes) FROM formation WHERE qualite_duree = 'sourcee'),
    'estimatedFormationMinutes', (SELECT sum(duree_minutes) FROM formation WHERE qualite_duree = 'estimee'),
    'unknownFormationSessions', (SELECT count(*) FROM formation WHERE qualite_duree = 'inconnue'),
    'hoursByCompetence', jsonb_build_object(
        'C1', (SELECT total FROM heures WHERE axe_code = 'C1'),
        'C2', (SELECT total FROM heures WHERE axe_code = 'C2'),
        'C3', (SELECT total FROM heures WHERE axe_code = 'C3'),
        'C4', (SELECT total FROM heures WHERE axe_code = 'C4')
    ),
    -- Les objectifs du carnet et les relectures ne sont pas des validations institutionnelles.
    'validatedAc', null,
    'updatedAt', (SELECT max(cree_le)::date FROM dossiers_publics)
) AS payload;
REVOKE ALL ON public.portfolio_v2_snapshot FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.portfolio_v2_snapshot TO anon, authenticated;
COMMENT ON VIEW public.portfolio_v2_snapshot IS
    'Contrat du site V2, issu du carnet atelier_sd ; le site V1 continue de lire public.portfolio_snapshot.';
COMMIT;
