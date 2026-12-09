(* METADATA
{
	"v3Meta": {
		"objectGuid": "d4e6717d-63ce-43f2-84e5-d8fd29c31ab2"
	}
}
*)
FUNCTION_BLOCK EckKippuebergabe_Austransport_FB_V01_00_00 EXTENDS Basic_Station_Austransport_FB_V01_00_01
VAR_IN_OUT

  // Anforderung an den Hubrahmen der Station
  blHubrahmenPositionieren : BOOL;
  elHubrahmenZielAchse     : Achsrichtung_EN;

END_VAR
VAR_INPUT

  // BOOL
  bpHubrahmenInPosition : BOOL; // Hubrahmen steht auf der angeforderten Achse

  // ENUM
  elAchseAustransport : Achsrichtung_EN; // Achse fuer den Austransport (Schnittstellendaten)

  // Bausteine
  Glastransport_X  : REFERENCE TO EckKippuebergabe_Glastransport_FB_V01_00_00;
  Glastransport_Y  : REFERENCE TO EckKippuebergabe_Glastransport_FB_V01_00_00;
  GlastransportAus : REFERENCE TO EckKippuebergabe_Glastransport_FB_V01_00_00; // Austransport-Achse
  Hubrahmen        : REFERENCE TO ZylinderPneumatik_FB_V01_00_00;

END_VAR
//-------------------------------------------------------------------------------------------------
// AUSTRANSPORT
//-------------------------------------------------------------------------------------------------
blQuelleWandLeer := BasisStationsParameter.pAuftrag[wWand].stAuftragsInformationen.cBIT_SRCSTATION_EMPTY;

IF ( BasisStationsParameter.bAustransport[wWand]
     AND bpAutomatikAktiv )
THEN

  // Ausnahmesituation
  IF ( Glastransport_X.bpFehler ) THEN
    Glastransport_X.bpAustransport             := FALSE;
    Glastransport_X.bpAustransportRueckwaertig := FALSE;
    BasisStationsParameter.wFehlerNummer := Glastransport_X.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF

  IF ( Glastransport_Y.bpFehler ) THEN
    Glastransport_Y.bpAustransport             := FALSE;
    Glastransport_Y.bpAustransportRueckwaertig := FALSE;
    BasisStationsParameter.wFehlerNummer := Glastransport_Y.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF

  IF ( Hubrahmen.bpFehler ) THEN
    blHubrahmenPositionieren := FALSE;
    BasisStationsParameter.awFehlerInformationen[1] := cZYLINDER_HUBRAHMEN;
    BasisStationsParameter.wFehlerNummer := Hubrahmen.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF

  IF ( Kippen.bpFehler ) THEN
    Kippen.bpPositionieren := FALSE;
    BasisStationsParameter.wFehlerNummer := Kippen.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF

  CASE steplAktion OF
    // AUSTRANSPORT =====================
    STEP_0_E:
      (* Hinweis:
         - Hubrahmen auf die Austransport-Achse stellen
      *)
      bpFehler := FALSE;

      elHubrahmenZielAchse     := elAchseAustransport;
      blHubrahmenPositionieren := TRUE;

      steplAktion := STEP_10_E;

    // AUSTRANSPORT =====================
    STEP_10_E:
      IF ( bpHubrahmenInPosition ) THEN
        blHubrahmenPositionieren := FALSE;

        steplAktion := STEP_20_E;
      END_IF

    // AUSTRANSPORT =====================
    STEP_20_E:
      (* Hinweis:
         - Ansteuerung Kippen (erst wenn der Hubrahmen auf der Austransport-Achse steht)
      *)
      Kippen.epZielPosition  := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eKippen_SollPosition;
      Kippen.bpPositionieren := TRUE;

      steplAktion := STEP_30_E;

    // AUSTRANSPORT =====================
    STEP_30_E:
      IF ( Kippen.bpDone OR NOT Kippen.bpPositionieren ) THEN
        Kippen.bpPositionieren := FALSE;

        steplAktion := STEP_100_E;
      END_IF

    // AUSTRANSPORT =====================
    STEP_100_E:
      (* Hinweis:
         - Austransport starten
      *)
      GlastransportAus.pAuftrag                   := BasisStationsParameter.pAuftrag[wWand];
      GlastransportAus.bpAustransport             := BasisStationsParameter.bAustransport[wWand] AND NOT BasisStationsParameter.bRueckwaertsTransportieren[wWand];
      GlastransportAus.bpAustransportRueckwaertig := BasisStationsParameter.bAustransport[wWand] AND     BasisStationsParameter.bRueckwaertsTransportieren[wWand];

      steplAktion := STEP_110_E;

    // AUSTRANSPORT =====================
    STEP_110_E:
      (* Hinweis:
         - Bei letzter Scheibe und Station leer -> Kippen
      *)
      IF ( GlastransportAus.bpFreigabeFremdprozess
           AND BasisStationsParameter.pAuftrag[wWand].bLetzteScheibe
           AND blQuelleWandLeer )
      THEN
        Kippen.epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eKippen_SollPosition_NachAustransport;
        Kippen.bpPositionieren := TRUE;
      END_IF

      (* Hinweis:
         - Austransport abgeschlossen
      *)
      IF ( GlastransportAus.bpDone ) THEN
        GlastransportAus.bpAustransport             := FALSE;
        GlastransportAus.bpAustransportRueckwaertig := FALSE;

        steplAktion := STEP_200_E;
      END_IF

    // AUSTRANSPORT =====================
    STEP_200_E:
      (* Hinweis:
         - Bei letzter Scheibe und Station leer -> Kippen
      *)
      IF BasisStationsParameter.pAuftrag[wWand].bLetzteScheibe
         AND blQuelleWandLeer
      THEN
        Kippen.epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eKippen_SollPosition_NachAustransport;
        Kippen.bpPositionieren := TRUE;
      END_IF

      steplAktion := STEP_210_E;

    // AUSTRANSPORT =====================
    STEP_210_E:
      IF ( Kippen.bpDone OR NOT Kippen.bpPositionieren ) THEN
        Kippen.bpPositionieren := FALSE;

        steplAktion := STEP_1000_E;
      END_IF

    // AUSTRANSPORT =====================
    STEP_900_E:
      bpFehler := TRUE;
      BasisStationsParameter.bFehler := TRUE;

    // AUSTRANSPORT =====================
    STEP_1000_E:
      BasisStationsParameter.bAustransportAbgeschlossen[wWand] := TRUE;

  // AUSTRANSPORT =====================
  END_CASE
ELSE

  IF ( steplAktion > STEP_0_E ) THEN
    bpFehler := FALSE;
    BasisStationsParameter.bAustransportAbgeschlossen[wWand] := FALSE;

    Glastransport_X.bpAustransport             := FALSE;
    Glastransport_X.bpAustransportRueckwaertig := FALSE;
    Glastransport_Y.bpAustransport             := FALSE;
    Glastransport_Y.bpAustransportRueckwaertig := FALSE;
    blHubrahmenPositionieren                   := FALSE;
    Kippen.bpPositionieren                     := FALSE;

    steplAktion := STEP_0_E;
  END_IF

END_IF
END_FUNCTION_BLOCK