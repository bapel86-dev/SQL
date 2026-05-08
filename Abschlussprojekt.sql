USE credit_risk_dataset;

-- -------------------------------------------------------------------------------------------------------------------
-- Ziel dieses Skripts
-- -------------------------------------------------------------------------------------------------------------------
-- In diesem Skript analysiere ich den Datensatz zur Kreditvergabe, bereinige auffällige Daten,
-- identifiziere Missstände in der bisherigen Vergabepraxis, leite daraus Risikomuster ab
-- und entwickle anschließend ein eigenes Scoring- und Risikoklassifikationsmodell.
--
-- Grundidee:
-- 1. Datensatz kennenlernen
-- 2. Datenqualität prüfen und bereinigen
-- 3. Auffällige / kritische Kreditvergaben identifizieren
-- 4. Relevante Risikotreiber analysieren
-- 5. Daraus ein Scoring-Modell entwickeln
-- 6. Neue Risikogruppen und alternative Loan Grades ableiten
-- 7. Den Nutzen für die Bank anhand konkreter Szenarien bewerten
-- -------------------------------------------------------------------------------------------------------------------

SELECT * FROM credit_risk;

/*
-- Spaltenbedeutung +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
person_age                         -- Alter der Person
person_income                      -- Einkommen der Person
person_home_ownership              -- Besitzverhältnis der Wohnung / des Hauses
person_emp_length                  -- Dauer der aktuellen Beschäftigung in Jahren
loan_intent                        -- Verwendungszweck des Kredits
loan_grade                         -- Bonitätsbewertung des Kredits von A (beste) bis G (schlechteste)
loan_amnt                          -- Höhe des beantragten / vergebenen Kredits
loan_int_rate                      -- Zinssatz des Kredits in Prozent
loan_status                        -- Kreditstatus: 0 = kein Ausfall, 1 = Ausfall
loan_percent_income                -- Anteil der Kreditsumme am Jahreseinkommen
cb_person_default_on_file          -- Frühere Zahlungsausfälle in der Kredithistorie
cb_person_cred_hist_length         -- Länge der Kredithistorie in Jahren
*/


-- 1. Explorative Datenanalyse (EDA) ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- In diesem ersten Block verschaffe ich mir einen Überblick über den Datensatz:
-- Welche Spalten gibt es? Wie viele Zeilen liegen vor? Welche Kategorien kommen vor?
-- Außerdem prüfe ich, ob es Dubletten gibt.

-- Spaltenübersicht +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Mit DESCRIBE prüfe ich die vorhandenen Spalten und Datentypen.
DESCRIBE credit_risk;

-- Anzahl Zeilen ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Kontrolle der Datensatzgröße. Laut Aufgabenstellung sollten rund 32.581 Zeilen vorhanden sein.
SELECT COUNT(*) AS anzahl_zeilen
FROM credit_risk;

-- Duplikate ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Hier prüfe ich, ob vollständig identische Datensätze mehrfach vorkommen.
-- Dazu gruppiere ich über alle fachlich relevanten Originalspalten.
SELECT
    person_age,
    person_income,
    person_home_ownership,
    person_emp_length,
    loan_intent,
    loan_grade,
    loan_amnt,
    loan_int_rate,
    loan_status,
    loan_percent_income,
    cb_person_default_on_file,
    cb_person_cred_hist_length,
    COUNT(*) AS anzahl
FROM credit_risk
GROUP BY
    person_age,
    person_income,
    person_home_ownership,
    person_emp_length,
    loan_intent,
    loan_grade,
    loan_amnt,
    loan_int_rate,
    loan_status,
    loan_percent_income,
    cb_person_default_on_file,
    cb_person_cred_hist_length
HAVING COUNT(*) > 1
ORDER BY anzahl DESC;

-- Menge Duplikate ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Diese Abfrage ermittelt zusätzlich, wie viele doppelte Zeilen insgesamt vorliegen.
-- Beispiel: Wenn eine Kombination 3-mal vorkommt, zählen davon 2 als Dubletten.
SELECT SUM(anzahl - 1) AS anzahl_doppelte_zeilen
FROM (
    SELECT COUNT(*) AS anzahl
    FROM credit_risk
    GROUP BY
        person_age,
        person_income,
        person_home_ownership,
        person_emp_length,
        loan_intent,
        loan_grade,
        loan_amnt,
        loan_int_rate,
        loan_status,
        loan_percent_income,
        cb_person_default_on_file,
        cb_person_cred_hist_length
    HAVING COUNT(*) > 1
) AS dubletten;

-- Kategorien +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Diese drei Abfragen zeigen die Verteilungen der wichtigsten kategorialen Variablen.
-- Damit lässt sich erkennen, welche Ausprägungen es gibt und wie häufig sie vorkommen.

SELECT
    person_home_ownership,
    COUNT(*) AS anzahl
FROM credit_risk
GROUP BY person_home_ownership
ORDER BY anzahl DESC;

/*
RENT = Miete
OWN = Eigentum
MORTGAGE = Hypothek
OTHER = Sonstiges
*/

SELECT
    loan_intent,
    COUNT(*) AS anzahl
FROM credit_risk
GROUP BY loan_intent
ORDER BY anzahl DESC;

/*
EDUCATION = Ausbildung / Bildung
MEDICAL = Medizinische Ausgaben
VENTURE = Unternehmensgründung / Geschäftsvorhaben
PERSONAL = Persönliche Ausgaben
DEBTCONSOLIDATION = Schuldenkonsolidierung / Umschuldung
HOMEIMPROVEMENT = Wohnungs- bzw. Hausrenovierung
*/

