# Guide d'utilisation — Financial Assistant 1.0.0

Ce guide décrit la version 1.0.0. La version installée sur ton téléphone peut être plus ancienne : les nouveautés portent leur numéro de version entre parenthèses. **Tous les montants et noms cités sont fictifs.**

L'application fonctionne sans Internet. Tes données restent sur le téléphone, dans une base chiffrée.

## 1. Les deux notions à bien distinguer

| Notion | Ce que c'est | Exemple fictif |
|---|---|---|
| **Portefeuille** | Un endroit **réel** où se trouve ton argent | Caisse (espèces) 20 000 FCFA ; Mobile Money 35 000 FCFA |
| **Enveloppe** | **À quoi** cet argent est destiné | Savings 22 000 ; Personal Usage 16 500 ; Help 5 500… |

- La somme des portefeuilles est ta **trésorerie** : 55 000 FCFA dans l'exemple.
- La même somme est répartie entre les enveloppes, plus éventuellement « **Non affecté** ». Les deux totaux sont toujours égaux.
- Un transfert entre portefeuilles ne change pas les enveloppes. Une réaffectation entre enveloppes ne déplace pas d'argent entre portefeuilles.

Les cinq enveloppes et leur part par défaut :
- **Savings** 40 % : épargne protégée ;
- **Personal Usage** 30 % : dépenses courantes ;
- **Personal Help** 10 % : aide aux proches ;
- **Help** 10 % : aide aux personnes en difficulté ;
- **Tithe** 10 % : dîme, réservée jusqu'au versement.

Le **disponible courant** affiché sur l'accueil = Personal Usage + Personal Help + Help. Savings, Tithe et le non-affecté n'en font pas partie.

## 2. Premier lancement : la clé de récupération

1. Ouvre l'application et authentifie-toi (empreinte ou code du téléphone).
2. Va dans **Réglages → Clé de récupération**, puis crée-la.
3. Elle s'affiche en 11 groupes de 5 caractères, par exemple `ABCDE-FGH12-…` (exemple fictif).
4. **Recopie-la sur papier, en deux exemplaires**, rangés dans deux endroits différents : par exemple un à la maison, un chez une personne de confiance.
5. Confirme-la en ressaisissant les deux groupes demandés. Le statut devient « Notée et confirmée ».

Règles :
- ne la photographie pas ;
- ne l'enregistre dans aucun service en ligne ;
- ne la communique à personne, y compris à un assistant IA.

Cette clé est **la seule** façon de relire une sauvegarde sur un autre téléphone ou après une réinstallation.

Toujours dans Réglages, choisis le **délai de verrouillage en arrière-plan** : 0, 30 s, 1, 2 ou 5 min.

## 3. Créer les portefeuilles

1. Sur l'accueil, sous la liste des portefeuilles, appuie sur **Nouveau portefeuille**.
2. Donne un nom (par exemple « Caisse ») et choisis le type : Espèces, Mobile Money, Carte prépayée, Compte bancaire ou Autre.
3. Valide avec **Créer le portefeuille**.

**Attention : le nom et le type ne peuvent plus être modifiés ensuite** (voir `KNOWN_ISSUES.md`). Choisis-les avec soin.

## 4. Enregistrer le solde d'ouverture

1. Ouvre le portefeuille, puis le menu **⋮ → Saisir le solde d'ouverture**.
2. Saisis ce que contient réellement le portefeuille aujourd'hui (exemple fictif : 20 000).

**Un solde d'ouverture n'est pas un nouveau revenu.**
- Il va entièrement dans « **Non affecté** ».
- Il ne déclenche **ni** répartition automatique, **ni** dîme.
- Il ne compte pas dans les revenus du cycle.

En cas d'erreur : menu **⋮ → Corriger le solde d'ouverture**. L'ancienne valeur est neutralisée et reste visible dans l'historique.

## 5. Initialiser les enveloppes

Après les ouvertures, tout ton argent est dans « Non affecté ». Décide toi-même comment le ranger :
1. ouvre **Planification → Enveloppes**, puis **Réaffecter** ;
2. choisis le portefeuille, la source (« Non affecté »), la destination (par exemple Savings) et le montant ;
3. recommence jusqu'à ce que « Non affecté » soit à 0, ou laisse une part non affectée si tu préfères.

