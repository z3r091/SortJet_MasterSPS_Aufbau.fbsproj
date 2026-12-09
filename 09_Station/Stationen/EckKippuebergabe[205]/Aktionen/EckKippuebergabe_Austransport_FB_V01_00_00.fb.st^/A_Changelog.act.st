(* METADATA
{
	"v3Meta": {
		"objectGuid": "8c5694a2-fd5a-48a0-94e5-0f7d770d74cb"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-12-07 - V01_00_00: Daniel Vogelsang
  - Erste Version EckKippuebergabe (55469 Glas Herzog), abgeleitet von Eckuebergabe_Austransport_FB_V01_00_00 (2026-11-24 Tobias Brekerbohm, Erste Freigabe SortJet-Master)
  - Kippen aus Basic_Station_Austransport uebernommen: STEP_20/30 Kippen auf Austransport-Position nach dem Hubrahmen
  - Kippen nach Austransport (letzte Scheibe, Quelle leer) in STEP_110 und STEP_200/210, ohne Abnullen Glastransport
*)
END_ACTION