SELECT
    loan_grade,
    COUNT(*) AS anzahl
FROM credit_risk
GROUP BY loan_grade
ORDER BY loan_grade;



-- 2. Data Cleaning / Bereinigung +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- In diesem Schritt wird eine bereinigte Arbeitstabelle erzeugt.
-- Die Originaltabelle bleibt unverändert, damit der ursprüngliche Datenbestand erhalten bleibt.

-- Tabelle ohne Dubletten anlegen +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Ich lege eine neue Tabelle an, in der vollständige Dubletten entfernt wurden.
DROP TABLE IF EXISTS credit_risk_clean;

CREATE TABLE credit_risk_clean AS
SELECT DISTINCT *
FROM credit_risk;

-- Zeilenanzahl danach ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Kontrolle, wie viele Zeilen der Originaldatensatz und die bereinigte Tabelle enthalten.
SELECT COUNT(*) AS original_zeilen
FROM credit_risk;

SELECT COUNT(*) AS bereinigte_zeilen
FROM credit_risk_clean;

-- Spalteninfos +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Für ausgewählte numerische Variablen ermittle ich Min, Max, Durchschnitt und Anzahl der NULL-Werte.
-- Damit erkenne ich früh potenzielle Probleme wie Extremwerte oder fehlende Angaben.
SELECT 
    'person_age' AS spalte,
    MIN(person_age) AS min_wert,
    MAX(person_age) AS max_wert,
    ROUND(AVG(person_age), 2) AS durchschnitt,
    SUM(CASE WHEN person_age IS NULL THEN 1 ELSE 0 END) AS null_werte
FROM credit_risk_clean
UNION ALL
SELECT 
    'person_income',
    MIN(person_income),
    MAX(person_income),
    ROUND(AVG(person_income), 2),
    SUM(CASE WHEN person_income IS NULL THEN 1 ELSE 0 END)
FROM credit_risk_clean
UNION ALL
SELECT 
    'person_emp_length',
    MIN(person_emp_length),
    MAX(person_emp_length),
    ROUND(AVG(person_emp_length), 2),
    SUM(CASE WHEN person_emp_length IS NULL THEN 1 ELSE 0 END)
FROM credit_risk_clean
UNION ALL
SELECT 
    'loan_amnt',
    MIN(loan_amnt),
    MAX(loan_amnt),
    ROUND(AVG(loan_amnt), 2),
    SUM(CASE WHEN loan_amnt IS NULL THEN 1 ELSE 0 END)
FROM credit_risk_clean
UNION ALL
SELECT 
    'loan_int_rate',
    MIN(loan_int_rate),
    MAX(loan_int_rate),
    ROUND(AVG(loan_int_rate), 2),
    SUM(CASE WHEN loan_int_rate IS NULL THEN 1 ELSE 0 END)
FROM credit_risk_clean
UNION ALL
SELECT 
    'loan_status',
    MIN(loan_status),
    MAX(loan_status),
    ROUND(AVG(loan_status), 2),
    SUM(CASE WHEN loan_status IS NULL THEN 1 ELSE 0 END)
FROM credit_risk_clean
UNION ALL
SELECT 
    'loan_percent_income',
    MIN(loan_percent_income),
    MAX(loan_percent_income),
    ROUND(AVG(loan_percent_income), 2),
    SUM(CASE WHEN loan_percent_income IS NULL THEN 1 ELSE 0 END)
FROM credit_risk_clean
UNION ALL
SELECT 
    'cb_person_cred_hist_length',
    MIN(cb_person_cred_hist_length),
    MAX(cb_person_cred_hist_length),
    ROUND(AVG(cb_person_cred_hist_length), 2),
    SUM(CASE WHEN cb_person_cred_hist_length IS NULL THEN 1 ELSE 0 END)
FROM credit_risk_clean;

-- Einträge mit Nullwerten ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Hier prüfe ich die Datensätze mit fehlenden Werten bei den zwei kritischsten Spalten:
-- loan_int_rate und person_emp_length.
SELECT *
FROM credit_risk_clean
WHERE loan_int_rate IS NULL
   OR person_emp_length IS NULL;

/*
NULL-Werte bei person_emp_length bleiben bestehen, da ein pauschales Ersetzen
(z. B. durch 0 oder Durchschnittswerte) die tatsächliche Verteilung verfälschen würde.
Die fehlenden Beschäftigungsdauern werden daher bewusst nicht künstlich imputiert.
*/

-- Ausreißer anzeigen +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Identifikation unplausibler Werte:
-- - Alter über 100 Jahre
-- - Beschäftigungsdauer über 60 Jahre
-- - Beschäftigungsdauer deutlich größer als plausibel zum Alter
SELECT *
FROM credit_risk_clean
WHERE person_age > 100
   OR person_emp_length > 60
   OR person_emp_length > person_age - 15;

-- Ausreißer: Personen älter als 100 löschen ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Alter über 100 Jahre wird als unplausibel bewertet und deshalb entfernt.
SET SQL_SAFE_UPDATES = 0;

DELETE FROM credit_risk_clean
WHERE person_age > 100;

SET SQL_SAFE_UPDATES = 1;

