USE bibliotheque;

-- ETAPE 2 — Jointures classiques (adaptées: emprunt n'a pas de id)

-- INNER JOIN : emprunts + nom abonné
SELECT
  e.ouvrage_id, e.abonne_id, a.nom, e.date_debut, e.date_fin
FROM emprunt e
INNER JOIN abonne a ON e.abonne_id = a.id;

-- LEFT JOIN : tous les ouvrages + date du dernier emprunt (NULL si jamais emprunté)
SELECT
  o.id, o.titre, MAX(e.date_debut) AS dernier_emprunt
FROM ouvrage o
LEFT JOIN emprunt e ON e.ouvrage_id = o.id
GROUP BY o.id, o.titre
ORDER BY o.id;

-- RIGHT JOIN (moins fréquent) : tous les emprunts même si ouvrage manquant (en pratique FK empêche)
SELECT
  o.titre, e.ouvrage_id, e.abonne_id, e.date_debut
FROM ouvrage o
RIGHT JOIN emprunt e ON e.ouvrage_id = o.id;

-- CROSS JOIN : produit cartésien (attention au volume)
SELECT a.nom AS abonne, au.nom AS auteur
FROM abonne a
CROSS JOIN auteur au
LIMIT 20;

-- ETAPE 3 — Vues

-- Vue : total emprunts par abonné (inclut ceux à 0)
CREATE OR REPLACE VIEW vue_emprunts_par_abonne AS
SELECT
  a.id,
  a.nom,
  COUNT(e.ouvrage_id) AS total_emprunts
FROM abonne a
LEFT JOIN emprunt e ON e.abonne_id = a.id
GROUP BY a.id, a.nom;

-- Interroger la vue
SELECT *
FROM vue_emprunts_par_abonne
WHERE total_emprunts > 5;

-- Supprimer la vue (décommenter si besoin)
-- DROP VIEW vue_emprunts_par_abonne;

-- ETAPE 4 — Sous-requêtes non corrélées

-- Sous-requête dans SELECT : nb emprunts par ouvrage
SELECT
  o.id,
  o.titre,
  (
    SELECT COUNT(*)
    FROM emprunt e
    WHERE e.ouvrage_id = o.id
  ) AS nb_emprunts
FROM ouvrage o;

-- Sous-requête dans WHERE : abonnés ayant plus de 3 emprunts (avec GROUP BY)
SELECT nom, email
FROM abonne
WHERE id IN (
  SELECT abonne_id
  FROM emprunt
  GROUP BY abonne_id
  HAVING COUNT(*) > 3
);

-- ETAPE 5 — Sous-requêtes corrélées

-- Pour chaque abonné : titre de son premier emprunt (NULL si aucun)
SELECT
  a.id,
  a.nom,
  (
    SELECT o.titre
    FROM emprunt e2
    JOIN ouvrage o ON o.id = e2.ouvrage_id
    WHERE e2.abonne_id = a.id
    ORDER BY e2.date_debut
    LIMIT 1
  ) AS premier_titre
FROM abonne a;

-- ETAPE 6 — Combiner vues et sous-requêtes

-- Vue : emprunts mensuels
CREATE OR REPLACE VIEW vue_emprunts_mensuels AS
SELECT
  YEAR(date_debut) AS annee,
  MONTH(date_debut) AS mois,
  COUNT(*) AS total_emprunts
FROM emprunt
GROUP BY YEAR(date_debut), MONTH(date_debut);

-- Mois les plus chargés par année
SELECT v.annee, v.mois, v.total_emprunts
FROM vue_emprunts_mensuels v
WHERE v.total_emprunts = (
  SELECT MAX(total_emprunts)
  FROM vue_emprunts_mensuels
  WHERE annee = v.annee
);

-- ETAPE 7 — Exercices pratiques

-- Ex1 : auteurs sans ouvrage
SELECT au.id, au.nom
FROM auteur au
LEFT JOIN ouvrage o ON o.auteur_id = au.id
WHERE o.id IS NULL;

-- Ex2 : vue : nb d'abonnés actifs (au moins 1 emprunt) par mois
CREATE OR REPLACE VIEW vue_abonnes_actifs_par_mois AS
SELECT
  YEAR(date_debut) AS annee,
  MONTH(date_debut) AS mois,
  COUNT(DISTINCT abonne_id) AS abonnes_actifs
FROM emprunt
GROUP BY YEAR(date_debut), MONTH(date_debut);

SELECT * FROM vue_abonnes_actifs_par_mois ORDER BY annee, mois;

-- Ex3 : pour chaque ouvrage, l'abonné qui l'a emprunté le plus récemment
SELECT
  o.id,
  o.titre,
  (
    SELECT a.nom
    FROM emprunt e2
    JOIN abonne a ON a.id = e2.abonne_id
    WHERE e2.ouvrage_id = o.id
    ORDER BY e2.date_debut DESC
    LIMIT 1
  ) AS dernier_emprunteur
FROM ouvrage o
ORDER BY o.id;