Exemple fictif : sur 20 000 de Caisse, 8 000 vers Savings, 8 000 vers Personal Usage, 4 000 vers Help.

Pour modifier les pourcentages de la répartition : **Planification → Enveloppes → Politique de répartition → Créer une nouvelle version**. Le total doit faire 100 %. Les répartitions passées ne changent pas.

## 6. Revenus et dépenses

**Revenu** : onglet **Ajouter → Revenu**. Choisis le portefeuille et le montant, puis le mode :
- **Répartition standard** : le revenu est réparti automatiquement selon la politique. Exemple fictif : un revenu de 10 000 donne Savings 4 000, Personal Usage 3 000, Personal Help 1 000, Help 1 000, Tithe 1 000. Les arrondis se font au franc près, sans perte.
- **Fonds affectés** : tout le montant va dans l'enveloppe choisie, par exemple un don reçu pour une aide précise.

**Dépense** : onglet **Ajouter → Dépense**. Le portefeuille de ta dernière opération est proposé ; change-le si besoin.
- Choisis le portefeuille, le montant, l'enveloppe (Personal Usage par défaut) et, si tu veux, une catégorie et une note.
- Les frais éventuels vont sur la même enveloppe.
- Une dépense prise sur Savings demande une **justification** (une dérogation). La dépense est toujours enregistrée : la justification sert seulement de trace.

Tu peux renseigner la **date réelle** de l'opération si elle est antérieure à la saisie.

## 7. Transferts et frais

Depuis un portefeuille : **Transfert / frais**.
- **Transfert** : déplace de l'argent d'un portefeuille à un autre, par exemple un retrait Mobile Money vers la Caisse. Les enveloppes suivent l'argent.
- Frais : soit « payés en plus par la source », soit « retenus sur le montant reçu ». Ils sont imputés à l'enveloppe choisie.
- **Frais isolés** : des frais sans transfert, par exemple des frais de tenue de compte.

Un aperçu indique les « Frais à enregistrer » avant la validation.

## 8. Remboursements

Ouvre la dépense d'origine dans l'historique, puis **Rembourser**.
- Un remboursement n'est **pas** un revenu : il ne déclenche ni répartition ni dîme. Il revient dans l'enveloppe de la dépense.
- Il peut être partiel ou en plusieurs fois, sans jamais dépasser le reste remboursable.

**Frais remboursés** (V1.0) : ouvre le transfert, la dépense ou les frais d'origine, puis **Rembourser les frais**.
- L'argent revient dans l'enveloppe qui avait payé les frais. Ce n'est pas un revenu.
- Les intérêts et frais d'une dette ou d'un prêt ne sont pas concernés.

## 9. Corrections et annulations

Rien n'est jamais effacé. Ouvre l'opération dans l'historique :
- **Modifier catégorie / note** : sans effet sur les montants, le changement est tracé ;
- **Corriger** : pour un montant, une date ou un portefeuille. L'ancienne opération est neutralisée et la nouvelle la remplace, les deux restent liées ;
- **Annuler** : une contre-passation neutralise l'effet de l'opération. Elle est datée du jour de l'annulation.

Une opération déjà remboursée (montant ou frais) doit d'abord voir ses remboursements annulés.

**Historique des modifications** (V1.0) : Réglages → **Historique des modifications** réunit les corrections, annulations, ajustements, dérogations, changements de catégorie ou de note et changements de portefeuille. Touche une ligne pour ouvrir le détail.

## 10. Rapprochement

Régulièrement, compare l'application à la réalité : portefeuille → **Rapprocher**.
1. Compte ce que contient réellement le portefeuille (espèces, solde Mobile Money…).
2. Saisis le **solde réel**.
3. Si l'écart n'est pas nul, choisis un motif et **Ajuster**. L'ajustement va dans « Non affecté », à réaffecter toi-même.

Si les soldes concordent, aucun ajustement n'est fait.

## 11. Le cycle financier (du 9 au 8)

- Un cycle va du 9 d'un mois au 8 du mois suivant. Le jour de début se règle de 1 à 28 dans l'écran **Cycle** ; un changement ne s'applique qu'au cycle suivant, jamais au passé.
- L'écran Cycle, accessible depuis l'accueil ou **Planification**, montre pour chaque enveloppe le début, les entrées, les sorties et le reste, ainsi que les déficits et le rappel « **Dîme à verser** ».

