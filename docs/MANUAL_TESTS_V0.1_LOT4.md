# Protocole de tests manuels — V0.1 lot 4 (opérations)

Ce protocole s'applique au téléphone Android du propriétaire, avec l'APK debug du lot 4.
**Données fictives uniquement.** La base n'est pas chiffrée (lot 5).

## Préparation
1. Installe l'APK par-dessus la version du lot 3 **sans désinstaller** : la base passe de v3 à v4 ; c'est le test de migration sur appareil.
2. Active le **mode avion**.

Pour chaque cas, note **OK** ou **KO**, avec une capture d'écran pour un KO.

| N° | Action | Résultat attendu |
|---|---|---|
| 1 | Ouvrir l'application après la mise à jour | Les portefeuilles et soldes du lot 3 sont intacts ; barre en bas « Portefeuilles / Opérations » |
| 2 | Opérations | L'historique contient les opérations du lot 3 (ouvertures, transferts, frais, ajustements), chacune avec sa date |
| 3 | Nouvelle opération → Dépense : Caisse, `2500`, catégorie Transport, date = le 1er du mois, note « Moto-taxi » | Retour à l'historique ; la dépense apparaît **au 1er du mois** ; le solde de la Caisse baisse de 2 500 |
| 4 | Toucher la dépense | Quatre informations de date : « Date réelle » (le 1er), « Heure réelle », « Saisie le » (aujourd'hui, maintenant), « Validée le » |
| 5 | Sélecteur de date | Impossible de choisir une date future |
| 6 | Revenu : `120000`, catégorie « Cours de soutien », note « Élèves — décembre » | Le solde augmente ; dans le détail, la note est affichée exactement comme saisie |
| 7 | Dépense supérieure au solde d'un portefeuille | Fenêtre « Le solde deviendra négatif » ; Annuler : rien ne change ; Confirmer : enregistrée, avec l'alerte sur la liste des portefeuilles |
| 8 | Dépense « Santé » de `5000` avec frais `200` → détail → **Rembourser** `2000` | Message « pas un revenu » ; « Reste remboursable » 3 000 ; le remboursement apparaît dans la liste |
| 9 | Rembourser encore `4000` | Refus : dépasse le remboursable |
| 10 | Sur cette dépense remboursée : **Corriger** puis **Annuler l'opération** | Refus clair : remboursements actifs |
| 11 | Corriger le revenu du cas 6 : `125000` | L'original apparaît **barré, « annulée »** ; la correction apparaît ; le solde reflète 125 000 |
| 12 | Annuler un transfert du lot 3 | « — annulée » ; soldes revenus à l'état antérieur |
| 13 | Recherche « eleves decembre » (sans accents) | Le revenu du cas 6 est trouvé |
| 14 | Filtres : Ce mois, puis un portefeuille, puis Type = Dépense, puis Catégorie « Non classée » | Les listes sont cohérentes ; avec un portefeuille, « Solde après la dernière opération » s'affiche |
| 15 | Catégories : ajouter « Épargne école 🎒 », puis « TRANSPORT » | Ajout réussi ; « TRANSPORT » refusé (doublon) |
| 16 | Archiver la catégorie Transport | L'historique garde « Transport » pour la dépense du cas 3 ; Transport n'est plus proposée dans le formulaire |
| 17 | Créer une trentaine d'opérations, puis faire défiler l'historique jusqu'en bas | Chargement progressif fluide, puis « Fin de l'historique » |
| 18 | Double appui rapide sur « Enregistrer » | Une seule opération |
| 19 | Fermer complètement l'application, la rouvrir ; puis redémarrer le téléphone | Tout est identique |
| 20 | Quitter le mode avion | Aucune différence |

Envoie la liste OK/KO.
