# Algorithmes
1. Allocation : points de base total 10000; floor(amount*bps/10000), distribuer unités restantes selon reste décroissant puis ordre stable. Exemple 537 -> 215/161/54/54/53. Utiliser arithmétique exacte et vérifier débordements. Compensation cumulative des arrondis proposée (ADR-031), expérimentation obligatoire avant adoption; ne pas prétendre qu'elle est résolue. Politique versionnée.
2. Trésorerie = somme des wallets liquides par devise; aucune créance ni prévision. Carte liée sans solde propre exclue.
3. Patrimoine financier = trésorerie + créances estimées récupérables - dettes; signaler incertitude.
4. Taux d'affectation = affectations issues de revenus / revenus encaissés. Taux net Savings = (entrées externes dans Savings - sorties externes)/revenus encaissés, hors mouvements internes; indiquer si report d'argent ancien. Épargne économique distincte = revenus moins dépenses selon période. Dénominateur zéro : indéterminé.
5. Autonomie = réserves mobilisables / dépenses essentielles mensuelles; si dépenses inconnues ou zéro, indéterminé. Exclure réserves protégées non mobilisables.
6. Fonds transition = dépenses essentielles * mois sans revenu; contribution = max(0, ceil((cible - réserve)/revenus restants)); si aucun revenu restant et déficit, alerte plutôt que division. Scénarios reprise normale, tardive, arrêt.
7. Objectif = fonds réservés / cible positive; échéance selon contributions futures incertaines. Aucun objectif sans cible ne produit un pourcentage.
Coach : indicateurs séparés (suivi, rapprochement, engagements, achats, progression); éducation séparée. Score global facultatif différé. Niveau adaptatif basé sur preuves répétées; aucune pénalité pour urgence essentielle. Intentions d'achat sans effet comptable. Évaluation : AFFORDABLE, CAUTION, DEFER, NOT_RECOMMENDED, INSUFFICIENT_DATA.

## Précision (ADR-052, 5 décembre 2026)
Montants entiers ≤ 10^15 en valeur absolue; produits et sommes intermédiaires calculés avec contrôle de dépassement (BigInt si nécessaire) puis revérifiés contre la borne. Aucun float/double. L'algorithme d'allocation calcule floor(amount × bps / 10000) en BigInt.


## Décisions du 6 décembre 2026 (V0.1)
- Solde d'un compte = somme des lignes des écritures POSTED et REVERSED, dans le sens normal de sa famille ; calcul exact par paquets SQLite de 9 000 lignes puis BigInt (ADR-069).
- Agrégats et totaux : `MoneyAggregate`, sans borne. Soldes de portefeuilles : bornés à ±10^15, toute écriture qui en sortirait est refusée (ADR-063).
- Compensation cumulative des arrondis (ADR-031) : non implémentée ; tâche US-144 à spécifier et tester (au plus tard V0.2).
