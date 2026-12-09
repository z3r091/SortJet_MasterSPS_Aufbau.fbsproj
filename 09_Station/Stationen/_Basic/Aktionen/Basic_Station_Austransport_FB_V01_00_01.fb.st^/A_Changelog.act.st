(* METADATA
{
	"v3Meta": {
		"objectGuid": "b20858c6-1718-481f-8262-db31f453fa0a"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-07 - V01_00_01: Daniel Vogelsang
  - Aktion Eingaenge neu: Berechnung von blQuelleWandLeer und blMitAbschrankung aus dem Body ausgelagert
  - Fehlerbehandlung Kippen, Hub und Geblaese ueber M_FehlerKomponenten
  - Hub-Ansteuerung und Fertig-Bedingung ueber M_HubStarten und M_HubFertig (STEP_10_E, STEP_20_E, STEP_110_E, STEP_200_E, STEP_210_E)
  - Kippen-Ansteuerung und Fertig-Bedingung ueber M_KippenStarten und M_KippenFertig (STEP_10_E, STEP_20_E, STEP_110_E, STEP_200_E, STEP_210_E)
  - Zeitueberwachung der Wartestellen STEP_20_E und STEP_210_E (tonlUeberwachungSchritt, cZEIT_UEBERWACHUNG_SCHRITT),
    Fehler cMELDUNG_STATION_ABLAUF_ZEITUEBERSCHREITUNG mit Schrittnummer in awFehlerInformationen[1];
    STEP_20_E nur, solange nicht auf bBereitZumEintransport des Nachfolgers gewartet wird
  - Zugriffe auf Messachse und Abschrankung mit __ISVALIDREF abgesichert:
    blMitMessachse neu, blMitAbschrankung erweitert (Eingaenge), ELSE-Zweig Abschrankung
  - Stoppen von Kippen und Hub ueber M_KippenStoppen und M_HubStoppen (STEP_0_E, STEP_20_E, STEP_210_E, ELSE-Zweig)
  - Aktion Fehlerbehandlung neu: Fehlerabfragen vor dem CASE aus dem Body ausgelagert
  - Aktionen A_Eingaenge und A_Fehlerbehandlung in Eingaenge und Fehlerbehandlung umbenannt (ohne Praefix A_)
  - Drosselklappe in STEP_900_E schliessen (bisher nur bei Fehler Glastransport)
  - STEP_10_E: Begrenzung der Zielposition Messachse auf rpMaxPosition entfernt (macht jetzt Messachse_FB.Positionieren zentral)
*)
END_ACTION