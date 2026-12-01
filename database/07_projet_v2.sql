-- Un projet réel : la reprise de l'application V1 et son raccordement au carnet.
-- Aucune séance fictive, aucun volume horaire et aucune validation d'AC.
BEGIN;
INSERT INTO atelier_sd.outil (code, nom) VALUES
    ('typescript', 'TypeScript'), ('react', 'React'), ('html', 'HTML'), ('css', 'CSS')
ON CONFLICT (code) DO NOTHING;

INSERT INTO atelier_sd.dossier (
    slug, titre, categorie, resume, contexte, contribution, resultat, publication,
    periode_principale_id, statut, demarre_le, depot_url, description_donnees
)
SELECT 'portfolio-but-sd', 'Un portfolio pour raconter trois années de data', 'projet',
    'Conserver les pages du portfolio et les relier à un carnet d’apprentissage PostgreSQL distinct.',
    'La V2 reprend l’application de la V1 : accueil, projets, filtres, compétences, parcours et documentation. Sa base s’inspire des besoins des propositions pédagogiques sans reprendre leur modèle.',
    'Reprise de la présentation React et TypeScript, raccordement du lecteur serveur au schéma atelier_sd, documentation et vérification des calculs et des accès. Version préparée avec l’aide de ChatGPT, à relire et expliquer par l’étudiant.',
    'Une application consultable, reliée aux dossiers, séances, livrables et objectifs du carnet. Les durées de formation et les validations pédagogiques restent à compléter avec leurs sources.',
    'public', p.id, 'en_cours', DATE '2026-12-01',
    'https://github.com/ADLIB-Mrani/Mes-projets-V2',
    'Application V1 et documents du dépôt Mes-projets ; modèle du carnet Test-Portfolio24-11. Aucun horaire des exemples du professeur n’est importé comme donnée personnelle.'
FROM atelier_sd.periode p WHERE p.code = 'S5'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO atelier_sd.dossier_outil (dossier_id, outil_id, usage_precis)
SELECT d.id, o.id, v.usage
FROM (VALUES
    ('typescript', 'Types des données et composants du portfolio.'),
    ('react', 'Interface et filtres du portfolio.'),
    ('html', 'Structure et sémantique des pages.'),
    ('css', 'Charte et mise en page reprises de la V1.'),
    ('postgresql', 'Modèle relationnel, vues et politiques de lecture.'),
    ('github', 'Source complète de la V2 et contrôles automatiques.')
) AS v(code, usage)
JOIN atelier_sd.outil o ON o.code = v.code
JOIN atelier_sd.dossier d ON d.slug = 'portfolio-but-sd'
ON CONFLICT (dossier_id, outil_id) DO NOTHING;

INSERT INTO atelier_sd.livrable (dossier_id, repere, titre, format, url, publie)
SELECT d.id, v.repere, v.titre, v.format, v.url, true
FROM atelier_sd.dossier d CROSS JOIN (VALUES
    ('modele', 'Structure du carnet PostgreSQL', 'code', 'https://github.com/ADLIB-Mrani/Mes-projets-V2/blob/main/database/01_structure.sql'),
    ('documentation', 'Architecture et justification des données', 'rapport', 'https://github.com/ADLIB-Mrani/Mes-projets-V2/blob/main/docs/ARCHITECTURE.md'),
    ('application', 'Lecture des données par l’application', 'code', 'https://github.com/ADLIB-Mrani/Mes-projets-V2/blob/main/lib/portfolio-server.ts')
) AS v(repere, titre, format, url)
WHERE d.slug = 'portfolio-but-sd' ON CONFLICT (dossier_id, repere) DO NOTHING;

INSERT INTO atelier_sd.argumentation (livrable_id, objectif_id, explication, positionnement, publie)
SELECT l.id, ob.id, v.explication, 'decouverte', true
FROM (VALUES
    ('modele', 'C1', 'MOD-01', 'Le script rend explicites les relations, les cardinalités et les contraintes de cohérence. Il illustre le travail de conception ; il ne certifie pas une acquisition de l’étudiant.'),
    ('documentation', 'C3', 'DOC-02', 'Le document explique les choix et la provenance des indicateurs à un lecteur extérieur.'),
    ('application', 'C4', 'EVO-02', 'Le lecteur serveur utilise un contrat propre à la V2, tandis que les pages conservent le format de la V1.')
) AS v(repere, axe_code, objectif_code, explication)
JOIN atelier_sd.dossier d ON d.slug = 'portfolio-but-sd'
JOIN atelier_sd.livrable l ON l.dossier_id = d.id AND l.repere = v.repere
JOIN atelier_sd.axe a ON a.code = v.axe_code
JOIN atelier_sd.referentiel rf ON rf.id = a.referentiel_id AND rf.code = 'SD-CARNET'
JOIN atelier_sd.objectif ob ON ob.axe_id = a.id AND ob.code = v.objectif_code
ON CONFLICT (livrable_id, objectif_id) DO NOTHING;
COMMIT;
