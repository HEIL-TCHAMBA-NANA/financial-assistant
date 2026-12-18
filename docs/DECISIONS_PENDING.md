# Décisions métier ouvertes jusqu'à V1.0

Mis à jour le 16 décembre 2026 (Mission 015).
- Résolues : **DM-01** (découpage des versions) et **DM-15** (identifiants Android, ADR-055).
- Validées par le propriétaire le 15 décembre 2026 : **DM-02 à DM-05** (V0.3).
- Validées par le propriétaire le 16 décembre 2026, selon la recommandation : **DM-06, DM-07, DM-10**.
- **DM-11** : 3 mois, confirmé par le propriétaire le 16 décembre 2026. Réglable.
- Validées par le propriétaire le 16 décembre 2026, selon la recommandation : **DM-21** (V0.4-4), puis **DM-08, DM-17, DM-18, DM-19** (V0.5).
- **DM-09** : validée par le propriétaire le 16 décembre 2026 (graphiques sans bibliothèque). Seule **DM-14** reste ouverte, non bloquante.
- Une décision devient **bloquante** au début du lot indiqué. Les tâches qui n'en dépendent pas avancent.
- Aucune règle financière n'est fixée sans ta validation. Une recommandation n'est pas une décision.

## Tableau de synthèse
| Groupe | Id | Question | Recommandation | Lot | Bloquante |
|---|---|---|---|---|---|
| **1 — Maintenance** | DM-13 | Politique des copies de récupération après restauration | **Validée** : politique P-1 (ADR-088) | V0.2.3 | — |
| | DM-14 | Changement de type d'un portefeuille | Non pour l'instant ; réexaminer après observation | Étude MNT-003 | Non bloquante |
| | DM-16 | Lier l'accès à la clé de la base à l'authentification | **Validée** : ADR-081 conservé | V1.0-3 | — |
| **2 — V0.3** | DM-02 | Granularité du budget prévu | Par enveloppe, ventilation par catégorie facultative | V0.3-1 | Début de V0.3-1 |
| | DM-03 | Seuils d'alerte des plafonds | 80 % et 100 %, jamais bloquants, réglables | V0.3-1 | Début de V0.3-1 |
| | DM-04 | Catégories essentielles | Drapeau par catégorie ; liste initiale proposée, modifiable | V0.3-1 | Début de V0.3-1 |
| | DM-05 | Sources autorisées pour le rééquilibrage | Personal Usage, Personal Help, Help, Non affecté ; Savings et Tithe exclues | V0.3-1 | Début de V0.3-1 |
| | DM-09 | Graphiques | Dessin simple maison (`CustomPainter`), sans dépendance | V0.3-3 | Début de V0.3-3 |
| **3 — V0.4** | DM-06 | Emprunt : enveloppes, intérêts, frais | Argent emprunté vers « Non affecté » ; remboursement du principal = baisse de la dette ; intérêts et frais = dépense sur l'enveloppe choisie | V0.4-1 | Début de V0.4-1 |
| | DM-07 | Prêt accordé : enveloppe débitée, créance irrécouvrable | Enveloppe choisie à la saisie (Help par défaut) ; irrécouvrable = passage en perte, sur décision explicite | V0.4-1 | Début de V0.4-1 |
| | DM-10 | Objectif d'épargne | Un objectif = une sous-enveloppe de Savings | V0.4-3 | Début de V0.4-3 |
| | DM-11 | Cible du fonds d'urgence | 3 mois de dépenses essentielles, réglable | V0.4-3 | Début de V0.4-3 |
| | DM-21 | Réserves comptées dans l'autonomie | Disponible courant + Transition + fonds d'urgence | V0.4-4 | Fusion de V0.4-4 |
| **4 — V0.5** | DM-08 | Notifications système Android | Rappels in-app seulement en V0.5 ; notifications réexaminées en V1.0 | V0.5-1 | Début de V0.5-1 |
| | DM-17 | Délais de réflexion avant achat | Seuils de FINANCIAL_METHODOLOGY, réglables, urgence exemptée | V0.5-2 | Début de V0.5-2 |
| | DM-18 | Indicateurs de discipline, score global | Indicateurs séparés, pas de score global | V0.5-3 | Début de V0.5-3 |
| | DM-19 | Effets de la dimension spirituelle | Interrupteur : enveloppe Tithe et rappels de dîme, versets facultatifs | V0.5-3 | Début de V0.5-3 |
| **5 — V1.0** | DM-12 | Navigation finale | 5 onglets UI_UX : Accueil, Activité, Ajouter, Planification, Coach | V1.0-1 | Début de V1.0-1 |
| | DM-20 | Export des données | Export chiffré, par la clé de récupération, plus un CSV en clair sur demande avec avertissement | V1.0-2 | Début de V1.0-2 |

