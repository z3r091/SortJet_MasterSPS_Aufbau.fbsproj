(* METADATA
{
	"v3Meta": {
		"objectGuid": "a4b7f11d-2b00-4380-a9cf-e469f043ec9e"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-07 - V01_00_01: Daniel Vogelsang
  - Hub-Ansteuerung und Fertig-Bedingung ueber M_HubStarten und M_HubFertig (STEP_10_E, STEP_20_E)
  - Fehlerbehandlung Kippen und Hub ueber M_FehlerKomponenten
  - Kippen-Ansteuerung und Fertig-Bedingung ueber M_KippenStarten und M_KippenFertig (STEP_10_E, STEP_20_E)
  - Stoppen von Kippen und Hub ueber M_KippenStoppen und M_HubStoppen (STEP_20_E, ELSE-Zweig)
  - STEP_10_E: Kippen-Stopp direkt vor M_KippenStarten entfernt (wurde im selben Zyklus ueberschrieben, ohne Wirkung)
  - Aktion Fehlerbehandlung neu: Fehlerabfragen vor dem CASE aus dem Body ausgelagert
*)
END_ACTION