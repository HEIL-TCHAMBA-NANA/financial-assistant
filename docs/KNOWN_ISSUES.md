# Problèmes et limitations connus

Référence de suivi pendant l'utilisation réelle (à partir de la version 0.2.1+2). La classification P0 à P4 et le traitement sont décrits dans `MAINTENANCE.md`.

Une **limitation** n'est pas un bug : certaines résultent de décisions métier ou d'architecture et sont voulues. Aucune de ces entrées n'est en cours de correction. Les évolutions retenues sont inscrites au backlog de maintenance (`BACKLOG.md`, MNT-001 à MNT-006) ; aucune implémentation n'est autorisée pour le moment. L'interdiction de suppression physique (KI-004) et la condition de solde nul pour l'archivage (KI-003) sont **maintenues** par décision du propriétaire (15 décembre 2026).

| Id | Constat | Nature | Priorité | Origine | Contournement |
|---|---|---|---|---|---|
| KI-001 | Un portefeuille ne peut pas être renommé | Limitation fonctionnelle | P4 | Non prévu en V0.1 (US-023 à 031) | **Corrigé en 0.2.2 (MNT-002)**, en production |
| KI-002 | Le type d'un portefeuille ne peut pas être modifié | Limitation, en partie voulue | P4 | Le type détermine les règles du portefeuille (ADR-072) | Archiver, puis recréer |
| KI-003 | Archivage possible seulement avec un solde nul | Décision | — | Un portefeuille archivé ne doit pas contenir d'argent (comptabilité en partie double) | Transférer le solde, ou corriger l'ouverture, puis archiver |
| KI-004 | Aucune suppression physique de portefeuille | Décision | — | Historique immuable (CLAUDE.md, ADR-067) : supprimer un portefeuille détruirait son historique financier | Archiver ; « Portefeuilles archivés » permet de le réactiver |
| KI-005 | Le bandeau « Version de test — données fictives uniquement » reste affiché en production | Écart d'interface | P3 | Bandeau ajouté pour la période de test, non retiré à la mise en service | **Corrigé en 0.2.2 (MNT-001)**, en production |
| KI-006 | Les anciennes bases conservées après une restauration s'accumulent sur le téléphone | Limitation | P4 | Choix de sécurité : jamais de suppression automatique (V0.2.1_DELIVERY §20) | **Corrigé en 0.2.3 (MNT-004)** : consultation et suppression unitaire, actif après installation |
| KI-007 | Pas de rappel automatique de sauvegarde | Limitation | P4 | Hors périmètre de la POR | **Corrigé en 0.2.2 (MNT-005)** : bandeau sur l'accueil après 7 jours, en production |
| KI-008 | Montants en FCFA uniquement, une seule personne | Limitation de périmètre | — | Périmètre de la POR | — |
| KI-009 | L'annulation d'une opération d'un cycle passé compte dans le cycle en cours | Décision | — | La contre-passation est datée du jour de l'annulation (ADR-067) | — |
| KI-010 | Compensation cumulative des arrondis désactivée | Décision D-7 | — | Les arrondis se font au plus fort reste, sans perte d'un franc | — |
| KI-011 | La clé de chiffrement de la base n'est pas liée à l'authentification (accès root sur téléphone déverrouillé) | Risque résiduel accepté | — | ADR-081 : éviter l'invalidation de la clé à l'ajout d'une empreinte | DM-16 : choix confirmé le 16 décembre 2026 |
| KI-012 | Une copie de récupération ne peut pas être restaurée depuis l'application | Limitation | P4 | Seules les sauvegardes portables sont restaurables (ADR-085, ADR-088) | Utiliser une sauvegarde portable ; la copie reste conservée |
| KI-013 | Les rappels n'apparaissent que dans l'application | Décision DM-08 | — | Aucune notification Android | Ouvrir l'application |
| KI-014 | Les cycles en retard se clôturent un par un, dans l'ordre | Décision | — | Chaque clôture est une décision du propriétaire (ADR-084) | Clôturer chaque cycle à son terme |
| KI-015 | Seule Savings peut avoir des sous-enveloppes | Limitation de périmètre | P4 | US-046 réalisée pour Savings seulement (RM-018) | Catégories et budget par catégorie |

## Règle permanente
Toute évolution future de KI-001 à KI-004 doit préserver l'historique financier : renommer ou « supprimer » un portefeuille ne doit jamais effacer ses écritures. Une suppression, si elle est un jour décidée, ne pourra être qu'un masquage.

## Signalements de la phase d'observation
Format d'une entrée :

| Id | Date | Priorité | Écran et action | Attendu | Constaté | Statut |
|---|---|---|---|---|---|---|

Ne pas inscrire de montants ou de noms réels : décrire le problème avec des valeurs fictives.

*(Aucun signalement à ce jour.)*
