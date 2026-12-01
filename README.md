# Portfolio BUT Science des données — V2

Application complète de Mohamed Mrani Alaoui, reprise de la V1 et raccordée à une base de conception distincte. La présentation, la navigation, les filtres et les pages sont conservés.

Dépôt de destination : [ADLIB-Mrani/Mes-projets-V2](https://github.com/ADLIB-Mrani/Mes-projets-V2). Publication Render en préparation ; le lien sera ajouté après vérification du déploiement.

## La même application, avec la base du carnet

| Élément | V2 |
| --- | --- |
| Interface | React, TypeScript, CSS de la V1 |
| Pages | Accueil, projets, détail, compétences, alternance, parcours et documents |
| Recherche | Filtres combinés, conservés dans l’URL |
| Serveur Render | Next.js sur Node.js, comme la V1 déployée |
| Base Supabase | Schéma `atelier_sd`, 13 tables du carnet d’apprentissage |
| Contrat de lecture | `public.portfolio_v2_snapshot` |
| Projet affiché | Le portfolio réel, ses six technologies et trois livrables versionnés |

La structure de la base s’inspire du besoin des propositions pédagogiques : suivre des compétences, des heures et des preuves. Son organisation repose sur des dossiers, des séances réparties entre axes, des livrables argumentés et des avis datés. Les scripts du professeur et leurs horaires ne sont pas importés. Voir le [comparatif de conception](docs/base/CHOIX_ET_DIFFERENCES.md).

La V1 provient de [Mes-projets](https://github.com/ADLIB-Mrani/Mes-projets), commit `8609dc9c7b27a441d8e4e128d0ee645bff1c6887`. Le carnet provient de [Test-Portfolio24-11](https://github.com/ADLIB-Mrani/Test-Portfolio24-11), commit `9b7ced1101a565ccc3ba427dc44baa4f1ea69851`. La V2 adapte ce modèle au contrat des pages.

## Lancer l’application

Prérequis : Node.js 24 et npm. La version utilisée sur Render est fixée dans `.node-version`.

```bash
npm ci --include=dev
npm run build:render
npm run start:render
```

Fournir au serveur `SUPABASE_URL` et `SUPABASE_PUBLISHABLE_KEY`, selon `.env.example`. Ne pas versionner leurs valeurs réelles. Le serveur lit la vue V2 avec la clé publiable ; les droits et politiques PostgreSQL filtrent les données diffusables. Sans connexion, les pages peuvent montrer le contenu de référence, mais `/api/health` signale un service dégradé.

Le serveur écoute sur `0.0.0.0` et utilise `PORT`. Les commandes `npm run dev`, `npm run build` et `npm start` conservent aussi le parcours Vinext/Cloudflare de la V1 ; Render utilise les commandes `:render`.

## Installer la base

Le carnet est installé dans le projet Supabase existant `portfolio-but-sd`. Les fichiers 06 de raccordement et 07 du projet réel ont été appliqués pour la V2.

Pour une base neuve : exécuter **01, 02, 03, 04, 06 puis 07**, ou `make installer` avec un client `psql` configuré. Le fichier 05 contient des exemples de lecture. Les rôles `anon` et `authenticated` existent sur Supabase ; `tests/database/roles_ci.sql` sert uniquement à une base de test vierge.

Les installations initiales échouent si leurs objets existent déjà. Elles ne suppriment aucun schéma. Les scripts de démarrage utilisent des clés métier et n’écrasent pas les contenus déjà édités. La V1 conserve son schéma `portfolio` et sa vue `public.portfolio_snapshot`.

## Données et limites

Les projets publiés proviennent des dossiers diffusables. Les technologies viennent de leurs associations d’outils ; les compétences sont reliées aux livrables argumentés ou aux répartitions des séances.

Les compteurs de formation lisent uniquement les séances de formation **sourcées**. Les estimations restent séparées et les durées inconnues restent `null`. Aucun horaire étudiant n’a été inventé pour remplir les pages. Les huit objectifs du carnet sont personnels : leur présence et les avis ne sont pas des validations institutionnelles d’AC.

L’alternance, les projets supplémentaires et les horaires doivent être renseignés avec les données diffusables de l’étudiant. L’édition se fait dans Supabase Studio ou par SQL ; cette livraison ne comporte pas d’interface d’administration.

## Vérifier et comprendre

```bash
npm test
npm run build:render
make verifier
```

Les workflows vérifient l’application et une installation PostgreSQL vierge. Les tests de données utilisent des écritures annulées, sans laisser de séances fictives.

- [Architecture et raccordement](docs/ARCHITECTURE.md)
- [Modèle du carnet et diagrammes](docs/base/MODELE.md)
- [Dictionnaire des tables](docs/base/DICTIONNAIRE.md)
- [Déploiement Render](docs/DEPLOIEMENT_RENDER.md)
- [Journal de cette version](AVANCEMENT.md)

Les documents de la V1 sont conservés dans `docs/historique-v1/`. La conception et le code ont été préparés avec l’aide de ChatGPT et doivent être compris et relus par l’étudiant.
