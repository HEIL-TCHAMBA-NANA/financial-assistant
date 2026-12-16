# Recette consolidée V1.0

**Partie A exécutée le 16 décembre 2026** sur le Pixel 4a (5G) du propriétaire, Android 14, avec la variante **dev** et des **données fictives seulement**. Claude pilotait l'écran par adb ; le propriétaire faisait les authentifications et a confirmé lui-même l'export. La production n'a été ni ouverte, ni modifiée. La variante dev et les fichiers fictifs ont été retirés ensuite.

La DEV était compilée en mode « profile » (même vitesse que la version finale, signature de débogage). Le code testé est celui de la branche `feat/v1.0-4-recette`, sauf les deux dernières corrections (défauts 2, libellé, et 5), vérifiées par tests automatiques.

## A. Résultats sur téléphone
| # | Parcours | Résultat |
|---|---|---|
| A1 | Application vide, premiers pas, création d'un portefeuille (50 000) | OK |
| A2 | Revenu 100 000 : 40 000 vers Savings, 10 000 vers Tithe | OK |
| A3 | Dépense 7 000 + 200 de frais : trésorerie 142 800 | OK |
| A4 | Remboursement de frais : 500 refusé (plafond), 200 accepté, reste 0 | OK, défaut 1 |
| A5 | Masquage : tous les onglets, conservé après verrouillage | OK, défaut 2 |
| A6 | Restauration d'une sauvegarde de 65 Mo (20 000 opérations) par le sélecteur Android | OK : 4 soldes égaux à la trésorerie ; base précédente gardée en copie protégée |
| A7 | Les cinq onglets avec 20 000 opérations | OK, défauts 3 et 4 |
| A8 | Mise à jour de l'application par-dessus (`adb install -r`) | OK, données conservées |
| A9 | Emprunt 20 000, remboursement 5 000 + 300 d'intérêts | OK : reste dû 15 000, trésorerie exacte |
| A10 | Objectif, achat envisagé avec délai | OK, défaut 5 |
| A11 | Clôture d'un cycle : 201 057 vers Savings | OK, trésorerie inchangée |
| A12 | Export CSV : avertissement, authentification, fichier dans Téléchargements | OK : 22 009 lignes, somme de chaque portefeuille égale à son solde |
| A13 | Historique des modifications, copies de récupération | OK |

## B. Performance sur le Pixel 4a (20 000 opérations, trois ans)
| Mesure | Téléphone déverrouillé | Écran verrouillé (ralenti par Android) | Seuil |
|---|---|---|---|
| Ouverture et contrôle de la base | 0,91 s | 1,7 à 1,8 s | — |
| Soldes et disponible de l'accueil | 0,21 à 0,25 s | — | — |
| **Démarrage** (somme des deux lignes) | **environ 1,2 s** | — | 2 s |
| **Tableau de bord** | **0,10 s** | 0,37 s | 0,5 s |
| **Historique** | **0,01 s** | 0,015 s | 1 s |
| **Sauvegarde vérifiée** | **5,7 s** | 10,3 s | 30 s |

Le démarrage est une somme de deux mesures, pas un chronométrage complet depuis l'empreinte : la lecture de la clé dans le Keystore n'y est pas comptée.

## C. Défauts trouvés et corrigés
1. Remboursement : le portefeuille d'origine n'était pas proposé.
2. Bandeau « Montants masqués » invisible pour un lecteur d'écran ; puis zone trop grande.
3. Accueil : avec un long historique, « Disponible courant » attendait environ 2 s la fin du calcul des alertes. Il s'affiche maintenant en premier.
4. Alerte « Le cycle se termine le… » affichée pour un cycle déjà terminé.
5. Achat envisagé : « Indéterminée de « … » » quand l'enveloppe est vide ou négative.

## D. Non fait sur téléphone
Ces parcours sont couverts par les tests automatiques seulement :
- récurrences, revenus attendus, répartition alternative, rééquilibrage, bilans, engagements ;
- création d'une sauvegarde par l'écran de V1.0 (faite sur téléphone en V0.2.1 et V0.2.2 ; la même fonction est mesurée en B) ;
- restauration d'une vraie sauvegarde 0.2.1 ou 0.2.2 : testée sur des sauvegardes fictives aux schémas v7 et v8 ;
- lecteur d'écran TalkBack lui-même ;
- saisie d'une dépense chronométrée par une personne (objectif 15 s).

## E. À faire par le propriétaire, seulement s'il autorise l'installation
1. Réglages → **Créer une sauvegarde** ; la copier sur l'ordinateur ; noter l'heure.
2. Installation par-dessus (`RELEASE_PROCEDURE.md`), jamais de désinstallation.
3. Ouvrir, puis comparer chaque solde de portefeuille avec celui noté avant.
4. Enveloppes : aucune carte « Écart ».
5. Retrouver la dernière opération dans **Activité**.
6. Ouvrir les cinq onglets.
7. Créer une nouvelle sauvegarde.

En cas de doute : ne rien saisir, ne rien désinstaller, et me le signaler sans montant réel.