Pour limiter les interruptions, je te présenterai chaque groupe en une seule fois, au moment où il devient bloquant. Le groupe 2 sera le prochain, au début de V0.3.

---

## Groupe 1 — Maintenance

### DM-13 — Copies de récupération après restauration (MNT-004)
- **DÉCIDÉE le 15 décembre 2026** : politique P-1 validée par le propriétaire (ADR-088).
- **Question** : comment consulter et supprimer les anciennes bases conservées après une restauration (`…before-restore-<instant>`) ?
- **Principes déjà fixés par toi** :
  - copies toujours chiffrées ;
  - aucune suppression pendant une restauration ;
  - récupération toujours possible ;
  - liste avec la taille ;
  - confirmation explicite ;
  - aucune suppression automatique fondée sur une durée ;
  - distinction entre copie de récupération et sauvegarde portable.
- **Options** :
  - (a) consultation seule ;
  - (b) consultation et suppression unitaire confirmée ;
  - (c) suppression groupée.
- **Recommandation — politique P-1** :
  1. Réglages → « Copies de récupération » : date, taille, version de schéma. La mention « reste sur ce téléphone, chiffrée par la clé de ce téléphone » les distingue d'une sauvegarde portable.
  2. Suppression **unitaire**, précédée d'une authentification et d'une double confirmation qui rappelle de faire d'abord une sauvegarde portable.
  3. La **copie la plus récente n'est jamais supprimable** depuis l'application.
  4. Aucune suppression automatique, aucune pendant une restauration.
  5. Avant suppression, la copie est ouverte en lecture avec la clé de l'appareil. Si elle est illisible, c'est signalé.
- **Avantages** : on récupère de la place sans perdre de filet de sécurité. **Inconvénients** : quelques écrans de plus.
- **Conséquences comptables** : aucune, la base active n'est pas touchée.
- **Conséquences techniques** : pas de migration ; une suppression de fichier, la seule opération destructive, encadrée par la confirmation.
- **Bloquante** : avant l'implémentation de l'étape 2. La consultation seule (étape 1) peut être livrée sans cette décision.

### DM-14 — Changement de type d'un portefeuille (étude MNT-003)
- **Question** : peut-on passer par exemple d'« Espèces » à « Mobile Money » ?
- **Options** :
  - (a) interdit ;
  - (b) autorisé avec historique, si les règles des deux types sont compatibles ;
  - (c) autorisé sans condition.
- **Avantages et inconvénients** : (b) corrige une erreur de saisie, mais le type détermine des règles (ADR-072 : solde propre de la carte, alerte de solde négatif). Le changer modifie l'interprétation du passé.
- **Recommandation** : (a) pour l'instant. Le contournement existe : archiver, puis recréer. Réexaminer après l'observation.
- **Conséquences comptables** : aucune avec (a).
- **Conséquences techniques** : aucune avec (a). Avec (b), table d'historique et tests de règles.
- **Bloquante** : non.

### DM-16 — Authentification et clé de chiffrement (étude MNT-006)
- **DÉCIDÉE le 16 décembre 2026** : option (a), ADR-081 conservé.
- **Question** : faut-il exiger une authentification pour chaque usage de la clé Keystore qui protège la clé de la base (`setUserAuthenticationRequired`) ?
- **Options** :
  - (a) conserver ADR-081 : clé non liée ;
  - (b) liée avec une fenêtre de validité ;
  - (c) liée à chaque usage.
- **Avantages** de (b) et (c) : résiste mieux à un accès root sur un téléphone déverrouillé.
- **Inconvénients** de (b) et (c) : selon les réglages, la clé est **invalidée** si une empreinte est ajoutée ou le verrouillage retiré. Il faudrait alors restaurer avec la clé de récupération. Risque élevé pour un usage réel ; c'est un mécanisme cryptographique sensible.
- **Recommandation** : (a) jusqu'à V1.0. Étude écrite et tests de faisabilité sur la variante dev uniquement ; décision en V1.0-3.
- **Conséquences comptables** : aucune.
- **Conséquences techniques** : (b) et (c) imposent une migration de clé et des tests matériels.
- **Bloquante** : au début de V1.0-3.

## Groupe 2 — V0.3

### DM-02 — Granularité du budget prévu
- **DÉCIDÉE le 15 décembre 2026** : option (c), par enveloppe avec détail facultatif par catégorie.
- **Question** : sur quoi porte un plan de cycle ?
- **Options** :
  - (a) par enveloppe ;
  - (b) par catégorie ;
  - (c) par enveloppe, avec ventilation facultative par catégorie.
