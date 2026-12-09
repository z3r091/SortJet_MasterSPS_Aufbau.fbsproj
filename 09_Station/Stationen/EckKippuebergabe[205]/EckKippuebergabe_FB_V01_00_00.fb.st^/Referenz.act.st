(* METADATA
{
	"v3Meta": {
		"objectGuid": "2f01b902-d77a-4b16-9c21-757e459a8267"
	}
}
*)
ACTION Referenz
//==================================================================================================
// AKTION REFERENZ
//==================================================================================================
IF ( blBetriebsartReferenz ) THEN

  // Ausnahmesituation
  IF ( Kippen.bpFehler AND BasisStationsParameter.stMKs.stStationsAufbau.bKippen[cWAND_1] ) THEN
    Kippen.bpReferenz := FALSE;
    BasisStationsParameter.wFehlerNummer := Kippen.wpFehlerNr;
    steplReferenz := STEP_900_E;
  END_IF

  CASE steplReferenz OF
    // REFERENZ ===========================
    STEP_0_E:
      BasisStationsParameter.bReferenzAbgeschlossen := FALSE;

      (* Hinweis:
         - Achsen nur referenzieren, wenn sie laut Ausbaustufe vorhanden und noch nicht referenziert sind
      *)
      Kippen.bpReferenz := BasisStationsParameter.stMKs.stStationsAufbau.bKippen[cWAND_1] AND NOT Kippen.bpInReferenz;

      steplReferenz := STEP_10_E;

    // REFERENZ ===========================
    STEP_10_E:
      IF ( Kippen.bpDone OR NOT Kippen.bpReferenz ) THEN
        Kippen.bpReferenz := FALSE;
        steplReferenz := STEP_1000_E;
      END_IF

    // REFERENZ ===========================
    STEP_900_E:
      BasisStationsParameter.bFehler := TRUE;

    // REFERENZ ===========================
    STEP_1000_E:
      BasisStationsParameter.bReferenzAbgeschlossen := TRUE;

  // REFERENZ ===========================
  END_CASE
ELSE
  IF ( steplReferenz > STEP_0_E ) THEN
    Kippen.bpReferenz := FALSE;
    BasisStationsParameter.bReferenzAbgeschlossen := FALSE;
    steplReferenz := STEP_0_E;
  END_IF
END_IF
END_ACTION