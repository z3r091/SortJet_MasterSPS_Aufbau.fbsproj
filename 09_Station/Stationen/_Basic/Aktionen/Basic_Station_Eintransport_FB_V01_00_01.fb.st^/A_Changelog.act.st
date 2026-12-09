(* METADATA
{
	"v3Meta": {
		"objectGuid": "c4d1cacd-7d2c-444d-bbd5-08a295d13b09"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-07 - V01_00_01: Daniel Vogelsang
  - Aktion Eingaenge neu: Berechnung von blMitAbschrankung aus dem Body ausgelagert
  - Zeitueberwachung der Wartestellen STEP_20_E, STEP_150_E und STEP_210_E (tonlUeberwachungSchritt, cZEIT_UEBERWACHUNG_SCHRITT),
    Fehler cMELDUNG_STATION_ABLAUF_ZEITUEBERSCHREITUNG mit Schrittnummer in awFehlerInformationen[1]
  - Fehlerbehandlung Kippen, Hub und Geblaese ueber M_FehlerKomponenten
  - Hub-Ansteuerung und Fertig-Bedingung ueber M_HubStarten und M_HubFertig (STEP_10_E, STEP_20_E, STEP_110_E, STEP_200_E, STEP_210_E)
  - Kippen-Ansteuerung und Fertig-Bedingung ueber M_KippenStarten und M_KippenFertig (STEP_10_E, STEP_20_E, STEP_110_E, STEP_200_E, STEP_210_E)
  - Langsam-Kippen nach dem Eintransport als blLangsamKippenNachEintransport in Eingaenge (STEP_110_E und STEP_200_E waren doppelt),
    Grenzen als Konstanten cGLASDICKE_LANGSAM_KIPPEN (3 mm) und cGLASHOEHE_LANGSAM_KIPPEN (1200 mm)
  - Zugriffe auf Messachse, Dickenverstellung und Abschrankung mit __ISVALIDREF abgesichert:
    blMitMessachse und blMitDickenverstellung neu, blMitAbschrankung erweitert (Eingaenge), ELSE-Zweig Abschrankung
  - Stoppen von Kippen und Hub ueber M_KippenStoppen und M_HubStoppen (STEP_20_E, STEP_210_E, ELSE-Zweig)
  - Aktion Fehlerbehandlung neu: Fehlerabfragen vor dem CASE aus dem Body ausgelagert
  - Aktionen A_Eingaenge und A_Fehlerbehandlung in Eingaenge und Fehlerbehandlung umbenannt (ohne Praefix A_)
  - Zielposition Messachse in STEP_10_E ohne eigene Begrenzung (macht jetzt Messachse_FB.Positionieren zentral)
  - Drosselklappe in STEP_900_E schliessen (bisher nur bei Fehler Glastransport)
*)
END_ACTION