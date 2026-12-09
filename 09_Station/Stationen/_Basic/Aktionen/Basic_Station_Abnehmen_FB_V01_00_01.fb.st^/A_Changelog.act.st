(* METADATA
{
	"v3Meta": {
		"objectGuid": "46e861e1-5d46-4fc2-8dfd-d5a3115c109a"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-07 - V01_00_01: Daniel Vogelsang
  - Doppelte Kippen-Fehlerbehandlung in STEP_20_E entfernt (wird vor dem CASE bereits fuer alle Schritte ausgewertet)
  - Fehlerbehandlung Kippen ueber M_FehlerKomponenten; Geblaesefehler (bpGeblaeseFehler) wird jetzt in jedem Schritt
    geprueft statt nur in STEP_10_E, Drosselklappe wird in STEP_900_E geschlossen
  - Kippen-Ansteuerung und Fertig-Bedingung ueber M_KippenStarten und M_KippenFertig (STEP_20_E, STEP_30_E);
    die Abfrage bKippen entfaellt, ohne Kippen meldet der deaktivierte Kippen-Baustein sofort bpDone
  - Stoppen Kippen ueber M_KippenStoppen (STEP_30_E, STEP_900_E, ELSE-Zweig)
  - Ausgang bpSignalGlasbruch entfernt (wurde nie TRUE gesetzt)
*)
END_ACTION