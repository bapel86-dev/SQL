# Kreditrisikoanalyse mit SQL

## Projektüberblick
Dieses Projekt analysiert einen Kreditrisiko-Datensatz mit rund 32.500 Konsumentenkrediten. Ziel ist es, Auffälligkeiten in der bisherigen Kreditvergabe aufzudecken, relevante Risikotreiber zu identifizieren und ein eigenes datenbasiertes Scoring-Modell zu entwickeln.

Die Analyse wurde im Rahmen eines Abschlussprojekts im Modul Datenbanken und SQL durchgeführt.

---

## Datensatz
Der Datensatz enthält Informationen zu Kreditnehmern, vergebenen Krediten und historischen Ausfallereignissen.

Enthaltene Merkmale:
- Alter des Kreditnehmers
- Jahreseinkommen
- Wohnsituation
- Beschäftigungsdauer
- Kreditverwendungszweck
- ursprünglicher Loan Grade
- Kredithöhe
- Zinssatz
- Kreditstatus
- Kreditbelastung im Verhältnis zum Einkommen
- frühere Zahlungsausfälle
- Länge der Kredithistorie

---

## Analyseziele
- Aufdeckung von Missständen und Auffälligkeiten in der Kreditvergabe
- Prüfung der Datenqualität
- Analyse von Ausfallraten und Risikomustern
- Identifikation zentraler Risikotreiber
- Entwicklung eines gewichteten Scoring-Modells
- Einteilung der Kreditnehmer in Risikogruppen
- Ableitung neuer Loan Grades
- Vergleich der ursprünglichen und neuen Kreditbewertungen

---

## Vorgehen
- Explorative Datenanalyse mit SQL
- Prüfung von Datentypen, Zeilenanzahl und Kategorien
- Entfernung vollständiger Duplikate
- Bereinigung unplausibler Ausreißer
- Behandlung fehlender Werte
- Neuberechnung der Kreditbelastung
- Analyse von Ausfallraten nach relevanten Merkmalen
- Entwicklung einzelner Score-Komponenten
- Gewichtung zentraler Risikofaktoren
- Berechnung eines gewichteten Gesamtscores
- Ableitung neuer Loan Grades und Risikokategorien

---

## Zentrale Erkenntnisse
- Die Gesamtausfallrate lag bei rund 22 %
- Einkommen, Zinssatz, Kreditbelastung und ursprünglicher Loan Grade zeigten besonders starke Zusammenhänge mit Kreditausfällen
- Einige Kreditnehmer wurden im bestehenden System zu optimistisch bewertet
- Auffällige Fälle zeigten Kombinationen aus niedrigen Einkommen, hoher Kreditbelastung und erhöhten Zinssätzen
- Das neue Scoring-Modell trennt Risikogruppen nachvollziehbarer und ermöglicht eine strengere Bewertung
- Die Analyse liefert eine Grundlage zur Verbesserung der Kreditüberwachung und Kreditvergabepraxis

---

## Verwendete Technologien
- SQL
- MySQL
- MySQL Workbench
- PowerPoint

---

## Projektstruktur
- SQL-Skript mit vollständiger Analyse, Datenbereinigung und Scoring-Logik
- PowerPoint-Präsentation mit Vorgehen, Ergebnissen und Management-Fazit

---

## Hinweis
Das Projekt dient der datenanalytischen Untersuchung historischer Kreditdaten. Das entwickelte Scoring-Modell ist regelbasiert und zeigt, wie SQL zur Risikobewertung und Entscheidungsunterstützung eingesetzt werden kann.
