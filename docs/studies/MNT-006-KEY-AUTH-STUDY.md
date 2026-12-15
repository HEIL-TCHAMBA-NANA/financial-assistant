# Étude MNT-006 — Lier la clé de la base à l'authentification
15 décembre 2026. Étude documentaire seule : aucun code, aucun essai sur appareil. Décision liée : DM-16, en V1.0-3.

## Situation actuelle (ADR-081)
- La clé de la base est chiffrée par une clé Android Keystore non exportable.
- L'authentification (`local_auth`) est contrôlée **par l'application**, pas par le Keystore.
- Risque résiduel (KI-011) : un attaquant ayant les droits root sur un téléphone déverrouillé pourrait utiliser la clé sans s'authentifier.

## Options
| Option | Protection ajoutée | Risque pour les données |
|---|---|---|
| (a) Statu quo | — | Aucun nouveau |
| (b) Authentification exigée par le Keystore, avec durée de validité, biométrie ou code | Clé inutilisable sans authentification récente | Clé perdue si le verrouillage d'écran est retiré |
| (c) Biométrie exigée à chaque usage | La plus forte | Comme (b), et par défaut clé invalidée à l'ajout d'une empreinte |

Clé invalidée : la base et les copies de récupération du téléphone deviennent illisibles. Seule une sauvegarde portable, avec la clé de récupération, permet de repartir ; les opérations saisies depuis sont perdues.

## Conditions avant tout passage à (b)
1. Essais sur la variante dev et un vrai appareil : retrait du verrouillage, ajout d'empreinte, redémarrage, mise à jour d'Android.
2. Migration de clé réversible : l'ancienne protection n'est retirée qu'après relecture vérifiée de la nouvelle.
3. Sauvegarde portable récente exigée avant la migration.
4. Vérifier que la bibliothèque de stockage permet (b) sans changement d'algorithme non maîtrisé.

## Recommandation
Garder (a) jusqu'à V1.0-3. Pour un usage personnel, perdre l'accès aux données est plus probable que l'attaque visée. Si un renforcement est voulu, étudier (b), jamais (c). C'est un mécanisme cryptographique sensible : validation du propriétaire obligatoire.
