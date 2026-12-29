---
name: OpenCode API
description: Inspecter ou modifier l’état d’une instance OpenCode V2 via son API HTTP — projets, sessions, permissions persistantes, configuration et service. À utiliser pour requêter l’API, lister ou révoquer des autorisations enregistrées, ou automatiser OpenCode.
---

# OpenCode API

Utilise l’API HTTP OpenCode V2 pour administrer l’instance. Passe par `opencode api`, qui gère la découverte du service et son authentification. Réserve les outils intégrés aux opérations qu’ils couvrent directement et utilise toujours l’API pour les mutations plutôt que de modifier SQLite.

## Procédure

1. **Vérifier le service.** Exécute `opencode api get /api/info`. Si la connexion échoue, diagnostique le service selon la documentation de dépannage avant de multiplier les requêtes.
2. **Vérifier le contrat.** Les chemins, paramètres et schémas peuvent varier selon la version. Pour une opération inconnue, récupère le schéma de l’instance :

   ```sh
   mkdir -p /tmp/opencode
   opencode api get /openapi.json > /tmp/opencode/openapi.json
   ```

   Cherche ensuite l’opération par chemin, méthode ou `operationId`, et lis ses `parameters` et son `requestBody`. La référence publique est https://opencode.ai/docs/build/api ; le schéma de l’instance prime pour les appels réels.
3. **Choisir la forme d’appel.** `opencode api` accepte un `operationId` ou une méthode HTTP suivie d’un chemin. Utilise de préférence l’`operationId` avec `--param`. Avec une méthode et un chemin, place les paramètres de requête directement dans le chemin ; cela évite l’ignorance observée de `--param` dans ce mode avec certaines versions V2.
4. **Préciser la portée.** Pour les endpoints liés à une location, indique explicitement le répertoire ou le projet lorsque le défaut courant pourrait désigner un autre projet. Exemples : `location[directory]` pour `location` et `projectID` pour les permissions enregistrées.
5. **Exécuter avec le bon niveau de confirmation.** Les `GET` sont en lecture seule. Exécute les mutations explicitement demandées ; avant une mutation large ou destructive qui n’a pas été explicitement demandée, présente les cibles et demande confirmation.
6. **Rendre compte.** Indique ce qui a été lu ou modifié, les projets et identifiants concernés, et le nombre de résultats. Après une mutation, vérifie l’état résultant avec une lecture lorsque l’endpoint le permet. Censure les clés, jetons, en-têtes d’authentification et autres secrets dans la réponse.

## Syntaxe de `opencode api`

```sh
opencode api --help
opencode api get /api/info
opencode api permission.saved.list
opencode api permission.saved.list --param projectID=PROJECT_ID
opencode api get '/api/permission/saved?projectID=PROJECT_ID'
opencode api get '/api/permission/saved?location[directory]=/chemin/absolu'
opencode api post /chemin/de/operation --data '{"cle":"valeur"}'
opencode api operation.id --param cheminParam=value --data '{"cle":"valeur"}'
```

- `--data` envoie le corps JSON ; il est préférable de vérifier `requestBody` dans OpenAPI avant tout appel avec un corps non trivial.
- `--param` transporte les paramètres de chemin ou de requête d’une opération. Pour un paramètre de location de type objet, la forme testée est `location[directory]=/chemin/absolu`.
- Pour substituer un paramètre de chemin manuellement avec `method path`, remplace toi-même `{id}` dans l’URL.

## Recettes courantes

### Projets et service

```sh
opencode api get /api/info
opencode api get /api/project
opencode api get '/api/project?archived=true'
```

### Permissions persistantes (« Allow always »)

Lister celles du projet associé à la location courante :

```sh
opencode api permission.saved.list
```

Lister celles d’un projet précis :

```sh
opencode api permission.saved.list --param projectID=PROJECT_ID
```

Lister toutes les permissions persistantes de tous les projets connus, avec leur chemin canonique et leurs IDs, en passant exclusivement par l’API :

```sh
python3 scripts/list-saved-permissions.py
```

Ajoute `--include-archived` pour inclure les projets archivés. Ce script est relatif au dossier contenant ce `SKILL.md`.

Révoquer une autorisation enregistrée précise :

```sh
opencode api delete /api/permission/saved/SAVED_PERMISSION_ID
```

Cette suppression ne modifie pas les règles présentes dans `opencode.json(c)`. Après plusieurs suppressions, relance la liste pour vérifier le résultat.

### Sessions et configuration

Les endpoints de sessions sont nombreux et certains acceptent des filtres (`project`, `directory`, `limit`, `cursor`, etc.). Consulte toujours `/api/session` dans le schéma OpenAPI avant de choisir les paramètres. Pour relire une configuration effective ou la mettre à jour, recherche les opérations sous `/api/config` dans le schéma local plutôt que de deviner le corps attendu.

## Critère de fin

La tâche est terminée lorsque chaque opération demandée a produit une réponse valide, que les résultats demandés ont été affichés sans omission ni secret exposé, et que chaque mutation demandée a été vérifiée ou qu’une erreur précise de l’API a été signalée.
