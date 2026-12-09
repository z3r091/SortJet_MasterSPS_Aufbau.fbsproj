(* METADATA
{
	"v3Meta": {
		"objectGuid": "3965acbb-6de4-4abf-afed-e5bae70330f9"
	}
}
*)
ACTION Kippen_PositionWaagerecht
//==================================================================================================
// AKTION KIPPEN WAAGERECHT
//==================================================================================================
IF ( blStartePositionWaagerecht ) THEN

  // Ausnahmesituation
  IF ( Kippen.bpFehler ) THEN
    Kippen.bpPositionieren := FALSE;
    BasisStationsParameter.wFehlerNummer := Kippen.wpFehlerNr;
    steplKippenWaagerecht := STEP_900_E;
  END_IF

  CASE steplKippenWaagerecht OF

    // KIPPEN WAAGERECHT ===========================
    STEP_0_E:
      blBewegungAbgeschlossen := FALSE;
      Kippen.epZielPosition := eKippen_Position_0Grad;
      Kippen.bpPositionieren := TRUE;

      steplKippenWaagerecht := STEP_10_E;

    // KIPPEN WAAGERECHT ===========================
    STEP_10_E:
      IF ( Kippen.bpDone ) THEN
        Kippen.bpPositionieren := FALSE;
        steplKippenWaagerecht := STEP_1000_E;
      END_IF

    // KIPPEN WAAGERECHT ===========================
    STEP_900_E:
      BasisStationsParameter.bFehler := TRUE;

    // KIPPEN WAAGERECHT ===========================
    STEP_1000_E:
      blBewegungAbgeschlossen := TRUE;

  // KIPPEN WAAGERECHT ===========================
  END_CASE
ELSE
  IF ( steplKippenWaagerecht > STEP_0_E ) THEN
    Kippen.bpPositionieren := FALSE;
    blBewegungAbgeschlossen := FALSE;
    steplKippenWaagerecht := STEP_0_E;
  END_IF
END_IF
END_ACTION