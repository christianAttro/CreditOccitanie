-- ============================================================================
-- Jeu d'essai et requêtes métier : CréditOccitanie
-- Auteur : Christian ATTRO - L3 MIASHS / DU Data Analyst (UPVM3)
-- Prérequis : Exécuter préalablement schema.sql
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. INSERTION DES DONNÉES D'EXEMPLE
-- ----------------------------------------------------------------------------

-- 1.1 Référentiel des secteurs NAF et médianes de référence
INSERT INTO SECTEUR_NAF (code_naf, libelle_naf, mediane_marge_ebitda, mediane_taux_endettement, mediane_liquidite_generale, mediane_bfr_jours, nb_entreprises_secteur) VALUES
('62.01Z', 'Programmation informatique', 14.50, 42.00, 1.85, 48.00, 112),
('43.21A', 'Travaux d''installation électrique', 9.20, 68.50, 1.40, 35.00, 184),
('10.71C', 'Boulangerie et boulangerie-pâtisserie', 11.80, 85.00, 1.15, -8.00, 140);

-- 1.2 Entreprises actives en Occitanie
INSERT INTO ENTREPRISE (siren, raison_sociale, code_naf, departement, commune, code_postal, date_creation, statut_actif) VALUES
('812345678', 'OCCITANIE DATA SOLUTIONS', '62.01Z', '34', 'Montpellier', '34000', '2016-04-12', TRUE),
('823456789', 'GARONNE ELEC SERVICES', '43.21A', '31', 'Toulouse', '31000', '2012-09-03', TRUE),
('834567890', 'FOURNIL DES ARENES', '10.71C', '30', 'Nîmes', '30000', '2019-01-15', TRUE),
('845678901', 'MEDITERRANEE CLOUD', '62.01Z', '66', 'Perpignan', '66000', '2020-06-22', TRUE);

-- 1.3 Bilans financiers annuels (exercices 2023 et 2024)
INSERT INTO BILAN_FINANCIER (id_bilan, siren, annee_exercice, date_cloture, chiffre_affaires, ebe, resultat_net, capitaux_propres, dettes_financieres, marge_ebitda, taux_endettement, liquidite_generale, bfr_jours_ca) VALUES
(1, '812345678', 2023, '2023-12-31', 1450000.00, 232000.00, 148000.00, 520000.00, 150000.00, 16.00, 28.85, 2.10, 42.00),
(2, '812345678', 2024, '2024-12-31', 1720000.00, 309600.00, 195000.00, 680000.00, 130000.00, 18.00, 19.12, 2.35, 39.00),
(3, '823456789', 2023, '2023-12-31', 2100000.00, 178500.00, 82000.00, 410000.00, 320000.00, 8.50, 78.05, 1.30, 41.00),
(4, '823456789', 2024, '2024-12-31', 2250000.00, 202500.00, 96000.00, 490000.00, 295000.00, 9.00, 60.20, 1.45, 37.00),
(5, '834567890', 2024, '2024-12-31', 640000.00, 41600.00, -12500.00, 95000.00, 142000.00, 6.50, 149.47, 0.88, 5.00),
(6, '845678901', 2024, '2024-12-31', 890000.00, 124600.00, 71000.00, 260000.00, 115000.00, 14.00, 44.23, 1.75, 51.00);

-- 1.4 Scores de solvabilité calculés par bilan
INSERT INTO EVALUATION_SCORE (id_bilan, score_solvabilite, niveau_risque, ecart_mediane_naf, date_calcul) VALUES
(1, 82, 'Faible risque', 1.50, '2024-05-15'),
(2, 89, 'Faible risque', 3.50, '2025-05-12'),
(3, 58, 'Vigilance', -0.70, '2024-06-01'),
(4, 67, 'Vigilance', -0.20, '2025-05-28'),
(5, 34, 'Risque élevé', -5.30, '2025-06-10'),
(6, 76, 'Faible risque', -0.50, '2025-06-04');


-- ----------------------------------------------------------------------------
-- 2. REQUÊTES MÉTIER ET ANALYSE FINANCIÈRE (FONCTIONNALITÉS WEB)
-- ----------------------------------------------------------------------------

