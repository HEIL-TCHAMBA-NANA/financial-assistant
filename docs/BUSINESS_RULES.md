# Règles métier
- RM-001: Enregistrer toute entrée
- RM-002: Enregistrer toute sortie
- RM-003: Affecter tout nouveau revenu
- RM-004: Pourcentages totalisent 100 %
- RM-005: Transfert interne hors frais non dépense
- RM-006: Réaffectation traçable
- RM-007: Revenu attendu non disponible
- RM-008: Créance non liquide
- RM-009: Aucune modification silencieuse des règles
- RM-010: Recommandations explicables
- RM-011: Revenus libres suivent politique standard
- RM-012: Fonds affectés respectent destination
- RM-013: Remboursements non nouveaux revenus
- RM-014: Cycle 9–8 configurable
- RM-015: Surplus Usage vers Savings sous réserve besoins immédiats
- RM-016: Surplus Personal Help idem
- RM-017: Retrait hors affectation Savings = dérogation
- RM-018: Sous-enveloppes permises
- RM-019: Aide exceptionnelle évaluée
- RM-020: Politiques personnalisables et versionnées
- RM-021: Historique non rétroactif
- RM-022: Distinguer trésorerie et disponible courant
- RM-023: Help conservé
- RM-024: Tithe réservé jusqu'au versement
- RM-025: Cadeaux ordinaires Usage
- RM-026: Aide aux personnes en difficulté Help
- RM-027: Alternative de répartition possible
- RM-028: Alternative soumise à approbation
- RM-029: Délais de réflexion contextualisés
- RM-030: Urgences essentielles sans délai
- RM-031: Rééquilibrage validé
- RM-032: Apprentissage contextuel
- RM-033: Formation approfondie facultative
- RM-034: Limiter notifications redondantes
- RM-035: Conseils selon données valeurs et connaissances

Les corrections d’audit dans DOMAIN_MODEL et FINANCIAL_ALGORITHMS précisent ces règles. Les déficits sont visibles, jamais effacés artificiellement.

## Décisions du propriétaire du 6 décembre 2026 (V0.2 lot 2, plan `plans/V0.2-LOT2-CYCLE.md`)
- **RM-015 et RM-016 précisées (D-1) :**
  - à la clôture, la totalité des restes positifs de Personal Usage et de Personal Help est proposée vers Savings ;
  - le propriétaire peut conserver une part pour les besoins immédiats ;
  - rien n'est versé sans sa validation ;
  - Help et Tithe ne changent pas.
- **Déficit à la clôture (D-2) :** il est reporté tel quel et reste visible ; la clôture n'est pas bloquée et rien n'est compensé automatiquement.
- **Opération tardive (D-3) :**
  - elle est comptée dans le cycle ouvert et marquée avec son cycle d'origine ;
  - le bilan clôturé reste intact, et un bilan révisé est affiché à côté ;
  - aucun cycle n'est rouvert.
- **RM-017 précisée (D-4) :**
  - toute sortie de Savings ou de ses sous-enveloppes vers l'extérieur de Savings exige une justification tracée ;
  - les mouvements internes à Savings ne sont pas concernés ;
  - une dérogation n'est pas une dette et n'empêche jamais d'enregistrer une dépense réelle.

## Décision du propriétaire du 7 décembre 2026 (V0.2 lot 3)
- **RM-022 précisée (D-5), disponible courant :**
  - disponible courant = Personal Usage + Personal Help + Help, déficits compris ;
  - Savings et ses sous-enveloppes (protégés, INV-038), Tithe (réservée jusqu'au versement) et l'argent non affecté n'en font pas partie ;
  - la trésorerie comptable (somme des portefeuilles) est affichée à part.

## Décisions du propriétaire du 7 décembre 2026 (V0.2.1, recette POR)
- **D-6 (H-1 à H-5 validées)** : les règles d'affectation d'ADR-083 deviennent définitives.
  - Un revenu « fonds affectés » va entièrement à l'enveloppe choisie.
  - Une dépense ou des frais isolés vont à l'enveloppe choisie, Personal Usage par défaut. Les frais d'une dépense vont sur la même enveloppe.
  - Un transfert garde son enveloppe à l'arrivée. Ses frais vont sur l'enveloppe choisie, la même par défaut.
  - Une ouverture ou un ajustement de rapprochement va dans « Non affecté ».
- **D-7 (arrondis, AC-144-01)** : la méthode des plus forts restes est conservée (aucun franc perdu). La compensation cumulative reste **désactivée** par décision.
- **D-8 (transition de cycle)** : un changement du jour de début crée une seule période de transition, plus courte qu'un mois (ADR-084), confirmée.
- **D-9 (limitation L-1)** : l'application se couvre d'un écran neutre dès qu'elle quitte le premier plan.
