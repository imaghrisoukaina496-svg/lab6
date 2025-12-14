-- EXERCICE 1 — Base UNIVERSITE : schéma + inserts + tests + requêtes

CREATE DATABASE IF NOT EXISTS universite
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE universite;

-- Nettoyage (si tu relances)
DROP TABLE IF EXISTS examen;
DROP TABLE IF EXISTS inscription;
DROP TABLE IF EXISTS enseignement;
DROP TABLE IF EXISTS cours;
DROP TABLE IF EXISTS professeur;
DROP TABLE IF EXISTS etudiant;

-- Tables

CREATE TABLE etudiant (
  id    INT AUTO_INCREMENT PRIMARY KEY,
  nom   VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL,
  UNIQUE (email)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE professeur (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  nom         VARCHAR(100) NOT NULL,
  email       VARCHAR(150) NOT NULL,
  departement VARCHAR(100) NOT NULL,
  UNIQUE (email)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE cours (
  id     INT AUTO_INCREMENT PRIMARY KEY,
  titre  VARCHAR(150) NOT NULL,
  code   VARCHAR(30) NOT NULL,
  credits INT NOT NULL,
  UNIQUE (code)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE enseignement (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  cours_id      INT NOT NULL,
  professeur_id INT NULL,
  semestre      VARCHAR(20) NOT NULL,

  CONSTRAINT fk_ens_cours
    FOREIGN KEY (cours_id) REFERENCES cours(id)
    ON DELETE RESTRICT,

  CONSTRAINT fk_ens_prof
    FOREIGN KEY (professeur_id) REFERENCES professeur(id)
    ON DELETE SET NULL
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE inscription (
  etudiant_id     INT NOT NULL,
  enseignement_id INT NOT NULL,
  date_inscription DATE NOT NULL,

  PRIMARY KEY (etudiant_id, enseignement_id),

  CONSTRAINT fk_ins_etudiant
    FOREIGN KEY (etudiant_id) REFERENCES etudiant(id)
    ON DELETE CASCADE,

  CONSTRAINT fk_ins_enseignement
    FOREIGN KEY (enseignement_id) REFERENCES enseignement(id)
    ON DELETE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE examen (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  inscription_etudiant_id INT NOT NULL,
  inscription_enseignement_id INT NOT NULL,
  date_examen    DATE NOT NULL,
  score          DECIMAL(4,2) NOT NULL,
  CHECK (score BETWEEN 0 AND 20),

  CONSTRAINT fk_exa_inscription
    FOREIGN KEY (inscription_etudiant_id, inscription_enseignement_id)
    REFERENCES inscription(etudiant_id, enseignement_id)
    ON DELETE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- B) Explications (en commentaires)

-- ON DELETE SET NULL sur enseignement.professeur_id :
-- si on supprime un professeur, les lignes d'enseignement restent,
-- mais professeur_id devient NULL (on garde l'historique du cours/semestre).

-- UNIQUE(code) dans cours et UNIQUE(email) dans etudiant/professeur :
-- garantit l'identité métier (pas de doublons) et permet de rechercher sans ambiguïté.

-- C) Insertions (données minimales demandées)

INSERT INTO professeur(nom, email, departement) VALUES
('Prof Amina', 'amina@uni.ma', 'Informatique'),
('Prof Youssef', 'youssef@uni.ma', 'Mathématiques');

INSERT INTO cours(titre, code, credits) VALUES
('Programmation 1', 'CS101', 6),
('Bases de données', 'CS202', 6),
('Algèbre', 'MATH100', 5);

INSERT INTO etudiant(nom, email) VALUES
('Alice', 'alice@etu.ma'),
('Bob', 'bob@etu.ma');

-- 2 enseignements
INSERT INTO enseignement(cours_id, professeur_id, semestre) VALUES
((SELECT id FROM cours WHERE code='CS101'), (SELECT id FROM professeur WHERE nom='Prof Amina'), 'S1-2025'),
((SELECT id FROM cours WHERE code='CS202'), (SELECT id FROM professeur WHERE nom='Prof Amina'), 'S2-2025');

-- 4 inscriptions (2 étudiants x 2 enseignements)
INSERT INTO inscription(etudiant_id, enseignement_id, date_inscription) VALUES
((SELECT id FROM etudiant WHERE nom='Alice'), (SELECT id FROM enseignement WHERE semestre='S1-2025' LIMIT 1), '2025-01-10'),
((SELECT id FROM etudiant WHERE nom='Alice'), (SELECT id FROM enseignement WHERE semestre='S2-2025' LIMIT 1), '2025-02-10'),
((SELECT id FROM etudiant WHERE nom='Bob'),   (SELECT id FROM enseignement WHERE semestre='S1-2025' LIMIT 1), '2025-01-11'),
((SELECT id FROM etudiant WHERE nom='Bob'),   (SELECT id FROM enseignement WHERE semestre='S2-2025' LIMIT 1), '2025-02-11');

-- Test : examen invalide score=25 (doit échouer à cause du CHECK)
-- (Tu peux lancer pour voir l'erreur)
-- INSERT INTO examen(inscription_etudiant_id, inscription_enseignement_id, date_examen, score)
-- VALUES (
--   (SELECT id FROM etudiant WHERE nom='Alice'),
--   (SELECT id FROM enseignement WHERE semestre='S1-2025' LIMIT 1),
--   CURDATE(),
--   25
-- );

-- Examens valides (un par inscription)
INSERT INTO examen(inscription_etudiant_id, inscription_enseignement_id, date_examen, score)
SELECT i.etudiant_id, i.enseignement_id, CURDATE(), 16.5
FROM inscription i;

-- D) Sélection & filtrage

-- Étudiants inscrits au cours code='CS101'
SELECT DISTINCT e.id, e.nom, e.email
FROM etudiant e
JOIN inscription i ON i.etudiant_id = e.id
JOIN enseignement en ON en.id = i.enseignement_id
JOIN cours c ON c.id = en.cours_id
WHERE c.code = 'CS101';

-- Professeurs du département Informatique
SELECT nom, email
FROM professeur
WHERE departement = 'Informatique';

-- Inscriptions de l'étudiant "Alice" triées par date_inscription décroissante
SELECT i.*
FROM inscription i
JOIN etudiant e ON e.id = i.etudiant_id
WHERE e.nom = 'Alice'
ORDER BY i.date_inscription DESC;

-- E) Jointures + sous-requêtes

-- Pour chaque inscription : nom étudiant, titre cours, semestre, date inscription
SELECT
  e.nom AS etudiant,
  c.titre AS cours,
  en.semestre,
  i.date_inscription
FROM inscription i
JOIN etudiant e ON e.id = i.etudiant_id
JOIN enseignement en ON en.id = i.enseignement_id
JOIN cours c ON c.id = en.cours_id
ORDER BY e.nom, i.date_inscription;

-- Sous-requête corrélée : nb total de cours (inscriptions) par étudiant
SELECT
  e.id,
  e.nom,
  (SELECT COUNT(*)
   FROM inscription i
   WHERE i.etudiant_id = e.id
  ) AS total_cours
FROM etudiant e;

-- Vue : nb inscriptions + somme crédits par étudiant
CREATE OR REPLACE VIEW vue_etudiant_charges AS
SELECT
  e.id AS etudiant_id,
  e.nom,
  COUNT(i.enseignement_id) AS nb_inscriptions,
  COALESCE(SUM(c.credits), 0) AS somme_credits
FROM etudiant e
LEFT JOIN inscription i ON i.etudiant_id = e.id
LEFT JOIN enseignement en ON en.id = i.enseignement_id
LEFT JOIN cours c ON c.id = en.cours_id
GROUP BY e.id, e.nom;

-- F) Agrégation & rapports

-- Nombre d’inscriptions par cours
SELECT
  c.id,
  c.titre,
  COUNT(i.etudiant_id) AS nb_inscriptions
FROM cours c
LEFT JOIN enseignement en ON en.cours_id = c.id
LEFT JOIN inscription i ON i.enseignement_id = en.id
GROUP BY c.id, c.titre;

-- Cours avec plus de 10 inscriptions
SELECT
  c.id,
  c.titre,
  COUNT(i.etudiant_id) AS nb_inscriptions
FROM cours c
LEFT JOIN enseignement en ON en.cours_id = c.id
LEFT JOIN inscription i ON i.enseignement_id = en.id
GROUP BY c.id, c.titre
HAVING COUNT(i.etudiant_id) > 10;

-- Moyenne des scores par semestre
SELECT
  en.semestre,
  ROUND(AVG(ex.score), 2) AS moyenne_score
FROM examen ex
JOIN enseignement en ON en.id = ex.inscription_enseignement_id
GROUP BY en.semestre
ORDER BY en.semestre;

-- G) Maintenance

-- Ajouter une colonne commentaire à EXAMEN
-- ALTER TABLE examen ADD COLUMN commentaire TEXT NULL;

-- Déploiement en prod (idée) :
-- 1) créer un fichier de migration versionné (Flyway: V2__add_commentaire_examen.sql)
-- 2) pipeline CI/CD exécute la migration sur environnement cible
-- 3) rollback via migration inverse ou stratégie de versionnement