-- Requête 1 : Recherche instantanée d'une PME par SIREN ou raison sociale
-- Affiche la fiche d'identité, le dernier bilan, le score et le niveau de risque
SELECT
e.siren,
e.raison_sociale,
e.commune,
e.departement,
s.code_naf,
s.libelle_naf,
b.annee_exercice,
b.chiffre_affaires,
b.marge_ebitda,
es.score_solvabilite,
es.niveau_risque
FROM ENTREPRISE e
JOIN SECTEUR_NAF s ON e.code_naf = s.code_naf
JOIN BILAN_FINANCIER b ON e.siren = b.siren
JOIN EVALUATION_SCORE es ON b.id_bilan = es.id_bilan
WHERE e.siren = '812345678'
OR e.raison_sociale ILIKE '%OCCITANIE%'
ORDER BY b.annee_exercice DESC
LIMIT 1;

-- Requête 2 : Positionnement d'une entreprise face à la médiane de son code NAF
-- Calcule l'écart de rentabilité et d'endettement par rapport au secteur
SELECT
e.raison_sociale,
b.annee_exercice,
b.marge_ebitda AS marge_entreprise,
s.mediane_marge_ebitda AS marge_secteur,
ROUND(b.marge_ebitda - s.mediane_marge_ebitda, 2) AS ecart_marge_pts,
b.taux_endettement AS endettement_entreprise,
s.mediane_taux_endettement AS endettement_secteur,
ROUND(b.taux_endettement - s.mediane_taux_endettement, 2) AS ecart_endettement_pts,
es.score_solvabilite
FROM ENTREPRISE e
JOIN SECTEUR_NAF s ON e.code_naf = s.code_naf
JOIN BILAN_FINANCIER b ON e.siren = b.siren
JOIN EVALUATION_SCORE es ON b.id_bilan = es.id_bilan
WHERE b.annee_exercice = 2024
ORDER BY es.score_solvabilite DESC;

-- Requête 3 : Évolution pluriannuelle des performances d'une PME (graphique temporel)
SELECT
b.annee_exercice,
b.chiffre_affaires,
b.ebe,
b.resultat_net,
b.marge_ebitda,
b.taux_endettement,
es.score_solvabilite
FROM BILAN_FINANCIER b
JOIN EVALUATION_SCORE es ON b.id_bilan = es.id_bilan
WHERE b.siren = '812345678'
ORDER BY b.annee_exercice ASC;

-- Requête 4 : Détection des entreprises en situation de vigilance ou risque élevé
SELECT
e.siren,
e.raison_sociale,
e.departement,
s.libelle_naf,
b.annee_exercice,
b.liquidite_generale,
b.taux_endettement,
es.score_solvabilite,
es.niveau_risque
FROM ENTREPRISE e
JOIN SECTEUR_NAF s ON e.code_naf = s.code_naf
JOIN BILAN_FINANCIER b ON e.siren = b.siren
JOIN EVALUATION_SCORE es ON b.id_bilan = es.id_bilan
WHERE es.niveau_risque IN ('Vigilance', 'Risque élevé')
AND b.annee_exercice = 2024
ORDER BY es.score_solvabilite ASC;

-- Requête 5 : Statistiques descriptives par secteur NAF (tableau de bord global)
SELECT
s.code_naf,
s.libelle_naf,
COUNT(DISTINCT e.siren) AS nb_pme_analysees,
ROUND(AVG(b.chiffre_affaires), 2) AS ca_moyen,
ROUND(AVG(b.marge_ebitda), 2) AS marge_ebitda_moyenne,
ROUND(AVG(es.score_solvabilite), 1) AS score_moyen
FROM SECTEUR_NAF s
JOIN ENTREPRISE e ON s.code_naf = e.code_naf
JOIN BILAN_FINANCIER b ON e.siren = b.siren
JOIN EVALUATION_SCORE es ON b.id_bilan = es.id_bilan
WHERE b.annee_exercice = 2024
GROUP BY s.code_naf, s.libelle_naf
ORDER BY score_moyen DESC;
