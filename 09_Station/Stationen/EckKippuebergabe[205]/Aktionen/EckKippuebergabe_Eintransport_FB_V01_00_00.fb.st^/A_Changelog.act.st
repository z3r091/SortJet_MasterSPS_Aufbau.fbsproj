(* METADATA
{
	"v3Meta": {
		"objectGuid": "f0936603-7fbc-463b-8aed-2277141c4904"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-12-07 - V01_00_00: Daniel Vogelsang
  - Erste Version EckKippuebergabe (55469 Glas Herzog), abgeleitet von Eckuebergabe_Eintransport_FB_V01_00_00 (2026-11-24 Tobias Brekerbohm, Erste Freigabe SortJet-Master)
  - Kippen aus Basic_Station_Eintransport uebernommen: STEP_0/10 Kippen auf Eintransport-Position parallel zum Hubrahmen
  - Kippen nach Eintransport (letzte Scheibe) erst in STEP_300/310, wenn die Scheibe auf der Austransport-Achse liegt (kein Kippen waehrend Eintransport ueber Y)
*)
END_ACTION