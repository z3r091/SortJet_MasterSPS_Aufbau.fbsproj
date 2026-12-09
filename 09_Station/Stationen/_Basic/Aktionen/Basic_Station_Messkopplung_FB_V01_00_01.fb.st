(* METADATA
{
	"v3Meta": {
		"objectGuid": "04449e84-691b-4e69-833a-86a17a5f4911"
	}
}
*)
FUNCTION_BLOCK Basic_Station_Messkopplung_FB_V01_00_01 EXTENDS Basic_Station_Aktion_FB_V01_00_01
VAR_INPUT

  // Bausteine
  Kippen          : REFERENCE TO Kippen_FB_V01_00_00;
  Hub             : REFERENCE TO Hub_FB_V01_00_00;
  Roellchenleiste : REFERENCE TO ZylinderPneumatik_3Wege_FB_V01_00_00;
  Wandverstellung : REFERENCE TO ZylinderPneumatik_3Wege_FB_V01_00_00;

END_VAR
//-------------------------------------------------------------------------------------------------
// MESSKOPPLUNG
//-------------------------------------------------------------------------------------------------
IF (  BasisStationsParameter.bMesskopplung[wWand]
     AND bpAutomatikAktiv )
THEN

  // - Fehlerbehandlung aller Komponenten (Bei Fehler: Komponente stoppen, Fehlernummer uebernehmen, STEP_900_E)
  Fehlerbehandlung();

  CASE steplAktion OF
    // MESSKOPPLUNG ===================================
    STEP_0_E:
      bpFehler := FALSE;
      BasisStationsParameter.bMesskopplungAbgeschlossen[wWand] := FALSE;
      steplAktion := STEP_10_E;

    // MESSKOPPLUNG ===================================
    STEP_10_E:
      (* Hinweis:
         - Pruefen ob die Geblase aktiv sind
      *)
      IF ( bpGeblaeseAktiv ) THEN
        Roellchenleiste.epOeffnungsStellung := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eDickenverstellung;
        Roellchenleiste.bpStartPneumatik := TRUE;

        Wandverstellung.epOeffnungsStellung := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eDickenverstellung;
        Wandverstellung.bpStartPneumatik := TRUE;

        // - Kippen auf die Sollposition des Auftrags fahren
        M_KippenStarten( Kippen         := Kippen,
                         epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eKippen_SollPosition );

        // - Hub auf die Sollposition des Auftrags fahren (nur Oben / Unten, sonst keine Bewegung)
        M_HubStarten( Hub            := Hub,
                      epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eHub );

        steplAktion := STEP_20_E;
      END_IF

    // MESSKOPPLUNG ===================================
    STEP_20_E:
      IF ( M_KippenFertig( Kippen := Kippen )
           AND ( Roellchenleiste.bpDone OR NOT BasisStationsParameter.stMKs.stStationsAufbau.bRoellchenleiste[wWand] )
           AND ( Wandverstellung.bpDone OR NOT BasisStationsParameter.stMKs.stStationsAufbau.bWandverstellung[wWand] )
           AND M_HubFertig( Hub := Hub ) )
      THEN
        Roellchenleiste.bpStartPneumatik := FALSE;
        Wandverstellung.bpStartPneumatik := FALSE;

        M_KippenStoppen( Kippen := Kippen );
        M_HubStoppen( Hub := Hub );

        steplAktion := STEP_100_E;
      END_IF

    // MESSKOPPLUNG ===================================
    STEP_100_E:
      (* Anmerkung:
         - Starten des Prozesses
      *)
      Glastransport.bpMesskopplung := TRUE;
      steplAktion := STEP_1000_E;

    // MESSKOPPLUNG ===================================
    STEP_900_E:
      bpFehler := TRUE;
      BasisStationsParameter.bFehler := TRUE;

    // MESSKOPPLUNG ===================================
    STEP_1000_E:
      BasisStationsParameter.bMesskopplungAbgeschlossen[wWand] := TRUE;

  // MESSKOPPLUNG ===================================
  END_CASE
ELSE

  IF ( steplAktion > STEP_0_E ) THEN
    bpFehler := FALSE;
    BasisStationsParameter.bMesskopplungAbgeschlossen[wWand] := FALSE;
    Glastransport.bpMesskopplung     := FALSE;
    Roellchenleiste.bpStartPneumatik := FALSE;
    Wandverstellung.bpStartPneumatik := FALSE;

    M_KippenStoppen( Kippen := Kippen );
    M_HubStoppen( Hub := Hub );

    steplAktion := STEP_0_E;
  END_IF

END_IF
END_FUNCTION_BLOCK