**Budget du cycle** (à partir de la V0.3) : depuis l'accueil, touche la ligne **Budget du cycle**.
- Touche une enveloppe pour prévoir un montant, et un plafond si tu veux une alerte. Tu peux ensuite détailler par catégorie.
- Un budget ne déplace pas d'argent et ne bloque aucune dépense.
- Alertes à 80 % et 100 % du plafond, réglables avec la cloche en haut de l'écran.
- L'onglet **Suivant** prépare le prochain cycle ; **Reprendre le dernier budget** recopie le précédent.

**Enveloppe en déficit** (V0.3) : dans **Planification → Enveloppes**, touche l'alerte rouge. L'application propose d'où prendre l'argent et montre les conséquences. Rien n'est déplacé sans ton accord ; Savings et la dîme ne sont jamais utilisées.

**Revenu exceptionnel** (V0.3) : ouvre le revenu dans l'historique, puis **Répartir autrement**. C'est possible une seule fois par revenu. Baisser Savings demande une justification. Si tu corriges ensuite le montant du revenu, il repart avec ta répartition habituelle.

**Revenus attendus et estimation** (V0.3) : dans **Cycle**, touche **Revenus et prévisions**.
- Ajoute d'abord tes sources (salaire, cours…). Pour une source saisonnière, choisis le premier et le dernier mois.
- Ajoute ensuite un revenu attendu. Il n'est **pas** compté dans ton argent.
- Quand l'argent arrive, enregistre le revenu normalement, puis reviens toucher **Reçu** sur l'attente.
- L'estimation de fin de cycle demande un budget de cycle. Elle montre deux montants : sans les revenus attendus, et si tous arrivent.

**Statistiques** (V0.3) : dans **Cycle**, touche **Statistiques**. Tu y vois le rapport d'un cycle, tes dépenses par catégorie, tes revenus par cycle, et tu peux comparer deux cycles. Les chiffres du cycle en cours sont provisoires.

**Dettes et prêts** (V0.4) : sur l'accueil, carte **Dettes et prêts**.
- Argent emprunté : il entre dans ton portefeuille, en « Non affecté ». Ce n'est pas un revenu, donc ni répartition ni dîme.
- Argent prêté : il sort de Help, sauf si tu choisis une autre enveloppe. Le remboursement y retourne.
- Intérêts et frais se saisissent à part : eux seuls comptent comme une dépense.
- Une dette qui existait avant l'application s'ajoute sans toucher à tes portefeuilles : active **Existait déjà avant l'application**.
- L'échéance est facultative. L'accueil te la rappelle à partir de 7 jours avant.
- Si un prêt ne sera jamais remboursé, tu peux le **passer en perte**. L'application ne le fait jamais d'elle-même.

**Échéancier et récurrences** (V0.4) : **Planification → Échéancier**. Une carte **Échéancier** apparaît aussi sur l'accueil s'il y a un retard ou une échéance dans les 7 jours.
- Il réunit ce que tu attends et ce que tu dois payer : récurrences, revenus attendus, dettes et prêts avec une échéance. Le **réalisé** est dans une partie séparée.
- **Mes récurrences** : loyer, abonnement, salaire… Donne un montant, un rythme et une première date.
- Rien n'est payé ni enregistré tout seul. À chaque échéance, touche-la puis **Dépense faite** ou **Argent reçu**. Tu peux corriger le montant et la date.
- Opération déjà saisie ? Choisis **Déjà saisie : relier l'opération**, pour ne pas la compter deux fois.
- Une échéance qui n'aura pas lieu peut être **ignorée**.
- Un revenu saisi comme récurrence ne doit pas être ajouté aussi aux revenus attendus : il serait attendu deux fois.
- Une dette remboursée en plusieurs fois garde une seule échéance : repousse-la après chaque paiement.

