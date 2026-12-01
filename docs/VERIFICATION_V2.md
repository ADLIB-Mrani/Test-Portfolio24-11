# Vérification de la V2 — 1er décembre 2026

- Application construite avec Next.js en mode production ; contrôle TypeScript réussi.
- Quatre tests de filtres, confidentialité, données inconnues et liens externes réussis.
- Vingt contrats SQL du carnet et six contrats de raccordement de l’application réussis sur Supabase, sous le rôle visiteur pour les contrôles de lecture. Les fixtures ont été annulées.
- Contrôle de sécurité Supabase sans anomalie signalée.
- Douze routes vérifiées sur le serveur Node.js local de production : pages, API, médias et projet inconnu en 404. La feuille de style est accessible.
- L’API de santé confirme `storage: supabase`, `version: 2`, `dataModel: atelier_sd` et un projet publié.
- Le projet renvoyé par l’API pointe vers le dépôt cible de la V2 ; les données personnelles non renseignées restent inconnues.
- Le fichier CSS est identique à celui de la V1 : SHA-256 `b4231d3a768d46afb31772c97c97fbf86f592d2810300adda9bb0bb2cc9ad986`.

La compilation et ces contrôles HTTP ne constituent pas une vérification visuelle de tous les écrans. La publication sur un nouveau service Render sera vérifiée séparément avant d’annoncer un lien public pour la V2.