- **Avantages** : (a) reste cohérent avec la méthode (enveloppes) ; (b) est plus fin, mais les catégories sont des métadonnées indépendantes (ADR-050) ; (c) offre les deux.
- **Recommandation** : (c).
- **Conséquences budgétaires** : un plan ne déplace pas d'argent. Il fixe une cible de dépense, et le consommé se calcule à partir des opérations réelles.
- **Conséquences techniques** : tables `cycle_plans` et `cycle_plan_lines` (migration de V0.3-1).

### DM-03 — Seuils d'alerte
- **DÉCIDÉE le 15 décembre 2026** : option (b), 80 % et 100 %, réglables globalement.
- **Question** : quand alerter sur un plafond ?
- **Options** :
  - (a) seuil unique à 100 % ;
  - (b) 80 % et 100 % ;
  - (c) seuils libres par plafond.
- **Recommandation** : (b) par défaut, réglables globalement.
- **Conséquences** : aucune sur la comptabilité ; une alerte ne bloque jamais une opération (INV-042, AC-109-01).

### DM-04 — Catégories essentielles
- **DÉCIDÉE le 15 décembre 2026** : option (a), liste proposée (ADR-089).
- **Question** : comment distinguer l'essentiel, nécessaire pour l'autonomie, les délais de réflexion et l'urgence ?
- **Options** :
  - (a) drapeau sur chaque catégorie ;
  - (b) liste fixe.
- **Recommandation** : (a). Liste initiale proposée, modifiable : alimentation, transport, logement, santé, factures, scolarité.
- **Conséquences** : le dénominateur « dépenses essentielles » d'US-080 et US-087 en dépend ; s'il est inconnu, le résultat est « indéterminé ». Une colonne est ajoutée à `categories`.

### DM-05 — Rééquilibrage
- **DÉCIDÉE le 15 décembre 2026** : option (b), toutes sauf Savings et Tithe.
- **Question** : d'où peut venir l'argent d'un rééquilibrage proposé ?
- **Options** :
  - (a) toutes les enveloppes ;
  - (b) toutes sauf Savings et Tithe ;
  - (c) seulement Non affecté.
- **Recommandation** : (b). Savings est protégée (RM-017) et Tithe est réservée (RM-024). Une sortie de Savings garde la dérogation justifiée existante.
- **Conséquences** : la proposition n'a aucun effet ; l'application est une réaffectation atomique unique (AC-057-01). Pas de nouvelle table, la réaffectation existe.

### DM-09 — Graphiques
- **Question** : comment dessiner les statistiques ?
- **Options** :
  - (a) bibliothèque `fl_chart`, une dépendance à approuver et à scanner ;
  - (b) dessin simple maison (barres, courbes) avec `CustomPainter`.
- **Recommandation** : (b). Pas de nouvelle dépendance ; des tests de rendu sont possibles.
- **Conséquences** : aucune comptable. Avec (b), le rendu est moins riche.
- **Retenu** : (b), recommandation appliquée en V0.3-3 (ADR-092) ; **validée par le propriétaire le 16 décembre 2026**.

## Groupe 3 — V0.4

### DM-06 — Emprunt (dette)
- **Questions** :
  - où va l'argent emprunté ?
  - comment comptabiliser le remboursement ?
- **Règles déjà fixées** :
  - un emprunt n'est jamais un revenu ;
  - le remboursement n'est pas entièrement une dépense ordinaire ;
  - intérêts et frais distincts du principal.
- **Options** pour l'enveloppe à l'arrivée :
  - (a) « Non affecté », à réaffecter ;
  - (b) enveloppe choisie.
