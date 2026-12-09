(* METADATA
{
	"v3Meta": {
		"objectGuid": "80d15d19-c536-4418-a02f-807d2b091788"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-03 - V01_00_01: Daniel Vogelsang
  - Einschleusen / Ausschleusen: Verriegelung gegeneinander. Eine Kette startet nur aus STEP_0_E, wenn die andere nicht aktiv ist
    (bEintransport / bAustransport). Der Auftrag bleibt stehen und wartet.
  - Einschleusen: Wartet ein Auftrag laenger als cZEIT_WARTEN_AUF_GEGENTRANSPORT (120 s, Basic) auf das Ende des anderen, wird
    cMELDUNG_FAECHERWAGEN_EIN_UND_AUSTRANSPORT_GLEICHZEITIG ausgeloest und bFehler gesetzt (beide Ketten STEP_900_E)
  - Neuer Eingang in_bAbrollsicherungOK (Abrollsicherung am Rolltor, TRUE = frei). Ist sie ausgeloest, wird blRolltorAbBlockiert gesetzt:
    Rolltor ab bricht in der Aktion Rolltor (STEP_10_E) mit Fehler ab (wie Hydraulik und Einfach). WatchIO-Meldung mit
    wlIoccMeldungsNummer + 19
  - Meldungen: WatchIO wlIoccMeldungsNummer + 18 (Rolltor blockiert, Oberwagen womoeglich nicht in Pos) wertet jetzt
    bpHinweisEingriffErforderlich statt steplAusschleusen = STEP_143_E aus (kein Zugriff auf Schritte), Kommentar in
    Ausschleusen (STEP_143_E) und Meldungen
  - Meldungen / Einschleusen: Meldungsnummern wie in Hydraulik und Einfach direkt als wlIoccMeldungsNummer + n uebergeben,
    die Hilfsvariablen wlioccFWStation* und verwandte entfallen. Nummernbelegung als Hinweis in Meldungen dokumentiert
    (eine Nummer je Zeile), WatchIoControl-Aufrufe ausgerichtet
  - Meldungen: Bedingungen aller WatchIO / WatchIoControl-Aufrufe einheitlich in Klammern gesetzt
  - Meldungen: Hinweis zur Reihenfolge der Referenz-Meldungen (+13 bis +17, nur erste Ursache, Reihenfolge der Abarbeitung)
  - RFID_Schreiben: STEP_900_E (Chip nicht lesbar) geht nach der MMI-Meldung auf STEP_1000_E. Vorher blieb blRFID_Schreiben TRUE und
    die Kette in STEP_900_E haengen (RFID-Schreiben danach nicht mehr moeglich)
  - Reset: blMerkerEinschleusenQuittiert wird zurueckgesetzt (wie Hydraulik und Einfach)
  - BasisStationsParameter.wFehlerNummer wird an allen Fehlerstellen (Einschleusen, Entriegelung, Gegenhalter, Greifer, Linereinheit)
    mit wpFehlerNr gesetzt (Anzeige Visu / SystemCheck / Hinweis im Handbetrieb)
  - Unbenutzte Deklarationen entfernt: tonlFreigabeZumAusschleusen (inkl. Aufrufe in Ausschleusen), blLuftAbschaltungS1/S2,
    blRFID_NR1 bis blRFID_NR8, blRFID_Sensor_Write_Done, steplresetSIRelais, tonlSetzeSIRealisReset, bytest, cByte0,
    ZEIT_MUTING_SENSOR_RESET

- 2026-12-04 - V01_00_02: Daniel Vogelsang
  - Greifer / Entriegelung / Gegenhalter: auskommentierte Altbedingungen in den Freigabebedingungen entfernt
    (bpUntergestellErkannt, in_bFaecherwagenNichtInPos, stFreigabe.bAlles wird in STEP_0_E geprueft). Funktion unveraendert
  - Greifer / Entriegelung / Gegenhalter: Schritt-Banner vor END_CASE entfernt (Greifer SCHLIESSEN war falsch mit "Greifer AUF" beschriftet)
  - Linereinheit: Banner einheitlich VERFAHREN RUECKWAERTS / VERFAHREN SHUTTLE (vorher MOVEMENT BACKWARD / ZURUECMOVEMENT / MOVEMENT SHUTTLE)
  - Systemcheck: Abbruch (ELSE) setzt blEntriegelungSchliessen nicht mehr zurueck. Die Anforderung wird im Systemcheck nie gesetzt
    (wie Einfach)
  - Kollision mit Rolltor verhindern: unerreichbaren ELSE bei blVentilReset entfernt (blVentilReset wird direkt davor TRUE gesetzt).
    Funktion unveraendert
*)
END_ACTION