-- Ausreißer: Unplausible Werte bei person_emp_length auf NULL setzen +++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Unplausible Beschäftigungsdauern werden nicht gelöscht, sondern auf NULL gesetzt.
-- Dadurch bleiben die Datensätze erhalten, aber der unplausible Einzelwert wird neutralisiert.
SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET person_emp_length = NULL
WHERE person_emp_length > 60
   OR person_emp_length > person_age - 15;

SET SQL_SAFE_UPDATES = 1;

-- Min / Max / AVG Wert je loan_grade +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Vor der Imputation prüfe ich, wie sich die Zinssätze je Bonitätsklasse verteilen.
-- Das ist die Grundlage für das spätere Ersetzen fehlender loan_int_rate-Werte.
SELECT
    loan_grade,
    MIN(loan_int_rate) AS min_loan_int_rate,
    MAX(loan_int_rate) AS max_loan_int_rate,
    ROUND(AVG(loan_int_rate), 2) AS avg_loan_int_rate
FROM credit_risk_clean
WHERE loan_int_rate IS NOT NULL
GROUP BY loan_grade
ORDER BY loan_grade;

-- Median je loan_grade berechnen und fehlende loan_int_rate-Werte ersetzen +++++++++++++++++++++++++++++++++++++++++++++++++++
-- Fehlende Zinssätze werden nicht pauschal ersetzt, sondern gruppenspezifisch.
-- Ich ersetze sie je loan_grade durch den Median, weil dieser robuster gegenüber Ausreißern ist als der Mittelwert.
SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean c
JOIN (
    SELECT
        loan_grade,
        ROUND(AVG(loan_int_rate), 2) AS median_loan_int_rate
    FROM (
        SELECT
            loan_grade,
            loan_int_rate,
            ROW_NUMBER() OVER (PARTITION BY loan_grade ORDER BY loan_int_rate) AS rn,
            COUNT(*) OVER (PARTITION BY loan_grade) AS cnt
        FROM credit_risk_clean
        WHERE loan_int_rate IS NOT NULL
    ) ranked
    WHERE rn IN (FLOOR((cnt + 1) / 2), FLOOR((cnt + 2) / 2))
    GROUP BY loan_grade
) medians
    ON c.loan_grade = medians.loan_grade
SET c.loan_int_rate = medians.median_loan_int_rate
WHERE c.loan_int_rate IS NULL;

SET SQL_SAFE_UPDATES = 1;

-- Kontrolle: Verbleibende NULL-Werte bei loan_int_rate +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Nach der Imputation prüfe ich, ob noch fehlende Zinssätze vorhanden sind.
SELECT
    loan_grade,
    SUM(CASE WHEN loan_int_rate IS NULL THEN 1 ELSE 0 END) AS verbleibende_nullwerte
FROM credit_risk_clean
GROUP BY loan_grade
ORDER BY loan_grade;



-- 3. Plausibilitätsprüfungen und Missstände ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- In diesem Block prüfe ich, ob die bisherigen Vergabeentscheidungen inhaltlich plausibel erscheinen.
-- Dazu gehören u. a. unplausible Belastungsquoten und besonders riskante Kreditvergaben.

-- Plausibilitätsprüfung: Manuelle Berechnung des Kreditanteils am Einkommen ++++++++++++++++++++++++++++++++++++++++++++++++++
-- Ich berechne den Kreditanteil am Einkommen selbst nach:
-- loan_amnt / person_income
-- Dadurch kann ich die Originalspalte loan_percent_income kontrollieren.
ALTER TABLE credit_risk_clean
ADD COLUMN loan_to_income_percent DOUBLE;

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET loan_to_income_percent = ROUND((loan_amnt / person_income), 2)
WHERE loan_amnt IS NOT NULL
  AND person_income IS NOT NULL
  AND person_income <> 0;

SET SQL_SAFE_UPDATES = 1;

-- Plausibilitätsprüfung: Differenz zwischen gespeichertem und berechnetem Kreditanteil +++++++++++++++++++++++++++++++++++++++
-- Hier berechne ich die Abweichung zwischen der Originalspalte und meiner manuellen Berechnung.
ALTER TABLE credit_risk_clean
ADD COLUMN percent_difference DOUBLE;

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET percent_difference = ROUND(loan_percent_income - loan_to_income_percent, 2)
WHERE loan_percent_income IS NOT NULL
  AND loan_to_income_percent IS NOT NULL;

SET SQL_SAFE_UPDATES = 1;

-- Kontrolle der Plausibilitätsprüfung ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Diese Kontrolle zeigt, ob und in welchem Ausmaß Unterschiede auftreten.
SELECT
    loan_amnt,
    person_income,
    loan_percent_income,
    loan_to_income_percent,
    percent_difference
FROM credit_risk_clean
ORDER BY percent_difference
LIMIT 20;

/*
Es zeigen sich Differenzen zwischen loan_percent_income und loan_to_income_percent.
Aufgrund der manuellen und nachvollziehbaren Berechnung wird loan_to_income_percent
für alle weiteren Analysen, Missstandsprüfungen und Scoring-Logiken verwendet.
*/

-- 4. Analyse der Ausfallraten ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Nachdem der Datensatz bereinigt wurde, untersuche ich systematisch,
-- welche Merkmale besonders stark mit Kreditausfällen zusammenhängen.

-- Ausfallrate berechnen ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Zunächst ermittle ich die Gesamtausfallrate als Referenzwert für den gesamten Datensatz.
SELECT
    COUNT(*) AS gesamtanzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_kreditausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean;

