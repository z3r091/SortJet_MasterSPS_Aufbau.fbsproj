(* METADATA
{
	"v3Meta": {
		"objectGuid": "de98f365-b492-48b9-ba96-a8cf4d49d3f6"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-03 - V01_00_01: Daniel Vogelsang
  - Doppelte Hubrahmen-Fehlerbehandlung in STEP_330_E entfernt (wird vor dem CASE bereits fuer alle Schritte ausgewertet)
  - Aktion Eingaenge neu: Auswertung von Anschlag, Hubrahmen und Messbarkeit der Hoehe aus dem Body ausgelagert
  - Auswertung Glashoehentyp in STEP_300_E, STEP_310_E, STEP_500_E und STEP_700_E: kein gueltiges Messergebnis meldet
    cMELDUNG_MESSUNG_FEHLMESSUNG, Auftrag wiederholen bzw. Bediener fragen (STEP_320_E); vorher blieb die Schrittkette stehen
  - Methode M_MessergebnisMelden neu: Warnung zu hoch / zu niedrig / Fehlmessung an das MMI (vorher 8-mal derselbe Block)
  - Aktion Fehlerbehandlung neu: Fehlerabfragen vor dem CASE aus dem Body ausgelagert
  - STEP_200_E: Begrenzung der Zielposition Messachse auf rpMaxPosition entfernt (macht jetzt Messachse_FB.Positionieren zentral)
  - Aktion nur noch mit bpAutomatikAktiv (wie die uebrigen Aktionen)
  - Zugriffe auf Messachse, Anschlag und Hubrahmen mit __ISVALIDREF abgesichert (blMitMessachse, blMitAnschlag, blMitHubrahmen in Eingaenge)
  - Messachse am Ende vom Tisch (bMessachseAmEndeVomTisch): Reihenfolge Anlegen - Laengenmessung - Hoehenmessung
    (Auftragsketten Station_Anlegen_V01_00_01, Station_Glaslaengenmessung_V01_00_01, Station_Glashoehenmessung_V01_00_01),
    Quittierung an das MMI (SB0_SPS_SortierungQuittInputInQueue) erst nach der Hoehenmessung
  - STEP_330_E: Scheibe zurueckgefahren und quittiert meldet SB0_SPS_TRANSPORTSTATE = 0 an das MMI (wie die Laengenmessung),
    die vorher gelaufene Laengenmessung hat bereits "Scheibe OK" gemeldet
  - STEP_330_E: Quittieren erst bei freiem Auslaufsensor (wie die Laengenmessung)
*)
END_ACTION