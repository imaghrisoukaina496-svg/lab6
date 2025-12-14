USE universite;

-- EXERCICE 2 — Jointures, vue, CTE
-- Consigne: ne pas inclure les résultats, seulement les requêtes

-- INNER JOIN : pour chaque examen, nom étudiant, titre cours, date examen, score
SELECT
  et.nom AS etudiant,
  c.titre AS cours,
  ex.date_examen,
  ex.score
FROM examen ex
JOIN etudiant et ON et.id = ex.inscription_etudiant_id
JOIN enseignement en ON en.id = ex.inscription_enseignement_id
JOIN cours c ON c.id = en.cours_id;

-- LEFT JOIN : tous les étudiants + nombre total d’examens (0 si aucun)
SELECT
  et.id,
  et.nom,
  COUNT(ex.id) AS total_examens
FROM etudiant et
LEFT JOIN examen ex ON ex.inscription_etudiant_id = et.id
GROUP BY et.id, et.nom;

-- RIGHT JOIN : tous les cours + nb d'étudiants distincts inscrits (0 si aucun)
SELECT
  c.id,
  c.titre,
  COUNT(DISTINCT i.etudiant_id) AS nb_etudiants_inscrits
FROM inscription i
RIGHT JOIN enseignement en ON en.id = i.enseignement_id
RIGHT JOIN cours c ON c.id = en.cours_id
GROUP BY c.id, c.titre;

-- CROSS JOIN : toutes les paires Étudiant–Professeur (limiter à 20)
-- Couteux car produit cartésien: N étudiants x M professeurs => N*M lignes.
SELECT
  et.nom AS etudiant,
  p.nom  AS professeur
FROM etudiant et
CROSS JOIN professeur p
LIMIT 20;

-- Vue vue_performances : moyenne score par étudiant (inclure ceux sans examen)
CREATE OR REPLACE VIEW vue_performances AS
SELECT
  et.id AS etudiant_id,
  et.nom,
  COALESCE(AVG(ex.score), 0) AS moyenne_score
FROM etudiant et
LEFT JOIN examen ex ON ex.inscription_etudiant_id = et.id
GROUP BY et.id, et.nom;

-- CTE top_cours : top 3 cours par meilleure moyenne de score
WITH top_cours AS (
  SELECT
    c.id AS cours_id,
    AVG(ex.score) AS moyenne_score
  FROM cours c
  JOIN enseignement en ON en.cours_id = c.id
  JOIN examen ex ON ex.inscription_enseignement_id = en.id
  GROUP BY c.id
  ORDER BY moyenne_score DESC
  LIMIT 3
)
SELECT
  c.titre,
  c.credits,
  ROUND(t.moyenne_score, 2) AS moyenne_score
FROM top_cours t
JOIN cours c ON c.id = t.cours_id
ORDER BY moyenne_score DESC;