-- person_income: Ausfallrate in kumulativen Einkommensgruppen ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Einkommen ist ein zentraler Risikofaktor.
-- Ich bilde dafür inhaltlich sinnvolle Einkommensklassen, die später auch im Scoring wieder aufgegriffen werden.
SELECT
    person_income_group,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM (
    SELECT
        loan_status,
        CASE
            WHEN person_income < 20000 THEN '<20000'
            WHEN person_income < 40000 THEN '<40000'
            WHEN person_income < 60000 THEN '<60000'
            WHEN person_income < 100000 THEN '<100000'
            ELSE '>=100000'
        END AS person_income_group
    FROM credit_risk_clean
    WHERE person_income IS NOT NULL
) AS grouped_data
GROUP BY person_income_group
ORDER BY
    CASE
        WHEN person_income_group = '<20000' THEN 1
        WHEN person_income_group = '<40000' THEN 2
        WHEN person_income_group = '<60000' THEN 3
        WHEN person_income_group = '<100000' THEN 4
        ELSE 5
    END;

-- person_home_ownership: Ausfallrate je Kategorie ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Prüfung, ob die Wohnsituation mit unterschiedlichen Ausfallraten einhergeht.
SELECT
    person_home_ownership,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY person_home_ownership
ORDER BY ausfallquote_prozent DESC;

-- loan_intent: Ausfallrate je Kategorie ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Untersuchung, ob sich die Ausfallquote je nach Verwendungszweck des Kredits unterscheidet.
SELECT
    loan_intent,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY loan_intent
ORDER BY ausfallquote_prozent DESC;

-- loan_grade: Ausfallrate je Bonitätsbewertung +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Diese Abfrage zeigt, ob die ursprünglichen Loan Grades tatsächlich mit dem Ausfallrisiko zusammenhängen.
SELECT
    loan_grade,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY loan_grade
ORDER BY loan_grade;

-- loan_amnt: Ausfallrate in 10.000er-Schritten +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Analyse, ob höhere Kreditsummen häufiger mit Ausfällen verbunden sind.
SELECT
    CONCAT(bucket_start, '-', bucket_start + 9999) AS loan_amnt_group,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM (
    SELECT
        FLOOR(loan_amnt / 10000) * 10000 AS bucket_start,
        loan_status
    FROM credit_risk_clean
    WHERE loan_amnt IS NOT NULL
) AS grouped_data
GROUP BY bucket_start
ORDER BY bucket_start;

-- loan_int_rate: Ausfallrate in 5er-Schritten ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Zinsgruppen zeigen, ob steigende Zinssätze mit höherem Ausfallrisiko einhergehen.
SELECT
    CONCAT(ROUND(bucket_start, 2), '% - ', ROUND(bucket_start + 4.99, 2), '%') AS loan_int_rate_group,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM (
    SELECT
        FLOOR(loan_int_rate / 5) * 5 AS bucket_start,
        loan_status
    FROM credit_risk_clean
    WHERE loan_int_rate IS NOT NULL
) AS grouped_data
GROUP BY bucket_start
ORDER BY bucket_start;

-- cb_person_default_on_file: Ausfallrate je Kategorie ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Frühere Zahlungsausfälle gelten als sehr starker Risikofaktor und werden deshalb separat geprüft.
SELECT
    cb_person_default_on_file,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY cb_person_default_on_file
ORDER BY ausfallquote_prozent DESC;

-- loan_to_income_percent: Ausfallquote in 5 Risikoklassen anzeigen +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Die manuell berechnete Belastungsquote wird in fünf Stufen untersucht.
-- Diese Einteilung ist später Grundlage für den Loan-to-Income-Score.
SELECT
    loan_to_income_group,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM (
    SELECT
        CASE
            WHEN loan_to_income_percent < 0.10 THEN '<10%'
            WHEN loan_to_income_percent < 0.20 THEN '<20%'
            WHEN loan_to_income_percent < 0.30 THEN '<30%'
            WHEN loan_to_income_percent < 0.40 THEN '<40%'
            ELSE '>=40%'
        END AS loan_to_income_group,
        loan_status
    FROM credit_risk_clean
    WHERE loan_to_income_percent IS NOT NULL
) AS grouped_data
GROUP BY loan_to_income_group
ORDER BY
    CASE
        WHEN loan_to_income_group = '<10%' THEN 1
        WHEN loan_to_income_group = '<20%' THEN 2
        WHEN loan_to_income_group = '<30%' THEN 3
        WHEN loan_to_income_group = '<40%' THEN 4
        ELSE 5
    END;



-- 5. Feature Engineering / Scorecards ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Aus den vorher identifizierten Risikomustern leite ich nun einzelne Score-Komponenten ab.
-- Hohe Punktzahl = geringeres Risiko, niedrige Punktzahl = höheres Risiko.

-- Neue Spalte für Einkommens-Score +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Einkommen wird in fünf Gruppen mit ansteigender Punktzahl überführt.
ALTER TABLE credit_risk_clean
ADD COLUMN income_score INT;

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET income_score = CASE
    WHEN person_income < 20000 THEN 1
    WHEN person_income < 40000 THEN 6
    WHEN person_income < 60000 THEN 8
    WHEN person_income < 100000 THEN 9
    WHEN person_income >= 100000 THEN 10
    ELSE 0
END;

SET SQL_SAFE_UPDATES = 1;

