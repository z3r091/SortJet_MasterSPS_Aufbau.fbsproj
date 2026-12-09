(* METADATA
{
	"v3Meta": {
		"objectGuid": "dbe974c3-5aa4-42b4-add7-2c28280dcaca"
	}
}
*)
ACTION Meldungen
// Allgemeine Meldungen der Station (Fehler im Handbetrieb)
SUPER^.Meldungen();

(* Hinweis:
   - Instanzerkennung
     => Erleichterung der Zuweisung der WatchIO- Meldungen [es gibt 8 Instanzen = (0..7)]
   - 0 erste Instanz
   - 1 zweite Instanz
   - etc.
*)
wlIoccMeldungsNummer := BasisStationsParameter.stMKs.wMeldungsNummer;

(* Hinweis:
   - WatchIO-Meldungen ab der Meldungsnummer der Station (MK wMeldungsNummer)
     => +0  Gegenhalter nicht fixiert
     => +1  Gegenhalter nicht frei
     => +2  Rolltor nicht oben
     => +3  Rolltor nicht unten
     => +4  Greifer nicht geoeffnet
     => +5  Greifer nicht geschlossen
     => +6  Lineareinheit nicht vorne
     => +7  Lineareinheit nicht hinten
     => +8  Entriegelung nicht geoeffnet
     => +9  Entriegelung nicht geschlossen
     => +10 Faecherwagen nicht in Ausrichtposition
     => +11 Station in undefinierter Position
     => +12 Sicherheitskreis ausgeloest
     => +13 Referenz: Lineareinheit nicht hinten
     => +14 Referenz: Greifer nicht geoeffnet
     => +15 Referenz: Rolltor nicht unten
     => +16 Referenz: Entriegelung nicht geschlossen
     => +17 Referenz: Gegenhalter nicht geoeffnet
     => +18 Rolltor blockiert, Oberwagen womoeglich nicht in Pos (Bedienereingriff)
     => +19 Abrollsicherung Rolltor ausgeloest
*)
WatchIoControl(T#30S,  wlIoccMeldungsNummer + 0,  ( out_bGegenhalterAusfahren AND NOT in_bGegenhalterZu ) );
WatchIoControl(T#30S,  wlIoccMeldungsNummer + 1,  ( out_bGegenhalterEinfahren AND NOT in_bGegenhalterOffen ) );
WatchIoControl(T#30S,  wlIoccMeldungsNummer + 4,  ( out_bGreiferAusfahren AND NOT ( in_bGreifer1Offen AND in_bGreifer2Offen ) ) );
WatchIoControl(T#30S,  wlIoccMeldungsNummer + 5,  ( out_bGreiferEinfahren AND NOT  ( in_bGreifer1Zu AND in_bGreifer2Zu ) ) );
WatchIoControl(T#30S,  wlIoccMeldungsNummer + 6,  ( out_bLinearEinheitVor AND NOT (  in_bLinearEinheit1Vorne AND in_bLinearEinheit2Vorne  ) ) );
WatchIoControl(T#30S,  wlIoccMeldungsNummer + 7,  ( out_bLinearEinheitZurueck AND NOT ( ( in_bLinearEinheit1Hinten AND in_bLinearEinheit2Hinten ) OR ( in_bLineareinheit1Umgreifposition AND in_bLineareinheit2Umgreifposition  ) ) ) );
WatchIoControl(T#30S,  wlIoccMeldungsNummer + 8,  ( out_bEntriegelungAusfahren AND NOT in_bEntriegelungOffen ) );
WatchIoControl(T#30S,  wlIoccMeldungsNummer + 9,  ( out_bEntriegelungEinfahren AND NOT in_bEntriegelungGeschlossen ) );
WatchIoControl(T#100S, wlIoccMeldungsNummer + 10, ( BasisStationsParameter.bEintransport[cWAND_1] AND NOT bpStatusStationInBeladePosition ) );
WatchIoControl(T#0S,   wlIoccMeldungsNummer + 11, ( blStationsposUndefiniert ) );
WatchIoControl(T#0S,   wlIoccMeldungsNummer + 12, ( ( NOT bpLichtschranke_OK AND NOT bpRolltorUnten ) OR ( NOT bpLichtschranke_OK AND BasisStationsParameter.bAustransport[cWAND_1] ) ) );
WatchIoControl(T#0S,   wlIoccMeldungsNummer + 18, ( bpHinweisEingriffErforderlich ) );

IF ( BasisStationsParameter.stMKs.stStationsAufbau.bRolltor ) THEN
  WatchIoControl(T#15S,  wlIoccMeldungsNummer + 2,  ( out_bRolltorAuf AND NOT in_bRolltorGeoeffnet ) );
  WatchIoControl(T#15S,  wlIoccMeldungsNummer + 3,  ( out_bRolltorAb AND NOT bpRolltorUnten ) );
  WatchIO( ( NOT in_bAbrollsicherungOK ), wlIoccMeldungsNummer + 19 );
END_IF

(* Hinweis:
   - Referenz-Meldungen bei undefinierter Station (+13 bis +17): es wird immer nur die erste zutreffende Ursache gemeldet
     => Die Reihenfolge der ELSIF-Kette entspricht der Reihenfolge der Abarbeitung durch den Bediener:
        1. Lineareinheit nach hinten (+13)
        2. Greifer oeffnen (+14)
        3. Rolltor nach unten (+15)
        4. Entriegelung schliessen (+16)
        5. Gegenhalter oeffnen (+17)
     => Ist die erste Ursache behoben, erscheint die naechste Meldung
   - Die Reihenfolge nicht aendern
*)
blErr1 := blErr2 := blErr3 := blErr4 := blErr5 := FALSE;

IF blStationsposUndefiniert THEN

  IF NOT blLinearEinheitSH AND NOT blLinearEinheitHinten THEN
    blErr1 := TRUE;

  ELSIF NOT blLinearEinheitSH AND NOT blGreiferOffen THEN
    blErr2 := TRUE;

  ELSIF NOT bpRolltorUnten THEN
    blErr3 := TRUE;

  ELSIF NOT blLinearEinheitSH AND NOT in_bEntriegelungGeschlossen THEN
    blErr4 := TRUE;

  ELSIF NOT blLinearEinheitSH AND NOT in_bGegenhalterOffen THEN
    blErr5 := TRUE;

  END_IF

END_IF

WatchIO( ( blErr1 ), wlIoccMeldungsNummer + 13 );
WatchIO( ( blErr2 ), wlIoccMeldungsNummer + 14 );
WatchIO( ( blErr3 ), wlIoccMeldungsNummer + 15 );
WatchIO( ( blErr4 ), wlIoccMeldungsNummer + 16 );
WatchIO( ( blErr5 ), wlIoccMeldungsNummer + 17 );
END_ACTION