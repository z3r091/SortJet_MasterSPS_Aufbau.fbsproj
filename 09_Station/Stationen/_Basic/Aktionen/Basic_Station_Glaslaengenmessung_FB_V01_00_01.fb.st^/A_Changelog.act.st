(* METADATA
{
	"v3Meta": {
		"objectGuid": "e0d8491b-fa97-45b2-8544-e7915b3a0f17"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-03 - V01_00_01: Daniel Vogelsang
  - Doppelte Hubrahmen-Fehlerbehandlung in STEP_210_E entfernt (wird vor dem CASE bereits fuer alle Schritte ausgewertet)
  - Aktion Eingaenge neu: Auswertung von Anschlag, Hubrahmen, Sensoren und Glastyp aus dem Body ausgelagert
  - Aktion Fehlerbehandlung neu: Fehlerabfragen vor dem CASE aus dem Body ausgelagert
  - Zugriffe auf Anschlag und Hubrahmen mit __ISVALIDREF abgesichert (blMitAnschlag, blMitHubrahmen in Eingaenge)
*)
END_ACTION