-- Neue Spalte für Home-Ownership-Score +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Wohnsituation wird anhand der beobachteten Ausfallraten bewertet.
ALTER TABLE credit_risk_clean
ADD COLUMN home_ownership_score INT;

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET home_ownership_score = CASE
    WHEN person_home_ownership = 'OWN' THEN 10
    WHEN person_home_ownership = 'MORTGAGE' THEN 7
    WHEN person_home_ownership = 'OTHER' THEN 2
    WHEN person_home_ownership = 'RENT' THEN 2
    ELSE 0
END;

SET SQL_SAFE_UPDATES = 1;

-- Neue Spalte für Loan-Intent-Score ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Verwendungszwecke mit höheren Ausfallraten erhalten niedrigere Punkte.
ALTER TABLE credit_risk_clean
ADD COLUMN loan_intent_score INT;

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET loan_intent_score = CASE
    WHEN loan_intent = 'DEBTCONSOLIDATION' THEN 2
    WHEN loan_intent = 'MEDICAL' THEN 4
    WHEN loan_intent = 'HOMEIMPROVEMENT' THEN 4
    WHEN loan_intent = 'PERSONAL' THEN 6
    WHEN loan_intent = 'EDUCATION' THEN 8
    WHEN loan_intent = 'VENTURE' THEN 10
    ELSE 0
END;

SET SQL_SAFE_UPDATES = 1;

-- Neue Spalte für Loan-Grade-Score +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Die ursprünglichen Loan Grades werden in ein Punktesystem überführt.
ALTER TABLE credit_risk_clean
ADD COLUMN loan_grade_score INT;

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET loan_grade_score = CASE
    WHEN loan_grade = 'A' THEN 10
    WHEN loan_grade = 'B' THEN 8
    WHEN loan_grade = 'C' THEN 7
    WHEN loan_grade = 'D' THEN 4
    WHEN loan_grade = 'E' THEN 3
    WHEN loan_grade = 'F' THEN 2
    WHEN loan_grade = 'G' THEN 0
    ELSE 0
END;

SET SQL_SAFE_UPDATES = 1;

-- Neue Spalte für Loan-Amount-Score ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Auch die Kreditsumme wird anhand der beobachteten Ausfallraten bepunktet.
ALTER TABLE credit_risk_clean
ADD COLUMN loan_amount_score INT;

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET loan_amount_score = CASE
    WHEN loan_amnt BETWEEN 0 AND 9999 THEN 10
    WHEN loan_amnt BETWEEN 10000 AND 19999 THEN 8
    WHEN loan_amnt BETWEEN 20000 AND 29999 THEN 6
    WHEN loan_amnt BETWEEN 30000 AND 39999 THEN 5
    ELSE 0
END;

SET SQL_SAFE_UPDATES = 1;

-- Neue Spalte für Loan-Interest-Rate-Score +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Höhere Zinssätze spiegeln im Datensatz ein höheres Ausfallrisiko wider und erhalten entsprechend weniger Punkte.
ALTER TABLE credit_risk_clean
ADD COLUMN loan_int_rate_score INT;

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET loan_int_rate_score = CASE
    WHEN loan_int_rate >= 5 AND loan_int_rate < 10 THEN 10
    WHEN loan_int_rate >= 10 AND loan_int_rate < 15 THEN 7
    WHEN loan_int_rate >= 15 AND loan_int_rate < 20 THEN 4
    WHEN loan_int_rate >= 20 AND loan_int_rate < 25 THEN 1
    ELSE 0
END;

SET SQL_SAFE_UPDATES = 1;

-- Neue Spalte für Previous-Default-Score +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Frühere Zahlungsausfälle sind ein starker negativer Indikator.
ALTER TABLE credit_risk_clean
ADD COLUMN default_history_score INT;

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET default_history_score = CASE
    WHEN cb_person_default_on_file = 'N' THEN 10
    ELSE 0
END;

SET SQL_SAFE_UPDATES = 1;

-- Neue Spalte für Loan-to-Income-Score +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Die manuell berechnete Belastungsquote wird in Score-Punkte übersetzt.
ALTER TABLE credit_risk_clean
ADD COLUMN loan_to_income_score INT;

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET loan_to_income_score = CASE
    WHEN loan_to_income_percent < 0.10 THEN 10
    WHEN loan_to_income_percent < 0.20 THEN 9
    WHEN loan_to_income_percent < 0.30 THEN 8
    WHEN loan_to_income_percent < 0.40 THEN 4
    WHEN loan_to_income_percent >= 0.40 THEN 2
    ELSE 0
END;

SET SQL_SAFE_UPDATES = 1;



-- 6. Kontrollabfragen der Score-Spalten ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Jede Score-Komponente wird direkt danach kontrolliert.
-- Ziel: Prüfen, ob die vergebenen Punktwerte in einer plausiblen Beziehung zur Ausfallrate stehen.

-- Kontrollabfrage für Einkommens-Score +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
SELECT
    income_score,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY income_score
ORDER BY income_score;

-- Kontrollabfrage für Home-Ownership-Score +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
SELECT
    home_ownership_score,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY home_ownership_score
ORDER BY home_ownership_score;

-- Kontrollabfrage für Loan-Intent-Score ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
SELECT
    loan_intent_score,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY loan_intent_score
ORDER BY loan_intent_score;

-- Kontrollabfrage für Loan-Grade-Score +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
SELECT
    loan_grade_score,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY loan_grade_score
ORDER BY loan_grade_score;

