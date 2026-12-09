(* METADATA
{
	"v3Meta": {
		"objectGuid": "43f4acc2-bbef-43ff-9538-9556fc96fc05"
	}
}
*)
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-12-07 - V01_00_00: Daniel Vogelsang
  - Erste Version EckKippuebergabe (55469 Glas Herzog), abgeleitet von Eckuebergabe_FB_V01_00_00 (2026-11-24 Tobias Brekerbohm, Erste Freigabe SortJet-Master)
  - Kippen vom Kipptisch uebernommen (Baustein Kippen, Aufruf mit Sensoren Glastransport_X, Initialisierung, Referenz, bIstReferenziert, Visu-Status)
  - Kippen_PositionSenkrecht/Waagerecht, Handfunktionen (Bit 7/8/10), HandfunktionenStatus und Meldungen Kippen vom Kipptisch uebernommen
  - WatchIO Kippen auf Offset +4..+7 (Eckuebergabe belegt +0..+3)
  - Kippen an Eintransport/Austransport uebergeben (Kippen in den Ketten)
  - Reset Kippen vom Kipptisch uebernommen
*)
END_ACTION