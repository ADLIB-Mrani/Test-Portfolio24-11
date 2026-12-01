# Architecture de la V2

Les composants de présentation de la V1 continuent de lire les mêmes champs : projets, semestres, compétences mobilisées, outils et indicateurs. Le serveur interroge désormais `public.portfolio_v2_snapshot`. Le contrat contient `version: 2` et `dataModel: atelier_sd` ; une réponse d’un autre modèle est rejetée.

La V2 utilise les 13 tables du carnet décrit dans le [modèle](base/MODELE.md) et son [dictionnaire](base/DICTIONNAIRE.md). Ce sont des dossiers, séances, répartitions, livrables et argumentations, distincts des activités mono-compétence des propositions reçues.

## Métadonnées ajoutées au dossier

| Colonne | Usage dans les pages |
| --- | --- |
| `periode_principale_id` | Semestre principal ; clé étrangère vers `periode` |
| `statut` | Projet en cours ou terminé |
| `demarre_le` | Date de début connue |
| `depot_url` | Lien vers le code |
| `livrable_url` | Lien facultatif vers un résultat |
| `description_donnees` | Origine et limites des données |

Le fichier 06 ajoute ces colonnes et la vue de lecture. Le fichier 07 documente le projet réel de reprise de la V1 : aucun faux cours ni aucune durée ne sont ajoutés pour alimenter l’interface.

## Origine des champs

| Champ | Source |
| --- | --- |
| `projects` | Dossiers publics de type projet, personnel ou alternance |
| `technologies` | Outils associés au dossier |
| `competences` | Axes des objectifs illustrés par les livrables publics ou mobilisés par les séances publiées |
| `formationMinutes` | Durées sourcées de dossiers de formation publiés |
| `hoursByCompetence` | Répartition pondérée des mêmes séances, convertie en heures après calcul |
| `validatedAc` | `null` : les objectifs livrés ne sont pas des validations d’AC officiels |
| `updatedAt` | Date de création du dossier publié le plus récent, et non journal de toutes les modifications |

Les estimations et le nombre de durées inconnues sont disponibles séparément dans l’API. Un temps de projet ne devient pas automatiquement un temps de formation. Les dossiers de formation ne sont pas ajoutés à la liste des réalisations.

## Lecture et confidentialité

Le navigateur appelle les pages et l’API de l’application. Le serveur reçoit les variables Supabase et lit la vue V2 avec le rôle visiteur. Aucune clé secrète de service n’est utilisée.

Les politiques RLS restent actives. Les vues utilisent `security_invoker` et les visiteurs ont seulement des droits de lecture. Publier un dossier n’ouvre pas ses documents privés. Les calculs V2 sont testés sous le rôle `anon`.

Le point d’entrée de la V1 n’est pas modifié. Les scripts de son ancien modèle sont dans `docs/historique-v1/database/`, hors de l’installation de la V2.