**Objectifs** (V0.4) : **Planification → Objectifs et fonds d'urgence**.
- Un objectif est une sous-enveloppe de Savings. Son argent fait donc déjà partie de Savings.
- La cible et l'échéance sont facultatives. Sans cible, l'application affiche « cible inconnue ».
- **Mettre de côté** déplace de l'argent que tu as déjà vers l'objectif, dans le même portefeuille. Ce n'est pas une dépense.
- Avec une cible et une échéance, tu vois combien réserver à chaque cycle.
- **Suspendre** garde l'argent réservé. **Clôturer** n'enregistre aucune dépense : l'argent reste dans la sous-enveloppe.
- **Fonds d'urgence** : 3 mois de dépenses essentielles, réglable. Tant qu'il n'y a pas assez de cycles terminés, la cible est inconnue. Tu peux aussi saisir toi-même ton montant par mois.

**Autonomie et patrimoine** (V0.4) : **Cycle → Autonomie et patrimoine**. Cet écran calcule, il ne modifie rien.
- **Je peux tenir** : le nombre de mois de dépenses essentielles que couvrent ton disponible courant, Transition et ton fonds d'urgence. Le reste de Savings, la dîme et l'argent non affecté ne sont pas comptés.
- **Prochaine période sans revenu** : calculée depuis les saisons de tes sources de revenus. Tu vois combien avoir dans la sous-enveloppe Transition, et combien ajouter par cycle. Tu peux essayer une autre durée.
- **Et si…** : ce qui se passe si les revenus arrivent comme prévu, reprennent en retard ou s'arrêtent. Ce sont des estimations.
- **Patrimoine net** : ton argent, plus ce qu'on te doit, moins ce que tu dois.
- Ne renomme pas Transition : l'application reconnaît cette réserve à son nom.

**Navigation** (V1.0) : cinq onglets en bas.
- **Accueil** : ton argent, ce qu'il y a à faire, tes portefeuilles. Les **Réglages** sont en haut, icône d'engrenage.
- **Activité** : toutes tes opérations.
- **Ajouter** : noter une dépense ou un revenu.
- **Planification** : cycle, budget, enveloppes, objectifs, échéances, dettes, achats, statistiques.
- **Coach** : alertes, habitudes et bilans.

