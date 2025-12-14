# SQL — Lab 6 (Jointures, Vues, Sous-requêtes) + Exercices Université

## Objectif
- Maîtriser les jointures SQL : `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, `CROSS JOIN`
- Créer et exploiter des vues (`VIEW`) pour simplifier des requêtes récurrentes
- Utiliser des sous-requêtes (non corrélées et corrélées)
- Utiliser CTE (`WITH`) et fonctions de fenêtre (MySQL 8) pour des rapports/analyses

---

## Prérequis
- MySQL 8
- Base `bibliotheque` existante (Labs 1 à 4) avec :
  - `auteur(id, nom)`
  - `ouvrage(id, titre, disponible, auteur_id)`
  - `abonne(id, nom, email UNIQUE)`
  - `emprunt(ouvrage_id, abonne_id, date_debut, date_fin)`

> Remarque importante : dans ce projet `bibliotheque`, la table `emprunt` n’a pas de colonne `id`.
> La clé primaire est composite : `(ouvrage_id, abonne_id, date_debut)`.

---

## Fichiers
- `lab6_joins_views_subqueries.sql`  
  Contient toutes les jointures, vues et sous-requêtes demandées pour la base `bibliotheque`.

- `universite_schema_tests.sql`  
  Exercice 1 : création de la base `universite`, création des tables, contraintes, insertions, tests (CHECK score), requêtes.

- `exercice_jointures.sql`  
  Exercice 2 : uniquement les requêtes (INNER/LEFT/RIGHT/CROSS), création de vue + CTE (sans résultats).

---

## Exécution

### 1) Exécuter Lab 6 (bibliotheque)
<img width="1798" height="925" alt="1" src="https://github.com/user-attachments/assets/a3ea4bc2-8729-4f3a-96a7-5d460414c402" />

### 2) Créer et tester la base Université (Exercice 1)
<img width="1583" height="601" alt="2,png" src="https://github.com/user-attachments/assets/58fbd96f-904f-4c24-aafb-0e2c92fd0175" />

### 1) Exécuter l’exercice 2 (requêtes + vue + CTE)
<img width="1690" height="526" alt="3" src="https://github.com/user-attachments/assets/c3f7ae2c-2c65-4de3-9a2f-c41d001f9377" />