-- Kontrollabfrage für Loan-Amount-Score ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
SELECT
    loan_amount_score,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY loan_amount_score
ORDER BY loan_amount_score;

-- Kontrollabfrage für Loan-Int-Rate-Score ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
SELECT
    loan_int_rate_score,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY loan_int_rate_score
ORDER BY loan_int_rate_score;

-- Kontrollabfrage für Previous-Default-Score +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
SELECT
    default_history_score,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY default_history_score
ORDER BY default_history_score;

-- Kontrollabfrage für Loan-to-Income-Score +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
SELECT
    loan_to_income_score,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY loan_to_income_score
ORDER BY loan_to_income_score;



-- 7. Gesamtscore und gewichteter Gesamtscore +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Im nächsten Schritt führe ich die Einzel-Scores zu einem Gesamtscore zusammen.
-- Zusätzlich baue ich einen gewichteten Gesamtscore, bei dem wichtige Risikotreiber stärker zählen.

-- Neue Spalte für Gesamtscore aus allen Score-Spalten ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Einfacher Gesamtscore: alle Score-Komponenten werden ungewichtet addiert.
ALTER TABLE credit_risk_clean
ADD COLUMN total_score INT;

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET total_score =
    COALESCE(income_score, 0) +
    COALESCE(home_ownership_score, 0) +
    COALESCE(loan_intent_score, 0) +
    COALESCE(loan_grade_score, 0) +
    COALESCE(loan_amount_score, 0) +
    COALESCE(loan_int_rate_score, 0) +
    COALESCE(default_history_score, 0) +
    COALESCE(loan_to_income_score, 0);

SET SQL_SAFE_UPDATES = 1;

-- Kontrollabfrage für Gesamtscore in 5er-Schritten +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Kontrolle, ob auch der Gesamtscore in sinnvollen Gruppen mit der Ausfallrate zusammenhängt.
SELECT
    CONCAT(bucket_start, '-', bucket_start + 4) AS total_score_group,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM (
    SELECT
        FLOOR(total_score / 5) * 5 AS bucket_start,
        loan_status
    FROM credit_risk_clean
    WHERE total_score IS NOT NULL
) AS grouped_data
GROUP BY bucket_start
ORDER BY bucket_start;

-- Neue Spalte für gewichteten Gesamtscore ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Im gewichteten Score werden besonders aussagekräftige Variablen stärker berücksichtigt.
-- Gewichtung *2:
-- income_score, loan_grade_score, loan_int_rate_score, loan_to_income_score
ALTER TABLE credit_risk_clean
ADD COLUMN total_score_weighted INT;

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET total_score_weighted =
    COALESCE(income_score, 0) * 2 +
    COALESCE(home_ownership_score, 0) * 1 +
    COALESCE(loan_intent_score, 0) * 1 +
    COALESCE(loan_grade_score, 0) * 1 +
    COALESCE(loan_amount_score, 0) * 1 +
    COALESCE(loan_int_rate_score, 0) * 2 +
    COALESCE(default_history_score, 0) * 1 +
    COALESCE(loan_to_income_score, 0) * 2;

SET SQL_SAFE_UPDATES = 1;

-- Kontrollabfrage für gewichteten Gesamtscore in 10er-Schritten ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Diese Auswertung dient als Grundlage für die spätere Einteilung in neue Loan Grades und Risikogruppen.
SELECT
    CONCAT(bucket_start, '-', bucket_start + 9) AS total_score_group,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    SUM(CASE WHEN loan_status = 0 THEN 1 ELSE 0 END) AS anzahl_nicht_ausgefallen,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM (
    SELECT
        FLOOR(total_score_weighted / 10) * 10 AS bucket_start,
        loan_status
    FROM credit_risk_clean
    WHERE total_score_weighted IS NOT NULL
) AS grouped_data
GROUP BY bucket_start
ORDER BY bucket_start;



-- 8. Regelbasierte Risiko-Klassifikation +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Basierend auf dem gewichteten Gesamtscore leite ich nun neue Loan Grades
-- und drei übergeordnete Risikokategorien ab.

-- Neue Spalte für Loan Grade auf Basis des gewichteten Gesamtscores ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Der gewichtete Score wird in neue Loan Grades A bis G übersetzt.
ALTER TABLE credit_risk_clean
ADD COLUMN new_loan_grade VARCHAR(2);

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET new_loan_grade = CASE
    WHEN total_score_weighted >= 110 THEN 'A'
    WHEN total_score_weighted >= 100 THEN 'B'
    WHEN total_score_weighted >= 90 THEN 'C'
    WHEN total_score_weighted >= 80 THEN 'D'
    WHEN total_score_weighted >= 70 THEN 'E'
    WHEN total_score_weighted >= 60 THEN 'F'
    ELSE 'G'
END
WHERE total_score_weighted IS NOT NULL;

SET SQL_SAFE_UPDATES = 1;

-- Kontrollabfrage für neue Loan Grades +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Hier prüfe ich, ob die neuen Grades eine sinnvolle Trennschärfe zeigen.
SELECT
    new_loan_grade,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    SUM(CASE WHEN loan_status = 0 THEN 1 ELSE 0 END) AS anzahl_nicht_ausgefallen,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY new_loan_grade
ORDER BY new_loan_grade;

-- Vergleich alter und neuer Loan Grades ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Vergleich zwischen ursprünglicher Einstufung und neuem datenbasiertem Grade.
SELECT
    loan_grade AS alter_loan_grade,
    new_loan_grade,
    COUNT(*) AS anzahl_kredite
