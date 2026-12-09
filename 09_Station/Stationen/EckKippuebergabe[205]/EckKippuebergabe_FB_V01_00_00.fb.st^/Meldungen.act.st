(* METADATA
{
	"v3Meta": {
		"objectGuid": "ef9be8a9-fbfa-4cb6-9da3-0c7a31a0d2d4"
	}
}
*)
ACTION Meldungen
//==================================================================================================
// AKTION MELDUNGEN
//==================================================================================================
// Master aufrufen
SUPER^.Meldungen();

// Fehlerbehandlung
// Hinweis:
// - Diese Fehlerbehandlung sollte nur dann aufgerufen werden wenn in den Schrittketten der
//   Fehler nicht abgefangen wurde.
blAktionImFehler := FALSE;
FOR wlIndex := cWAND_1 TO cANZAHL_WAENDE DO
  blAktionImFehler :=    blAktionImFehler
                      OR Eintransport[wlIndex].bpFehler
                      OR Austransport[wlIndex].bpFehler
                      OR Vortransport[wlIndex].bpFehler;
END_FOR

IF ( NOT (   blAktionImFehler
           OR ( steplCheck         = STEP_900_E )
           OR ( steplReset         = STEP_900_E )
           OR ( steplReferenz      = STEP_900_E ) ) )
THEN
  IF ( Glastransport_X.bpFehler ) THEN
    BasisStationsParameter.bFehler       := TRUE;
    BasisStationsParameter.wFehlerNummer := Glastransport_X.wpFehlerNr;
  END_IF

  IF ( Glastransport_Y.bpFehler ) THEN
    BasisStationsParameter.bFehler       := TRUE;
    BasisStationsParameter.wFehlerNummer := Glastransport_Y.wpFehlerNr;
  END_IF

  IF ( Hubrahmen.bpFehler AND BasisStationsParameter.stMKs.stStationsAufbau.bHubrahmen ) THEN
    BasisStationsParameter.bFehler       := TRUE;
    BasisStationsParameter.awFehlerInformationen[1] := cZYLINDER_HUBRAHMEN;
    BasisStationsParameter.wFehlerNummer := Hubrahmen.wpFehlerNr;
  END_IF

  IF ( Kippen.bpFehler AND BasisStationsParameter.stMKs.stStationsAufbau.bKippen[cWAND_1] ) THEN
    BasisStationsParameter.wFehlerNummer := Kippen.wpFehlerNr;
    BasisStationsParameter.bFehler := TRUE;
  END_IF
END_IF

// WatchIO's
WatchIo( NOT Glastransport_X.Antrieb.bpLS_150F02_230V AND bgEtherCatOK,      wlWatchIONachrichtenNummer + 0 );
WatchIo( NOT Glastransport_X.Antrieb.bpHaupschalter400VEin AND bgEtherCatOK, wlWatchIONachrichtenNummer + 1 );
WatchIo( NOT Glastransport_Y.Antrieb.bpLS_150F02_230V AND bgEtherCatOK,      wlWatchIONachrichtenNummer + 2 );
WatchIo( NOT Glastransport_Y.Antrieb.bpHaupschalter400VEin AND bgEtherCatOK, wlWatchIONachrichtenNummer + 3 );

IF ( BasisStationsParameter.stMKs.stStationsAufbau.bKippen[cWAND_1] ) THEN
  WatchIo( NOT Kippen.Antrieb.bpLS_150F02_230V AND bgEtherCatOK,               wlWatchIONachrichtenNummer + 4 );
  WatchIo( NOT Kippen.Antrieb.bpHaupschalter400VEin AND bgEtherCatOK,          wlWatchIONachrichtenNummer + 5 );
  WatchIo( NOT Kippen.Antrieb.bpIstReferenziert AND NOT blBetriebsartReferenz, wlWatchIONachrichtenNummer + 6 );
  WatchIo( Kippen.bpReferenz AND NOT Kippen.bpDone,                            wlWatchIONachrichtenNummer + 7 );
END_IF
END_ACTION