**Alertes** (V0.5) : onglet **Coach**. La pastille montre le nombre d'alertes non lues.
- Touche une alerte pour voir la règle, les données utilisées et ce qu'il faut savoir.
- **Marquer comme lue** la retire du compteur. Elle reste dans « Déjà lues » tant que la situation dure.
- Ce sont des règles fixes, pas une intelligence artificielle. Elles ne bloquent aucune opération.
- **Réglages** (icône en haut de l'onglet Coach) : désactive les rappels qui ne te servent pas. Les alertes qui protègent ton argent ou tes données restent actives.
- **Dimension spirituelle** : désactivée, elle masque les rappels de dîme. La répartition de tes revenus ne change pas.

**Achats envisagés** (V0.5) : **Planification → Achats envisagés**.
- Note un achat avant de le faire. Rien n'est dépensé ni réservé.
- Tu vois la part de l'enveloppe qu'il utiliserait, ce qu'il resterait, et un conseil.
- **Délai de réflexion** : 12 h à partir de 1 000 FCFA, 24 h à partir de 5 001, 72 h à partir de 15 001. Aucun pour une urgence ou une catégorie essentielle. Réglable avec l'icône de minuteur.
- Tu peux **acheter** (même avant la fin du délai), **reporter** ou **abandonner**.
- **Acheter** garde ta décision et ouvre le formulaire de dépense déjà rempli. La dépense n'est enregistrée que si tu valides ce formulaire.

**Habitudes et bilans** (V0.5) : **Coach → Habitudes et bilans**.
- **Indicateurs** séparés, sans note globale : saisie, soldes vérifiés, plafonds, Savings, objectifs, délais de réflexion. Ouvre un indicateur pour lire sa règle.
- Les dépenses essentielles et les achats urgents ne comptent jamais contre toi.
- **Engagement** : ouvre un indicateur et active « Je m'engage à le tenir ». Tu peux l'arrêter à tout moment.
- **Rien à noter aujourd'hui** : confirme la journée, sans créer d'opération.
- **Bilan de la semaine** : vérifie tes soldes, relis la semaine, ajoute une note si tu veux.
- **Bilan du mois** : relit le dernier cycle terminé. Il ne clôture rien ; la clôture reste dans **Cycle**.
- **Signal potentiel** : un même fait répété. Ce n'est pas un jugement.
- **Niveau du coach** (réglages des alertes) : adaptatif, discret, équilibré ou exigeant. Il change seulement les alertes affichées.
- **Verset de la semaine** : masqué si tu désactives la dimension spirituelle.

## 12. Clôture et reports

À la fin d'un cycle : **Cycle → Clôturer le cycle**.
- Les restes positifs de Personal Usage et Personal Help sont **proposés** vers Savings. Tu peux en garder une part pour tes besoins immédiats.
- Help et Tithe ne changent pas. Les déficits sont reportés tels quels, visibles, jamais compensés automatiquement.
- **Une clôture ne se défait pas**, mais la trésorerie ne change pas.
- Une opération saisie plus tard avec une date d'un cycle clôturé compte dans le cycle ouvert. Un « bilan révisé » s'affiche à côté du bilan figé.

## 13. Sauvegarde et restauration

**Sauvegarde** : Réglages → **Créer une sauvegarde**, puis choisis où enregistrer le fichier `.fabackup`.
- Le fichier est chiffré par ta clé de récupération.
- **Copie-le hors du téléphone** (ordinateur, clé USB), dans un lieu **différent** de la clé papier.
- Rythme : au moins une fois par semaine, et **toujours avant une mise à jour**.

**Restauration** : Réglages → **Restaurer une sauvegarde**, ou depuis l'écran verrouillé après une réinstallation.
1. Choisis le fichier.
2. Saisis la clé de récupération.
3. L'application vérifie tout avant de remplacer quoi que ce soit. L'ancienne base est conservée.

**Copies de récupération** (à partir de la 0.2.3) : Réglages → **Copies de récupération** montre les anciennes données mises de côté par une restauration.
- Elles restent sur ce téléphone et ne remplacent pas une sauvegarde.
- Tu peux en supprimer une à la fois, après deux confirmations et une authentification. La plus récente est toujours gardée.
- Rien n'est supprimé automatiquement.

**Exporter** (V1.0) : Réglages → **Exporter les données**.
- **Copie chiffrée** : à préférer. C'est le même fichier que la sauvegarde ; il se relit seulement dans l'application.
- **CSV** : pour lire tes opérations ou le rapport par cycle dans un tableur. **Ce fichier n'est pas chiffré** : toute personne qui l'ouvre voit tes montants et tes notes. Supprime-le quand tu n'en as plus besoin.
- Dans le CSV, une opération annulée et son annulation sont deux lignes opposées. La somme des lignes d'un portefeuille est toujours son solde.

**Masquer les montants** (V1.0) : touche l'œil en haut de l'accueil, ou utilise Réglages.
- Les montants deviennent « •••• FCFA » partout, même après un verrouillage.
- Touche **Afficher** dans le bandeau pour les revoir. Les montants que tu saisis et ceux écrits dans tes notes restent visibles.

## 14. Perte ou vol du téléphone

- Les données sont chiffrées et protégées par le verrouillage : un voleur ne peut pas les lire sans déverrouiller le téléphone.
- Sur un nouveau téléphone, installe l'application signée, puis **Restaurer une sauvegarde** avec ta dernière sauvegarde et ta clé papier. Les opérations faites après cette sauvegarde sont à ressaisir.
- **Perdre à la fois la clé de récupération et toutes les sauvegardes = perte définitive des données.** Aucune porte dérobée n'existe.
- Si tu penses que ta clé de récupération a été vue, signale-le (voir `MAINTENANCE.md`, priorité P0).

## 15. Mettre à jour l'application

La procédure complète est dans `RELEASE_PROCEDURE.md`. L'essentiel :
1. fais une sauvegarde et copie-la hors du téléphone ;
2. installe la nouvelle version **par-dessus** l'ancienne, **sans désinstaller** ;
3. ouvre l'application et vérifie les soldes de tes portefeuilles.

N'installe jamais une version « debug » ou « dev » avec tes vraies données. Ne désinstalle jamais l'application sans sauvegarde récente vérifiée.

## 16. En cas de problème

Arrête la saisie, fais une sauvegarde, puis note ce que tu as vu : l'écran, l'action et le message. Ne mets pas de montants réels dans le signalement si ce n'est pas nécessaire. La classification est décrite dans `MAINTENANCE.md`.
