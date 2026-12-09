(* METADATA
{
	"v3Meta": {
		"objectGuid": "3f9714e6-d6cc-4e9d-9b99-d4f5a8b49c34"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-07 - V01_00_01: Daniel Vogelsang
  - Hub-Ansteuerung und Fertig-Bedingung ueber M_HubStarten und M_HubFertig (STEP_5_E, STEP_6_E)
  - Fehlerbehandlung Hub ueber M_FehlerKomponenten
  - Stoppen Hub ueber M_HubStoppen (STEP_6_E, ELSE-Zweig)
*)
END_ACTION