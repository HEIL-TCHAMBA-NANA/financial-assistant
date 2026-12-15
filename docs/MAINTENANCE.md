# Maintenance pendant l'utilisation réelle

En vigueur depuis le 15 décembre 2026 : l'application de production du propriétaire contient des données financières réelles.

## 1. Protection des données de production (impératif)
- Ne jamais accéder directement à la base de production : pas de lecture par adb, pas de copie de la base.
- Ne pas lire l'écran de l'application de production : pas de capture ni de dump d'interface.
- Ne jamais demander, lire, ni stocker :
  - la clé de récupération ;
  - les secrets de signature (mots de passe du keystore).
- Ne jamais utiliser de données réelles dans les tests, les captures, la documentation, les commits ou les journaux.
- Aucune transmission de données à un service externe.
- Ne jamais désinstaller, réinitialiser, rétrograder ni modifier l'application de production (`com.cloudnana.financialassistant`) sans autorisation explicite du propriétaire, donnée pour cette opération précise.
- Séparation stricte :
  - le développement et les tests utilisent la variante **dev** (`com.cloudnana.financialassistant.dev`), un émulateur ou un second téléphone, avec des données fictives ;
  - la production n'est touchée que par l'installation d'une version signée, selon `RELEASE_PROCEDURE.md`.
- Toute mise à jour doit préserver intégralement les données et l'historique financier : migrations non destructives uniquement.
- Toute opération destructive exige l'autorisation explicite du propriétaire.

Le fichier `.fabackup` du propriétaire est chiffré, mais il reste une donnée personnelle. Il ne sert qu'à ses restaurations : jamais aux tests de développement.

## 2. Classification des problèmes
| Priorité | Définition | Exemples | Réaction |
|---|---|---|---|
| **P0** | Perte de données, erreur comptable grave ou faille de sécurité critique | Solde faux après une opération, écart entre enveloppes et portefeuilles, sauvegarde illisible, clé exposée | Arrêter la saisie, faire une sauvegarde. Correctif V0.2.x prioritaire, après diagnostic sur données fictives |
| **P1** | Fonctionnalité essentielle inutilisable | Impossible d'enregistrer une dépense, de déverrouiller, de sauvegarder | Correctif V0.2.x dès que possible |
| **P2** | Problème fonctionnel non bloquant | Filtre de l'historique incorrect, bilan mal affiché | Regroupé dans la prochaine V0.2.x |
| **P3** | Problème ergonomique | Libellé trompeur, bandeau inutile (KI-005) | Regroupé, selon l'effort |
| **P4** | Amélioration ou nouvelle fonctionnalité | Renommer un portefeuille (KI-001) | Backlog ; à prioriser après la phase d'observation |

Une limitation documentée (`KNOWN_ISSUES.md`) n'est pas reclassée en bug sans décision du propriétaire.

## 3. Traitement d'un signalement
1. Le propriétaire décrit :
   - l'écran ;
   - l'action ;
   - le résultat attendu et le résultat obtenu.

   Il utilise des montants fictifs ou arrondis, et jamais la clé de récupération.
2. Inscription dans `KNOWN_ISSUES.md` (section « Signalements »), avec sa priorité.
3. Reproduction sur la variante dev avec des données fictives, puis test automatisé qui échoue.
4. Correction sur une branche, revue, CI verte.
5. Livraison selon `RELEASE_PROCEDURE.md` : version 0.2.x, après validation du propriétaire.
6. Mise à jour de `KNOWN_ISSUES.md`, `PROGRESS.md` et `CHANGELOG.md`.

Une **correction de données réelles**, par exemple une opération mal saisie, se fait par le propriétaire dans l'application : correction, annulation ou rapprochement. Jamais par modification directe de la base.

## 4. Entretien courant
| Fréquence | Action | Par |
|---|---|---|
| Chaque semaine | Sauvegarde copiée hors du téléphone | Propriétaire |
| Chaque fin de cycle (le 8) | Rapprochement de chaque portefeuille, puis clôture du cycle | Propriétaire |
| Chaque mois | Vérifier que la clé papier est lisible et en place, dans ses deux lieux | Propriétaire |
| **2 janvier 2027** (échéance le 6) | Réévaluer les trois exceptions de sécurité de compilation (MNT-007). Correction des dépendances privilégiée ; **aucun renouvellement automatique** : une prolongation exige une décision explicite du propriétaire. Sans décision, la CI échoue le 6 janvier | Claude, puis propriétaire |
| Avant chaque version | Vérifier l'empreinte de signature (`RELEASE_PROCEDURE.md` §2) | Claude |
| Chaque trimestre | Restauration d'essai de la dernière sauvegarde sur un second téléphone à soi, puis effacement de cette copie | Propriétaire seul |

## 5. Phase d'observation
- Période **validée par le propriétaire** : de la mise en service (15 décembre 2026) au **8 février 2027**, fin du premier cycle complet.
- Objectif : mesurer les vrais besoins avant toute nouvelle fonctionnalité.
- Mission 014 (15 décembre 2026) : l'observation **ne bloque plus le développement**. Elle se poursuit en parallèle, et ses retours orientent les priorités. Le développement reste isolé de la production (§1) ; le plan jusqu'à V1.0 attend validation (`plans/V1.0-GLOBAL-PLAN.md`).
- En fin de période : bilan des signalements, puis priorisation par le propriétaire.
