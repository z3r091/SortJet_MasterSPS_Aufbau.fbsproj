(* METADATA
{
	"v3Meta": {
		"objectGuid": "7f06bdd7-dd30-4f23-890c-64b08d194069"
	}
}
*)
ACTION Rolltor
// ROLLTOR (alle Varianten, Option stStationsAufbau.bRolltor)
// ROLLTOR HOCH
// ROLLTOR HOCH

IF blRolltorAuf THEN
  CASE steplRolltorAuf OF
    // ROLLER DOOR UP  ============================
    STEP_0_E:
      blRolltorAufDone := FALSE;
      tonlZeitRunterfahren(IN := FALSE);
      tonlZeitHochfahren(IN := FALSE);
      tonlUeberwachungRolltor(IN := FALSE);
      tonlRolltorOeffnenSchliesen(IN := FALSE);

      // Schließer: TRUE = Rolltor geöffnet -> nur fahren, wenn NICHT geöffnet
      IF (NOT in_bRolltorGeoeffnet) AND BasisStationsParameter.stMKs.stStationsAufbau.bRolltor THEN
        steplRolltorAuf := STEP_5_E;
      ELSE
        steplRolltorAuf := STEP_1000_E;
      END_IF

    // ROLLTOR HOCH  ============================
    STEP_5_E:
      out_bRolltorAuf := TRUE;
      out_bRolltorAb  := FALSE;
      tonlZeitHochfahren(IN := TRUE, PT := t#60s);
      steplRolltorAuf := STEP_10_E;

    // ROLLTOR HOCH  ============================
    STEP_10_E:
      // Überwachung läuft, solange das Tor noch NICHT geöffnet ist
      tonlUeberwachungRolltor( IN := NOT in_bRolltorGeoeffnet, PT := cZEIT_UEBERWACHUNG_ROLLTOR );
      // Endlage "geöffnet" entprellen
      tonlRolltorOeffnenSchliesen( IN := in_bRolltorGeoeffnet, PT := T#500MS );
      tonlZeitHochfahren(IN := TRUE, PT := t#60s);

      IF tonlRolltorOeffnenSchliesen.Q THEN
        out_bRolltorAuf := FALSE;
        wlZeitHochfahren := TIME_TO_WORD(tonlZeitHochfahren.ET);
        tlZeitHochfahren := tonlZeitHochfahren.ET;
        tonlZeitHochfahren(IN := FALSE);
        steplRolltorAuf := STEP_1000_E;
      END_IF

      // Fehler:
      //   - Zeitliche Überwachung Rolltor
      IF tonlUeberwachungRolltor.Q THEN
        out_bRolltorAuf := FALSE;
        wpFehlerNr := cMELDUNG_FAECHERWAGEN_UEBERWACHUNG_ROLLTOR_OEFFNEN;
        BasisStationsParameter.wFehlerNummer := wpFehlerNr;
        SpsError( eFehler_Station,
                  wpFehlerNr,
                  BasisStationsParameter.stMKs.stStationsNummern.NummerIntern,
                  AutomatikkreisBestimmen(BasisStationsParameter.stMKs.stStationsNummern.NummerSPS),
                  BasisStationsParameter.awFehlerInformationen );

        steplRolltorAuf := STEP_900_E;
      END_IF

    // ROLLTOR HOCH  ============================
    STEP_900_E:
      out_bRolltorAb  := FALSE;
      out_bRolltorAuf := FALSE;
      BasisStationsParameter.bFehler := TRUE;

    // ROLLTOR HOCH  ============================
    STEP_1000_E:
      blRolltorAufDone := TRUE;

  // ROLLTOR HOCH  ============================
  END_CASE
ELSE

  IF ( steplRolltorAuf > STEP_0_E ) THEN
    out_bRolltorAuf  := FALSE;
    steplRolltorAuf  := STEP_0_E;
    blRolltorAufDone := FALSE;
    tonlZeitRunterfahren(IN := FALSE);
    tonlZeitHochfahren(IN := FALSE);
    tonlUeberwachungRolltor( IN := FALSE );
    tonlRolltorOeffnenSchliesen( IN := FALSE );
  END_IF

END_IF

// *********************************************************************************
// ROLLTOR RUNTER
// *********************************************************************************
IF blRolltorAb AND blRolltorAbFreigabe // Variante gibt das Schliessen frei (z.B. Lineareinheit aus dem Bereich des Rolltors)
THEN
  CASE steplRolltorAb OF
    // ROLLTOR RUNTER ============================
    STEP_0_E:
      blRolltorAbDone := FALSE;
      tonlZeitRunterfahren(IN := FALSE);
      tonlZeitHochfahren(IN := FALSE);
      tonlUeberwachungRolltor( IN := FALSE );
      tonlRolltorOeffnenSchliesen( IN := FALSE );

      IF( bpRolltorUnten OR  (NOT BasisStationsParameter.stMKs.stStationsAufbau.bRolltor))THEN
        steplRolltorAb := STEP_1000_E;
      ELSE
        steplRolltorAb := STEP_5_E;
      END_IF

    // ROLLTOR RUNTER ============================
    STEP_5_E:
      out_bRolltorAb  := TRUE;
      out_bRolltorAuf := FALSE;
      tonlZeitRunterfahren(IN := TRUE, PT := t#60s);
      tonlZeitHochfahren(IN := FALSE);
      tonlUeberwachungRolltor( IN := FALSE );
      tonlRolltorOeffnenSchliesen( IN := FALSE );
      steplRolltorAb := STEP_10_E;

    // ROLLTOR RUNTER ============================
    STEP_10_E:
      tonlUeberwachungRolltor( IN := NOT bpRolltorUnten, PT := cZEIT_UEBERWACHUNG_ROLLTOR );
      tonlRolltorOeffnenSchliesen( IN := bpRolltorUnten, PT := t#600ms );
      tonlZeitRunterfahren(IN := TRUE, PT := t#60s);

      IF tonlRolltorOeffnenSchliesen.Q THEN
        out_bRolltorAb  := FALSE;
        wlZeitRunterfahren := TIME_TO_WORD(tonlZeitRunterfahren.ET);
        tlZeitRunterfahren := tonlZeitRunterfahren.ET;
        tonlZeitRunterfahren(IN := FALSE);
        steplRolltorAb := STEP_1000_E;
      END_IF

      // Fehler:
      //   - Zeitliche Überwachung Rolltor, Abrollsicherung (Variante)
      IF tonlUeberwachungRolltor.Q OR blRolltorAbBlockiert THEN
        out_bRolltorAb := FALSE;
        wpFehlerNr := cMELDUNG_FAECHERWAGEN_UEBERWACHUNG_ROLLTOR_SCHLIESSEN;
        BasisStationsParameter.wFehlerNummer := wpFehlerNr;
        SpsError( eFehler_Station,
                  wpFehlerNr,
                  BasisStationsParameter.stMKs.stStationsNummern.NummerIntern,
                  AutomatikkreisBestimmen(BasisStationsParameter.stMKs.stStationsNummern.NummerSPS),
                  BasisStationsParameter.awFehlerInformationen );

        steplRolltorAb := STEP_900_E;
      END_IF

    // ROLLTOR RUNTER ============================
    STEP_900_E:
      out_bRolltorAb  := FALSE;
      out_bRolltorAuf := FALSE;
      BasisStationsParameter.bFehler := TRUE;

    // ROLLTOR RUNTER ============================
    STEP_1000_E:
      blRolltorAbDone := TRUE;

  // ROLLTOR RUNTER ============================
  END_CASE
ELSE

  IF steplRolltorAb > STEP_0_E THEN
    out_bRolltorAb  := FALSE;
    steplRolltorAb  := STEP_0_E;
    blRolltorAbDone := FALSE;
    tonlZeitRunterfahren(IN := FALSE);
    tonlZeitHochfahren(IN := FALSE);
    tonlUeberwachungRolltor( IN := FALSE );
    tonlRolltorOeffnenSchliesen( IN := FALSE );
  END_IF

END_IF
END_ACTION