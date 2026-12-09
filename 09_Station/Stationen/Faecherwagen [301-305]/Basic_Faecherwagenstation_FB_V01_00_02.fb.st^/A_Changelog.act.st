(* METADATA
{
	"v3Meta": {
		"objectGuid": "929bf022-d5bd-484d-b38d-56fc386ae04b"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-03 - V01_00_01: Daniel Vogelsang
  - Neue Konstante cZEIT_WARTEN_AUF_GEGENTRANSPORT (120 s) und Timer tonlWartenAufGegentransport fuer die Verriegelung
    von Ein- und Austransport in den Varianten

- 2026-12-04 - V01_00_02: Daniel Vogelsang
  - Rolltor: BasisStationsParameter.wFehlerNummer wird bei den Fehlern Rolltor oeffnen / schliessen mit wpFehlerNr gesetzt
    (Anzeige Visu / SystemCheck / Hinweis im Handbetrieb, gilt fuer alle Faecherwagen-Varianten)
*)
END_ACTION