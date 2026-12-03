-- ============================================================================
-- Base de données : CréditOccitanie (Aide à la décision en Crédit Corporate)
-- Auteur : Christian ATTRO - L3 MIASHS / DU Data Analyst (UPVM3)
-- Périmètre : 436 entreprises actives & 3 459 bilans financiers (Occitanie)
-- ============================================================================

-- Suppression préalable des tables dans l'ordre des dépendances
DROP TABLE IF EXISTS EVALUATION_SCORE;
DROP TABLE IF EXISTS BILAN_FINANCIER;
DROP TABLE IF EXISTS ENTREPRISE;
DROP TABLE IF EXISTS SECTEUR_NAF;

-- 1. Table des secteurs d'activité et médianes de référence (Code NAF)
CREATE TABLE SECTEUR_NAF (
code_naf VARCHAR(6) PRIMARY KEY,
libelle_naf VARCHAR(255) NOT NULL,
mediane_marge_ebitda DECIMAL(6, 2),
mediane_taux_endettement DECIMAL(6, 2),
mediane_liquidite_generale DECIMAL(6, 2),
mediane_bfr_jours DECIMAL(6, 2),
nb_entreprises_secteur INT DEFAULT 0
);

-- 2. Table des PME d'Occitanie (API Recherche d'entreprises)
CREATE TABLE ENTREPRISE (
siren CHAR(9) PRIMARY KEY,
raison_sociale VARCHAR(255) NOT NULL,
code_naf VARCHAR(6) NOT NULL,
departement VARCHAR(3) NOT NULL,
commune VARCHAR(100),
code_postal CHAR(5),
date_creation DATE,
statut_actif BOOLEAN DEFAULT TRUE,
CONSTRAINT fk_entreprise_naf
FOREIGN KEY (code_naf) REFERENCES SECTEUR_NAF(code_naf)
);

-- 3. Table des bilans et ratios financiers annuels (Base INPI)
CREATE TABLE BILAN_FINANCIER (
id_bilan SERIAL PRIMARY KEY,
siren CHAR(9) NOT NULL,
annee_exercice INT NOT NULL,
date_cloture DATE NOT NULL,
chiffre_affaires DECIMAL(15, 2),
ebe DECIMAL(15, 2),
resultat_net DECIMAL(15, 2),
capitaux_propres DECIMAL(15, 2),
dettes_financieres DECIMAL(15, 2),
marge_ebitda DECIMAL(6, 2),
taux_endettement DECIMAL(6, 2),
liquidite_generale DECIMAL(6, 2),
bfr_jours_ca DECIMAL(6, 2),
CONSTRAINT fk_bilan_entreprise
FOREIGN KEY (siren) REFERENCES ENTREPRISE(siren) ON DELETE CASCADE,
CONSTRAINT uq_bilan_entreprise_annee
UNIQUE (siren, annee_exercice)
);

-- 4. Table des scores de solvabilité calculés par bilan
CREATE TABLE EVALUATION_SCORE (
id_evaluation SERIAL PRIMARY KEY,
id_bilan INT NOT NULL UNIQUE,
score_solvabilite INT NOT NULL CHECK (score_solvabilite BETWEEN 0 AND 100),
niveau_risque VARCHAR(20) NOT NULL CHECK (niveau_risque IN ('Faible risque', 'Vigilance', 'Risque élevé')),
ecart_mediane_naf DECIMAL(6, 2),
date_calcul DATE NOT NULL DEFAULT CURRENT_DATE,
CONSTRAINT fk_score_bilan
FOREIGN KEY (id_bilan) REFERENCES BILAN_FINANCIER(id_bilan) ON DELETE CASCADE
);

-- Index d'optimisation pour la recherche et les filtres de l'application web
CREATE INDEX idx_entreprise_raison_sociale ON ENTREPRISE(raison_sociale);
CREATE INDEX idx_entreprise_departement ON ENTREPRISE(departement);
CREATE INDEX idx_entreprise_naf ON ENTREPRISE(code_naf);
CREATE INDEX idx_bilan_siren_annee ON BILAN_FINANCIER(siren, annee_exercice);
