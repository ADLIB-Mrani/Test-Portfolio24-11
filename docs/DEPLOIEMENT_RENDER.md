# Déploiement de la V2 sur Render

| Paramètre | Valeur |
| --- | --- |
| Dépôt cible | `https://github.com/ADLIB-Mrani/Mes-projets-V2` |
| Branche | `main` |
| Runtime | Node.js |
| Région | Frankfurt |
| Offre de calcul | Free |
| Build | `npm ci --include=dev && npm test && npm run build:render` |
| Démarrage | `npm run start:render` |

La publication est en préparation. Le service V2 sera créé séparément de `portfolio-mohamed-mrani` et son adresse sera consignée après confirmation de l’état `live`.

## Configuration

Renseigner `SUPABASE_URL` et `SUPABASE_PUBLISHABLE_KEY` dans les variables du service. Utiliser une clé publiable active du projet `portfolio-but-sd`. Ajouter `NEXT_TELEMETRY_DISABLED=1`. Les valeurs réelles ne doivent pas apparaître dans les fichiers versionnés ou les journaux.

Le serveur écoute sur `0.0.0.0` et utilise `PORT`. La base est sur Supabase : aucune base Render supplémentaire n’est nécessaire.

## Vérifier la publication

1. Attendre la confirmation `live` de Render pour le commit déployé.
2. Vérifier `/api/health` : `status: ok`, `storage: supabase`, `version: 2`, `dataModel: atelier_sd`.
3. Vérifier les pages, les filtres, les médias et les styles.
4. Vérifier qu’un projet inconnu renvoie 404 et que la clé n’est pas présente dans les réponses.
5. Ajouter l’adresse obtenue au README.

L’offre gratuite peut se mettre en veille après une période d’inactivité et nécessiter un temps de redémarrage.