FROM credit_risk_clean
GROUP BY loan_grade, new_loan_grade
ORDER BY loan_grade, new_loan_grade;

-- Vergleich der Mengen je Bonitätsbewertung: alt vs. neu +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
SELECT
    grades.loan_grade,
    COALESCE(alt.anzahl_alt, 0) AS alt,
    COALESCE(neu.anzahl_neu, 0) AS neu
FROM (
    SELECT 'A' AS loan_grade
    UNION ALL SELECT 'B'
    UNION ALL SELECT 'C'
    UNION ALL SELECT 'D'
    UNION ALL SELECT 'E'
    UNION ALL SELECT 'F'
    UNION ALL SELECT 'G'
) AS grades
LEFT JOIN (
    SELECT
        loan_grade,
        COUNT(*) AS anzahl_alt
    FROM credit_risk_clean
    GROUP BY loan_grade
) AS alt
    ON grades.loan_grade = alt.loan_grade
LEFT JOIN (
    SELECT
        new_loan_grade AS loan_grade,
        COUNT(*) AS anzahl_neu
    FROM credit_risk_clean
    GROUP BY new_loan_grade
) AS neu
    ON grades.loan_grade = neu.loan_grade
ORDER BY grades.loan_grade;


-- Anzahl der Auf- und Abstufungen sowie deren Stufenunterschied +++++++++++++++++++++++++++++++++++++++++++++++++++
SELECT
    bewegung,
    COUNT(*) AS anzahl_kreditnehmer,
    SUM(anzahl_stufen) AS anzahl_stufen
FROM (
    SELECT
        loan_grade,
        new_loan_grade,
        CASE
            WHEN
                CASE loan_grade
                    WHEN 'A' THEN 1
                    WHEN 'B' THEN 2
                    WHEN 'C' THEN 3
                    WHEN 'D' THEN 4
                    WHEN 'E' THEN 5
                    WHEN 'F' THEN 6
                    WHEN 'G' THEN 7
                END
                <
                CASE new_loan_grade
                    WHEN 'A' THEN 1
                    WHEN 'B' THEN 2
                    WHEN 'C' THEN 3
                    WHEN 'D' THEN 4
                    WHEN 'E' THEN 5
                    WHEN 'F' THEN 6
                    WHEN 'G' THEN 7
                END
            THEN 'Abstufung'

            WHEN
                CASE loan_grade
                    WHEN 'A' THEN 1
                    WHEN 'B' THEN 2
                    WHEN 'C' THEN 3
                    WHEN 'D' THEN 4
                    WHEN 'E' THEN 5
                    WHEN 'F' THEN 6
                    WHEN 'G' THEN 7
                END
                >
                CASE new_loan_grade
                    WHEN 'A' THEN 1
                    WHEN 'B' THEN 2
                    WHEN 'C' THEN 3
                    WHEN 'D' THEN 4
                    WHEN 'E' THEN 5
                    WHEN 'F' THEN 6
                    WHEN 'G' THEN 7
                END
            THEN 'Aufstufung'

            ELSE 'Unverändert'
        END AS bewegung,

        ABS(
            CASE loan_grade
                WHEN 'A' THEN 1
                WHEN 'B' THEN 2
                WHEN 'C' THEN 3
                WHEN 'D' THEN 4
                WHEN 'E' THEN 5
                WHEN 'F' THEN 6
                WHEN 'G' THEN 7
            END
            -
            CASE new_loan_grade
                WHEN 'A' THEN 1
                WHEN 'B' THEN 2
                WHEN 'C' THEN 3
                WHEN 'D' THEN 4
                WHEN 'E' THEN 5
                WHEN 'F' THEN 6
                WHEN 'G' THEN 7
            END
        ) AS anzahl_stufen
    FROM credit_risk_clean
    WHERE loan_grade IS NOT NULL
      AND new_loan_grade IS NOT NULL
) AS grade_changes
WHERE bewegung IN ('Aufstufung', 'Abstufung')
GROUP BY bewegung
ORDER BY
    CASE
        WHEN bewegung = 'Aufstufung' THEN 1
        WHEN bewegung = 'Abstufung' THEN 2
        ELSE 3
    END;

-- Einteilung des gewichteten Gesamtscores in 3 Risikogruppen +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Vor dem Anlegen der Spalte prüfe ich die geplante Dreiteilung zunächst als temporäre Auswertung.
SELECT
    risiko_kategorie,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    SUM(CASE WHEN loan_status = 0 THEN 1 ELSE 0 END) AS anzahl_nicht_ausgefallen,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM (
    SELECT
        loan_status,
        CASE
            WHEN total_score_weighted < 70 THEN 'Hohes Risiko'
            WHEN total_score_weighted BETWEEN 70 AND 89 THEN 'Mittleres Risiko'
            ELSE 'Niedriges Risiko'
        END AS risiko_kategorie
    FROM credit_risk_clean
    WHERE total_score_weighted IS NOT NULL
) AS gruppiert
GROUP BY risiko_kategorie
ORDER BY
    CASE
        WHEN risiko_kategorie = 'Hohes Risiko' THEN 1
        WHEN risiko_kategorie = 'Mittleres Risiko' THEN 2
        ELSE 3
    END;