- **Recommandation** :
  - (a), avec possibilité de choisir l'enveloppe à la saisie ;
  - remboursement = principal (baisse du compte DEBT, prélevé sur l'enveloppe choisie, Personal Usage par défaut) + intérêts et frais (dépense FEES ou une catégorie dédiée, même enveloppe par défaut).
- **Conséquences comptables** :
  - emprunt : actif WALLET contre passif DEBT ;
  - remboursement : DEBT et charges contre WALLET.
- **Conséquences techniques** : fonction de compte DEBT, ADR dédié, migration.

### DM-07 — Prêt accordé (créance)
- **Questions** :
  - quelle enveloppe paie le prêt ?
  - que faire d'une créance non remboursée ?
- **Options** pour l'enveloppe :
  - (a) choisie à la saisie ;
  - (b) Help imposée.
- **Recommandation** :
  - (a), Help par défaut ; remboursement reçu = retour à l'enveloppe d'origine, pas un revenu (INV-022) ;
  - irrécouvrable : passage en perte **seulement sur décision explicite**, jamais automatiquement.
- **Conséquences comptables** : RECEIVABLE contre WALLET ; la créance est exclue de la trésorerie et du disponible (INV-011).
- **Conséquences techniques** : fonction RECEIVABLE, contreparties fictives dans les tests.

### DM-10 — Objectifs d'épargne
- **Question** : comment réserver des fonds pour un objectif ?
- **Options** :
  - (a) un objectif = une sous-enveloppe de Savings ;
  - (b) réservations multiples dans une même sous-enveloppe.
- **Recommandation** : (a). Pas de double comptage (INV-043), et cela réutilise RM-018.
- **Conséquences** : la progression = position de la sous-enveloppe / cible. Clôturer l'objectif ne crée aucune dépense fictive (AC-068-01).

### DM-11 — Fonds d'urgence
- **Question** : quelle cible ?
- **Options** : (a) 3 mois ; (b) 6 mois ; (c) montant libre.
- **Recommandation** : (a) par défaut (AC-080-01), réglable. Si les dépenses essentielles sont inconnues, la cible est « indéterminée ».
- **Conséquences** : objectif lié à la sous-enveloppe « Urgence » existante.

### DM-21 — Réserves mobilisables (autonomie)
- **Question** : quel argent compter pour savoir combien de temps tenir sans revenu ? FINANCIAL_ALGORITHMS §5 exclut les « réserves protégées non mobilisables » sans les nommer.
- **Options** : (a) disponible courant + Transition + fonds d'urgence ; (b) disponible courant seul ; (c) toute la trésorerie sauf la dîme.
- **Recommandation** : (a). Transition et Urgence existent pour cela ; les autres objectifs et le reste de Savings restent protégés (INV-038).
- **Conséquences** : change le nombre de mois affiché et les scénarios ; aucune donnée enregistrée n'en dépend.

## Groupe 4 — V0.5

### DM-08 — Notifications système
- **Question** : faut-il ajouter des notifications Android ?
- **Options** :
  - (a) in-app seulement ;
  - (b) notifications avec une bibliothèque locale et la permission POST_NOTIFICATIONS.
- **Avantages** : (b) fournit des rappels même application fermée. **Inconvénients** : dépendance, permission, risque d'exposer des informations.
- **Recommandation** : (a) en V0.5 ; réexaminer en V1.0. Avec (b), aucun montant sur l'écran verrouillé.
- **Conséquences** : aucune comptable.

### DM-17 — Délais de réflexion
- **Question** : quels délais avant un achat non essentiel ?
- **Recommandation** : les seuils de FINANCIAL_METHODOLOGY, réglables ; urgence essentielle exemptée (RM-030) ; aucun blocage.
  - moins de 1 000 : aucun délai ;
  - 1 000 à 5 000 : 12 h ;
  - 5 001 à 15 000 : 24 h ;
  - plus de 15 000 : 72 h.
- **Conséquences** : une intention d'achat n'a aucun effet comptable (INV-023).

### DM-18 — Indicateurs de discipline
- **Question** : quels indicateurs, et un score global ou non ?
- **Recommandation** :
  - indicateurs séparés : régularité de saisie, rapprochements faits, plafonds respectés, Savings préservée, objectifs alimentés ;
  - **pas de score global** (AC-103-01) ;
  - chaque indicateur expliqué (INV-044) ;
  - aucune pénalité pour une urgence.
- **Conséquences** : aucune sur les soldes (INV-041).

### DM-19 — Dimension spirituelle
- **Question** : que change l'interrupteur ?
- **Recommandation** :
  - activée par défaut, puisque c'est la méthode actuelle ;
  - désactivée : la dîme n'apparaît plus dans les rappels et les bilans, et les versets sont masqués ;
  - **la politique de répartition ne change pas** : modifier la part de Tithe reste une nouvelle version de politique, faite par toi.
- **Conséquences** : aucune comptable.

## Groupe 5 — V1.0

### DM-12 — Navigation
- **Décision** : recommandation validée par le propriétaire le 16 décembre 2026.
- **Options** :
  - (a) 5 onglets UI_UX ;
  - (b) onglets actuels complétés.
- **Recommandation** : (a). Les écrans actuels sont regroupés : Portefeuilles et Enveloppes vont dans Accueil et Planification ; Opérations devient Activité.

### DM-20 — Export (US-120)
- **Décision** : recommandation validée par le propriétaire le 16 décembre 2026.
- **Options** :
  - (a) chiffré seulement ;
  - (b) CSV en clair avec avertissement ;
  - (c) les deux.
- **Recommandation** : (c). L'export chiffré par défaut, le CSV seulement sur demande explicite, avec un avertissement de confidentialité et l'enregistrement par le sélecteur Android.
- **Conséquences** : (b) et (c) produisent un fichier lisible hors de l'application : c'est un risque de confidentialité accepté seulement à ta demande.
