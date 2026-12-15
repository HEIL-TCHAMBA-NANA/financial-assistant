# Domaine
Contextes logiques : Identity & Preferences, Accounting, Budget, Planning, Discipline, Intelligence, Knowledge, Wealth (futur). Pas de microservices. Agrégats : JournalEntry/Posting, Wallet, AllocationPolicy/Rule, BudgetCycle/Closure, Envelope, FinancialGoal, Debt, Receivable, PurchaseIntent, KnowledgeSource. Value objects : Money, Currency, Percentage, DateRange, BudgetPeriod, Priority, ProtectionLevel, TransactionReference, IdempotencyKey, Recurrence.
Wallet = emplacement réel (une enveloppe physique peut être un wallet); Envelope = destination. BudgetPosition = projection par wallet/envelope, jamais solde indépendant. Utiliser une position non affectée par wallet. Somme des positions signées = solde liquide du wallet. Déficits budgétaires explicites; ne pas assimiler à dette. Si un wallet cash négatif, signaler rapprochement sans inventer de revenu. Transfert : préciser les positions sources et conserver leurs destinations; frais imputés séparément. Parent Savings = somme des enfants + position propre, sans doublon.
JournalEntry possède au moins deux Posting. Transaction validée immuable. États DRAFT, PENDING_CONFIRMATION, POSTED, REJECTED, CANCELLED, REVERSED; REVERSED via écriture compensatrice liée, pas suppression. Une réaffectation peut être purement budgétaire sans journal comptable. Dates occurredAt, recordedAt, postedAt, reversedAt; cycle local Africa/Douala par défaut configurable. Corrections tardives : conserver bilan original, version révisée et compensation des reports. **Résolu par D-3 (7 décembre 2026, ADR-084)** : une opération tardive compte dans le cycle ouvert, marquée avec son cycle d'origine ; le bilan figé reste intact, un bilan révisé est affiché ; aucun cycle n'est rouvert.
## Invariants
- INV-001: Débits = crédits
- INV-002: Devise obligatoire
- INV-003: Précision entière XAF
- INV-004: Soldes dérivés des écritures
- INV-005: Transfert non revenu
- INV-006: Transfert non dépense hors frais
- INV-007: Prévision sans impact réel
- INV-008: Réaffectation sans changement de trésorerie
- INV-009: Pas de suppression silencieuse
- INV-010: Idempotence
- INV-011: Créance non liquide
- INV-012: Pourcentages = 100 %
- INV-013: Pas de double comptage parent/enfant
- INV-014: Atomicité comptable et budgétaire
- INV-015: IA ne contourne pas règles
- INV-016: Money immuable
- INV-017: Conservation exacte du montant réparti
- INV-018: Hiérarchie sans cycle
- INV-019: Politique non rétroactive
- INV-020: Cycles sans chevauchement
- INV-021: Clôture sans effet trésorerie
- INV-022: Remboursement créance non revenu
- INV-023: Intention sans effet trésorerie
- INV-024: Proposition IA sans effet avant confirmation
- INV-025: Archivage conserve historique
- INV-026: Correction traçable
- INV-027: Contribution ne crée pas actif
- INV-028: Sync sans doublon
- INV-029: Isolation utilisateurs
- INV-030: Dérogation non dette
- INV-031: Contrepassation exacte
- INV-032: Clôture idempotente
- INV-033: Frais séparés
- INV-034: Dépense réelle non dissimulée
- INV-035: Données insuffisantes signalées
- INV-036: Événement uniquement après succès
- INV-037: Alternative conserve montant
- INV-038: Réserves protégées non disponibles automatiquement
- INV-039: Prévisions distinctes du réel
- INV-040: Ajustement justifié
- INV-041: Score sans effet soldes
- INV-042: Dépense réelle comptabilisable hors budget
- INV-043: Objectif sans double comptage
- INV-044: Niveau de discipline explicable
- INV-045: Notification sans effet intégrité

## Décisions revue du 5 décembre 2026
- Comptes génériques `Income` et `Expenses`; catégories = métadonnées indépendantes des comptes et enveloppes; compte distinct `ReconciliationAdjustment` pour les ajustements (ADR-050).
- Dépense réelle toujours enregistrable même si le solde devient négatif; portefeuille d'espèces négatif = alerte + demande de rapprochement, jamais de correction automatique (ADR-051).
- Montant ≤ 10^15 unités minimales en valeur absolue, aucun flottant, dépassement = erreur explicite (ADR-052).


## Décisions du 6 décembre 2026
- Familles comptables (ASSET, LIABILITY, EQUITY, INCOME, EXPENSE) distinctes des fonctions de compte ; FEES appartient à la famille EXPENSE ; ajustements de rapprochement séparés en gain et perte (ADR-064).
- Money borné (montants, lignes, soldes opérationnels de portefeuilles et d'enveloppes) ; MoneyAggregate exact et non borné pour les agrégats (ADR-063 révisé).
- Contre-passation : REVERSED seulement si la contre-écriture est POSTED ; l'original reste compté dans les soldes (ADR-067). INV-031 vérifié par trigger et par tests.
- Alerte de solde négatif aussi pour Mobile Money et cartes prépayées (ADR-051).