-- Neue Spalte für Risikokategorie auf Basis des gewichteten Gesamtscores +++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Die Risikokategorie wird dauerhaft in die bereinigte Tabelle geschrieben.
ALTER TABLE credit_risk_clean
ADD COLUMN risiko_kategorie VARCHAR(20);

SET SQL_SAFE_UPDATES = 0;

UPDATE credit_risk_clean
SET risiko_kategorie = CASE
    WHEN total_score_weighted < 70 THEN 'Hohes Risiko'
    WHEN total_score_weighted BETWEEN 70 AND 89 THEN 'Mittleres Risiko'
    ELSE 'Niedriges Risiko'
END
WHERE total_score_weighted IS NOT NULL;

SET SQL_SAFE_UPDATES = 1;

-- Kontrollabfrage für gespeicherte Risikokategorie +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Kontrolle der final gespeicherten Risikokategorie.
SELECT
    risiko_kategorie,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    SUM(CASE WHEN loan_status = 0 THEN 1 ELSE 0 END) AS anzahl_nicht_ausgefallen,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
GROUP BY risiko_kategorie
ORDER BY
    CASE
        WHEN risiko_kategorie = 'Hohes Risiko' THEN 1
        WHEN risiko_kategorie = 'Mittleres Risiko' THEN 2
        ELSE 3
    END;

-- Vermeidbare Ausfälle bei Ablehnung der Hochrisiko-Gruppe +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Diese Auswertung zeigt, wie viele Ausfälle vermeidbar gewesen wären,
-- wenn Kredite der Hochrisiko-Gruppe nicht vergeben worden wären.
SELECT
    COUNT(*) AS abgelehnte_hochrisiko_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS vermiedene_ausfaelle,
    SUM(CASE WHEN loan_status = 0 THEN 1 ELSE 0 END) AS entgangene_gute_kredite,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_in_abgelehnter_gruppe
FROM credit_risk_clean
WHERE risiko_kategorie = 'Hohes Risiko';

-- Vergleich der Ausfallrate: Gesamtdatensatz vs. ohne hohe Risikogruppe ++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Dies ist eine der zentralen Management-Abfragen:
-- Wie stark würde die Gesamtausfallrate sinken, wenn Hochrisiko-Fälle ausgeschlossen würden?
SELECT
    'Gesamtdatensatz' AS szenario,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    SUM(CASE WHEN loan_status = 0 THEN 1 ELSE 0 END) AS anzahl_nicht_ausgefallen,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean

UNION ALL

SELECT
    'Ohne hohe Risikogruppe' AS szenario,
    COUNT(*) AS anzahl_kredite,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS anzahl_ausfaelle,
    SUM(CASE WHEN loan_status = 0 THEN 1 ELSE 0 END) AS anzahl_nicht_ausgefallen,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS ausfallquote_prozent
FROM credit_risk_clean
WHERE risiko_kategorie <> 'Hohes Risiko';



-- 9. Missstände mit finalen Projektspalten prüfen ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Diese Abfragen nutzen bewusst die final abgeleiteten Projektspalten
-- new_loan_grade und risiko_kategorie und stehen deshalb erst nach Block 8.

-- Kredite mit sehr hohem Risiko, die trotzdem vergeben wurden ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
SELECT
    person_income,
    loan_amnt,
    loan_grade,
    loan_int_rate,
    loan_to_income_percent,
    loan_status,
    new_loan_grade,
    risiko_kategorie,
    person_home_ownership,
    loan_intent,
    cb_person_default_on_file,
    total_score_weighted
FROM credit_risk_clean
WHERE risiko_kategorie = 'Hohes Risiko'
  AND loan_status = 1
ORDER BY loan_to_income_percent DESC, person_income ASC;

-- Besonders auffällige A/B-Loan-Grades trotz extrem riskantem Profil +++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Hier suche ich nach ursprünglich guten Bonitätsklassen (A/B), die aus fachlicher Sicht
-- ein stark auffälliges Risikoprofil aufweisen.
SELECT
    person_income,
    loan_amnt,
    loan_int_rate,
    loan_grade,
    loan_to_income_percent,
    cb_person_default_on_file,
    loan_status,
    new_loan_grade,
    risiko_kategorie
FROM credit_risk_clean
WHERE loan_grade IN ('A', 'B')
  AND (loan_to_income_percent >= 0.30
       AND person_income < 20000
       AND loan_int_rate >= 10)
ORDER BY loan_grade, loan_to_income_percent DESC, person_income ASC;

-- Anzahl und Ausfallrate auffälliger A/B-Grades ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Diese Abfrage verdichtet die vorherige Selektion und zeigt, wie viele dieser Fälle tatsächlich ausfallen.
SELECT 
    loan_grade,
    COUNT(*) AS auffaellige_faelle,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS gescheiterte_kredite,
    SUM(CASE WHEN loan_status = 0 THEN 1 ELSE 0 END) AS nicht_gescheiterte_kredite,
    ROUND(
        SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
    ) AS anteil_gescheitert_prozent
FROM credit_risk_clean
WHERE loan_grade IN ('A', 'B')
  AND (loan_to_income_percent >= 0.30
       AND person_income < 20000
       AND loan_int_rate >= 10)
GROUP BY loan_grade
ORDER BY loan_grade;



-- 10. Finale Prüf- und Übersichtsabfragen ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- Abschließende Gesamtübersicht der bereinigten und erweiterten Projekttabelle.

-- SELECT * aus der bereinigten Tabelle zur Gesamtübersicht +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
SELECT * FROM credit_risk_clean;
