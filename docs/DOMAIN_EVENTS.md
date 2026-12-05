# Événements post-commit
IncomeReceived, IncomeAllocated, ExpenseRecorded, TransferCompleted, TransactionReversed, EnvelopeFunded, EnvelopeDepleted, FundsReallocated, BudgetExceeded, BudgetCycleStarted, BudgetCycleClosed, GoalFunded, GoalAchieved, SavingsWithdrawn, BudgetOverrideRecorded, DebtCreated, DebtRepaid, ReceivableCreated, ReceivableRepaid, PurchaseIntentCreated, CoolingOffPeriodCompleted, BalanceDiscrepancyDetected, FinancialReviewCompleted, ExpectedIncomeOverdue, DisciplineLevelChanged

Champs : eventId, eventType, aggregateId, userId, occurredAt, correlationId, version, payload minimal. Ne créer un événement que si consommateur identifié. Les effets non critiques ne compromettent pas les écritures.
