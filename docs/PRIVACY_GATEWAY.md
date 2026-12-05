# Privacy Gateway — spécification normative v1.1
Pseudonymisation réversible dans notre infrastructure et minimisation des données. Les données pseudonymisées restent des données potentiellement réidentifiables : aucune garantie d’anonymat. Filtrage obligatoire pour tous les fournisseurs, y compris les appels répétés, résultats d’outils, historique et fragments RAG. Aucun service externe de détection de données personnelles.

| ID | Règle |
|---|---|
| PRIV-001 | Toute requête externe passe par le Privacy Gateway. |
| PRIV-002 | Identifiants directs supprimés ou pseudonymisés. |
| PRIV-003 | Correspondances exclusivement dans notre infrastructure. |
| PRIV-004 | Seuls champs nécessaires et explicitement autorisés transmis. |
| PRIV-005 | SMS financiers bruts interdits. |
| PRIV-006 | Pseudonymes aléatoires, temporaires, propres à une requête ou session courte. |
| PRIV-007 | Correspondances persistantes exceptionnelles, chiffrées et à durée limitée. |
| PRIV-008 | Toute requête non conforme ou ambiguë bloquée. |
| PRIV-009 | Réidentification locale limitée aux références autorisées. |
| PRIV-010 | Aucun accès du fournisseur à PostgreSQL. |
| PRIV-011 | Aucun prompt/réponse brute ni donnée financière dans logs, traces ou erreurs. |
| PRIV-012 | ZDR privilégié et vérifié si disponible; politique fournisseur à valider. |
| PRIV-013 | Aucun basculement automatique vers une API payante. |

## Contrat et transformations
Nom, bénéficiaire, portefeuille, référence : alias opaques non dérivés de l'identifiant réel uniquement si utiles. Téléphone, e-mail, adresse, identifiant stable, PIN, OTP, clés API, SMS bruts : suppression/interdiction; ne jamais pseudonymiser un secret pour l’envoyer. Montants exacts, dates et objectifs : autorisés seulement si indispensables au besoin, après contrôle explicite du contexte; préférer ratios, catégories et dates relatives. Éviter les combinaisons rares identifiantes. Préférences religieuses et autres données sensibles : traitement local par défaut; passages bibliques génériques possibles sans profil individuel. Ne jamais envoyer de document entier ou de texte libre non contrôlé. Les requêtes libres non réductibles à un schéma sûr déclenchent une reformulation ou un traitement local.

Pipeline : (1) identifier intention localement ou via formulaire structuré; (2) extraire données utiles depuis outils autorisés; (3) générer alias avec aléa cryptographique et portée propriétaire/session; (4) construire nouveau JSON selon schéma Pydantic strict, champs supplémentaires refusés; (5) contrôle final des valeurs, champs textuels, tailles, secrets et cumul de divulgation; (6) vérifier opt-in et politique fournisseur, puis transmettre via TLS; (7) valider réponse et alias attendus; (8) réintégrer uniquement en mémoire dans la réponse affichée ou la proposition; (9) supprimer mapping à expiration. Si les règles ne suffisent pas à comprendre un texte, demander une saisie structurée; ne pas envoyer le texte brut à un modèle pour l’assainir.

Mapping en mémoire par défaut; TTL proposé 15 minutes, à valider, et destruction à fin de tâche/session. Aucun alias global stable. Si persistance nécessaire, table isolée avec chiffrement authentifié, clés hors DB, contrôle propriétaire, expiration et purge; pas de mapping dans sauvegardes/export ordinaires. Refuser alias inconnus, expirés, cross-user ou générés par le modèle. Aucune réidentification dans le prochain prompt, logs ou outils externes.

Exemple fictif : une dépense de 8 000 sur un budget de 10 000 devient `{"task":"purchase_assessment","budget_ratio":0.8,"necessity":"discretionary","wallet":"WALLET_X7","language":"fr"}`. L’alias n’est envoyé que si pertinent. Le moteur réintroduit les montants vérifiés après réponse. Un remboursement de créance conserve sa nature comptable; l’IA ne décide pas de son classement.

## Critères de sécurité
Tests de fuite sur texte libre, Unicode, identifiants indirects, OTP, alias imbriqués, erreurs, retries, historique, RAG et sorties d’outils. Mock fournisseur capturant la requête exacte. Tester expiration, isolation, refus d’alias inconnus, absence de secrets dans télémétrie, refus si consentement retiré, quota épuisé et fournisseur non approuvé. Interdire toute sortie réseau directe hors adaptateur autorisé. Aucun appel externe réel nécessaire aux tests unitaires. Les regex sont une défense supplémentaire, pas une preuve d’anonymat.
