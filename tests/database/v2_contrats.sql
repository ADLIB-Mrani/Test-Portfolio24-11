-- Contrat entre le carnet et les pages reprises de la V1.
-- Six contrôles avec données de test annulées dans une sous-transaction.
DO $test$
DECLARE
    avant jsonb; apres jsonb;
    formation_id uuid; projet_id uuid; prive_id uuid; periode_id_test uuid;
    source_id_test uuid; seance_id_test uuid; axe1 uuid; axe2 uuid;
    suffixe text := replace(gen_random_uuid()::text, '-', '');
BEGIN
  BEGIN
    EXECUTE 'SET LOCAL ROLE anon';
    SELECT payload INTO STRICT avant FROM public.portfolio_v2_snapshot;
    EXECUTE 'RESET ROLE';
    SELECT id INTO STRICT periode_id_test FROM atelier_sd.periode WHERE code = 'S5';
    SELECT a.id INTO STRICT axe1 FROM atelier_sd.axe a
      JOIN atelier_sd.referentiel r ON r.id = a.referentiel_id AND r.code = 'SD-CARNET' WHERE a.code = 'C1';
    SELECT a.id INTO STRICT axe2 FROM atelier_sd.axe a
      JOIN atelier_sd.referentiel r ON r.id = a.referentiel_id AND r.code = 'SD-CARNET' WHERE a.code = 'C2';
    INSERT INTO atelier_sd.provenance (code, titre, nature)
      VALUES ('V2-TEST-' || suffixe, 'Source fictive annulée', 'document') RETURNING id INTO source_id_test;
    INSERT INTO atelier_sd.dossier (slug, titre, categorie, resume, publication)
      VALUES ('formation-test-' || suffixe, 'Formation fictive annulée', 'formation', 'Fixture', 'public') RETURNING id INTO formation_id;
    INSERT INTO atelier_sd.dossier (slug, titre, categorie, resume, publication, periode_principale_id, depot_url)
      VALUES ('projet-test-' || suffixe, 'Projet fictif annulé', 'projet', 'Fixture', 'public', periode_id_test, 'https://example.invalid/v2') RETURNING id INTO projet_id;
    INSERT INTO atelier_sd.dossier (slug, titre, categorie, resume)
      VALUES ('prive-test-' || suffixe, 'Projet privé fictif', 'projet', 'Fixture') RETURNING id INTO prive_id;
    INSERT INTO atelier_sd.seance (dossier_id, periode_id, provenance_id, repere, description, duree_minutes, qualite_duree, publie)
      VALUES (formation_id, periode_id_test, source_id_test, 'SOURCE', 'Formation sourcee', 90, 'sourcee', true) RETURNING id INTO seance_id_test;
    INSERT INTO atelier_sd.repartition VALUES
      (seance_id_test, axe1, 1, 'Un tiers'), (seance_id_test, axe2, 2, 'Deux tiers');
    INSERT INTO atelier_sd.seance (dossier_id, periode_id, provenance_id, repere, description, duree_minutes, qualite_duree, publie)
      VALUES (projet_id, periode_id_test, source_id_test, 'PROJET', 'Temps de projet hors formation', 1000, 'sourcee', true),
             (prive_id, periode_id_test, source_id_test, 'PRIVE', 'Parent prive', 6000, 'sourcee', true);
    INSERT INTO atelier_sd.seance (dossier_id, periode_id, repere, description, duree_minutes, qualite_duree, publie)
      VALUES (formation_id, periode_id_test, 'ESTIME', 'Temps estime distinct', 20, 'estimee', true);
    INSERT INTO atelier_sd.seance (dossier_id, periode_id, repere, description, publie)
      VALUES (formation_id, periode_id_test, 'INCONNU', 'Temps non chiffre', true);
    CREATE TEMP TABLE contexte_v2 AS SELECT suffixe AS suffixe_test;
    GRANT SELECT ON contexte_v2 TO anon;
    EXECUTE 'SET LOCAL ROLE anon';
    SELECT payload INTO STRICT apres FROM public.portfolio_v2_snapshot;

    IF apres->>'version' IS DISTINCT FROM '2' OR apres->>'dataModel' IS DISTINCT FROM 'atelier_sd'
       OR jsonb_typeof(apres->'projects') IS DISTINCT FROM 'array' THEN RAISE EXCEPTION 'V2-1: contrat incorrect'; END IF;
    IF NOT EXISTS (SELECT 1 FROM jsonb_array_elements(apres->'projects') p
       WHERE p->>'slug' = 'projet-test-' || (SELECT suffixe_test FROM contexte_v2)
         AND p->>'semester' = '5' AND p->>'repositoryUrl' = 'https://example.invalid/v2'
         AND p->>'published' = 'true') THEN RAISE EXCEPTION 'V2-2: metadonnees perdues'; END IF;
    IF EXISTS (SELECT 1 FROM jsonb_array_elements(apres->'projects') p
       WHERE p->>'slug' IN ('prive-test-' || (SELECT suffixe_test FROM contexte_v2),
                           'formation-test-' || (SELECT suffixe_test FROM contexte_v2)))
       THEN RAISE EXCEPTION 'V2-3: brouillon ou formation dans les projets'; END IF;
    IF (apres->>'formationMinutes')::numeric IS DISTINCT FROM coalesce((avant->>'formationMinutes')::numeric, 0) + 90
       THEN RAISE EXCEPTION 'V2-4: temps de projet ou estimation compte comme formation sourcee'; END IF;
    IF (apres->'hoursByCompetence'->>'C1')::numeric IS DISTINCT FROM coalesce((avant->'hoursByCompetence'->>'C1')::numeric, 0) + 0.5
       OR (apres->'hoursByCompetence'->>'C2')::numeric IS DISTINCT FROM coalesce((avant->'hoursByCompetence'->>'C2')::numeric, 0) + 1
       OR (apres->>'unknownFormationSessions')::bigint <> (avant->>'unknownFormationSessions')::bigint + 1
       OR (apres->>'estimatedFormationMinutes')::numeric IS DISTINCT FROM coalesce((avant->>'estimatedFormationMinutes')::numeric, 0) + 20
       THEN RAISE EXCEPTION 'V2-5: ventilation ou qualite des temps incorrecte'; END IF;
    IF apres->'validatedAc' IS DISTINCT FROM 'null'::jsonb
       THEN RAISE EXCEPTION 'V2-6: validation pedagogique inventee'; END IF;
    EXECUTE 'RESET ROLE';
    RAISE EXCEPTION USING ERRCODE = 'PZ002', MESSAGE = 'V2_TESTS_OK_ROLLBACK';
  EXCEPTION WHEN SQLSTATE 'PZ002' THEN
    IF SQLERRM <> 'V2_TESTS_OK_ROLLBACK' THEN RAISE; END IF;
  END;
END
$test$;
SELECT '6 contrats application V2 réussis ; fixtures annulées' AS resultat;
