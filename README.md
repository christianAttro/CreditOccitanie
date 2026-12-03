# CréditOccitanie — Aide à la décision en Crédit Corporate

Application web d'aide à la décision dédiée à l'évaluation de la solvabilité des PME en région Occitanie.

**Auteur :** Christian ATTRO
**Formation :** L3 MIASHS / DU Data Analyst — Université Paul-Valéry Montpellier 3

---

## Contexte et Objectifs
Les liasses fiscales publiques (INPI) sont brutes, volumineuses et difficiles à interpréter sans comparaison avec les moyennes du secteur d'activité. **CréditOccitanie** centralise les bilans officiels, calcule automatiquement un score de solvabilité sur 100 et positionne chaque entreprise face à la médiane de son code NAF.

### Utilisateurs cibles
* **Chargés d'affaires & analystes risque (banque régionale) :** accélération de l'instruction des dossiers de crédit et réduction du risque d'impayés.
* **Dirigeants & DAF de PME :** positionnement financier de l'entreprise face aux concurrents régionaux.

---

## Données et Architecture
* **Sources :** Croisement par clé `SIREN` de l'**API Recherche d'entreprises** (périmètre Occitanie) et de la base des ratios financiers de l'**API INPI**.
* **Volumétrie :** **436 entreprises actives** et **3 459 bilans financiers** publics nettoyés.
* **Modèle relationnel normalisé (4 tables) :**
1. `SECTEUR_NAF` (référentiel des secteurs d'activité et médianes sectorielles)
2. `ENTREPRISE` (identification SIREN, raison sociale, localisation Occitanie)
3. `BILAN_FINANCIER` (ratios annuels de rentabilité, endettement, liquidité et BFR)
4. `EVALUATION_SCORE` (score de solvabilité sur 100 et niveau de risque)

---

## Fonctionnalités principales
* **Recherche instantanée :** par numéro SIREN ou raison sociale.
* **Filtrage territorial et sectoriel :** par département d'Occitanie et code NAF.
* **Tableau de bord décisionnel :** indicateurs visuels de risque (faible risque, vigilance, risque élevé) et graphiques comparatifs sur plusieurs exercices.
* **Export PDF :** génération d'une fiche de synthèse financière prête à joindre à un dossier de crédit.

---

## Livrable de conception
Le dossier complet est disponible directement dans ce dépôt :
`Projet crédit aux entreprises-occitanie.pdf` *(Cahier des charges, Personas, User Stories, Story Map, Roadmap, Architecture technique et Modèle de données)*.
