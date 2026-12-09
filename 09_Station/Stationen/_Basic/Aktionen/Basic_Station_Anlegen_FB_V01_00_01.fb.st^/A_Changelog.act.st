(* METADATA
{
	"v3Meta": {
		"objectGuid": "1e1692d1-e899-41ed-8f67-8b465c530890"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-03 - V01_00_01: Daniel Vogelsang
  - Doppelte Hubrahmen-Fehlerbehandlung in STEP_30_E und STEP_100_E entfernt (wird vor dem CASE bereits fuer alle Schritte ausgewertet)
  - Aktion Eingaenge neu: Auswertung von Anschlag, Hubrahmen, Sensoren und Glastyp aus dem Body ausgelagert
  - Zugriffe auf Messachse, Anschlag und Hubrahmen mit __ISVALIDREF abgesichert (blMitMessachse, blMitAnschlag, blMitHubrahmen
    und blMessachseFertig in Eingaenge)
  - Drosselklappe in STEP_900_E schliessen
  - STEP_10_E: Begrenzung der Zielposition Messachse auf rpMaxPosition entfernt (macht jetzt Messachse_FB.Positionieren zentral)
  - Aktion Fehlerbehandlung neu: Fehlerabfragen vor dem CASE aus dem Body ausgelagert
*)
END_ACTION