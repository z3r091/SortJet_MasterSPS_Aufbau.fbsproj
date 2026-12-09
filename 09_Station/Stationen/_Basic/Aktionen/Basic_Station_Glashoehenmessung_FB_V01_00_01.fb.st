(* METADATA
{
	"v3Meta": {
		"objectGuid": "6eb3a978-58c6-42ff-94c5-7df5c97bfde5"
	}
}
*)
FUNCTION_BLOCK Basic_Station_Glashoehenmessung_FB_V01_00_01 EXTENDS Basic_Station_Aktion_FB_V01_00_01
(* Hinweis:
   - Glashoehenmessung der Station mit der Hoehenkontrolle (Messachse)
   - Der Modus kommt aus dem Anlegen bzw. dem Eintransport (epTypeHoehenmessung):
     Positionieren auf Oberkante (2 Sensoren), Vermessen Oberkante (1 Sensor), Vermessen Ober- und Unterkante (2 Sensoren)
   - Am Ende vom Tisch (bMessachseAmEndeVomTisch) fragt eine fehlerhafte Hoehe den Bediener (Quittieren, Scheibe zurueckfahren)
   - Am Ende vom Tisch laeuft die Hoehenmessung nach der Laengenmessung (Reihenfolge in Station_Anlegen_V01_00_01,
     Station_Glaslaengenmessung_V01_00_01 und Station_Glashoehenmessung_V01_00_01)
   - Hubrahmen und Anschlag nur mit den Ausbaustufen bHubrahmen und bAnschlag, sonst muessen sie nicht uebergeben werden
   - Mit dem Vortransport (Option der Station) wird die Scheibe vor der Messung auf den Vorab-Sensor positioniert
*)
VAR_IN_OUT

  // BOOLEAN
  blAnlegenErzwingen : BOOL; // Anlegen soll erzwungen werden (Scheibe wird neu angelegt)

END_VAR
VAR_INPUT

  // BOOLEAN
  bpTasterQuittierung : BOOL; // Station: Taster Fehlmessung quittieren (steigende Flanke)
  bpKnebelZurueck     : BOOL; // Station: Knebel Scheibe zurueckfahren

  // ENUM
  epTypeHoehenmessung : ModusHoehenvermessung_EN; // Modus der Hoehenmessung aus dem Anlegen bzw. Eintransport

  // Bausteine
  Messachse : REFERENCE TO Messachse_FB_V01_00_01;
  Anschlag  : REFERENCE TO ZylinderPneumatik_Anschlag_FB_V01_00_00;
  Hubrahmen : REFERENCE TO ZylinderPneumatik_Riemen_FB_V01_00_00;

END_VAR
VAR_OUTPUT

  // BOOLEAN
  bpAnlegenLampe      : BOOL; // Ampel gruen / Signal Scheibe aufgegeben
  bpSignalFehlmessung : BOOL; // Taster Fehlmessung quittieren (blinkt)
  bpBedienerEingriff  : BOOL; // Aktion wartet auf den Bediener, Handfunktionen (Knebel, Hubrahmen) muessen im Automatikbetrieb greifen

  // REAL
  rpScheibenHoehe       : REAL; // Ergebnis der Vermessung Ober- und Unterkante
  rpAbstandZurNulllinie : REAL;

END_VAR
VAR

  // BOOLEAN
  blAnschlagFehler  : BOOL;
  blHubrahmenFehler : BOOL;
  blHoeheMessbar    : BOOL; // Die Zielhoehe liegt im Messbereich der Hoehenkontrolle
  blMitMessachse    : BOOL; // Messachse beteiligt (Ausbaustufe und Baustein uebergeben)
  blMitAnschlag     : BOOL; // Anschlag beteiligt (Ausbaustufe und Baustein uebergeben)
  blMitHubrahmen    : BOOL; // Hubrahmen beteiligt (Ausbaustufe und Baustein uebergeben)

END_VAR
//-------------------------------------------------------------------------------------------------
// GLASHOEHENMESSUNG
//-------------------------------------------------------------------------------------------------
Eingaenge();

IF ( BasisStationsParameter.bGlashoehenmessung
     AND bpAutomatikAktiv )
THEN

  // - Fehlerbehandlung aller Komponenten (Bei Fehler: Komponente stoppen, Fehlernummer uebernehmen, STEP_900_E)
  Fehlerbehandlung();

  CASE steplAktion OF
    // HOEHENMESSUNG ==================================
    STEP_0_E:
      (* Hinweis:
         - Variablen initalisieren
      *)
      bpFehler := FALSE;
      BasisStationsParameter.eStatusAuftrag := eAuftragAktiv;
      BasisStationsParameter.bGlashoehenmessungAbgeschlossen := FALSE;

      rpScheibenHoehe       := 0.0;
      rpAbstandZurNulllinie := 0.0;

      IF ( BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bVortransport ) THEN
        Glastransport.bpVortransport := TRUE;
        steplAktion := STEP_10_E;
      ELSE
        steplAktion := STEP_20_E;
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_10_E:
      IF ( Glastransport.bpDone ) THEN
        Glastransport.bpVortransport := FALSE;
        steplAktion := STEP_20_E;
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_20_E:
      (* Hinweis:
         - Fuer die Steuerschrittkette muessen wir einmal kurz in eAuftragAktiv wechseln bevor
           in Schritt 800 dann eAuftrakErfolgreich gesetzt werden kann
         - Ohne Hoehenkontrolle wird nicht gemessen
      *)
      IF ( BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bScheibenVermessen
           AND blMitMessachse ) THEN
        steplAktion := STEP_100_E;
      ELSE
        steplAktion := STEP_800_E;
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_100_E:
      (* Hinweis:
         - Je nach gesetzten Modi aus dem Anlegen/Eintransport wird nun entsprechend die Hoehe gemessen
      *)
      CASE epTypeHoehenmessung OF

        Modus_Vermessen_Oberkante_1_Sensor:
          steplAktion := STEP_400_E;

        Modus_Vermessen_OberUndUnterkante_2_Sensoren:
          steplAktion := STEP_600_E;

        ELSE
          // Modus_Positionieren_Auf_Oberkante_2_Sensoren
          steplAktion := STEP_200_E;

      END_CASE

    // HOEHENMESSUNG ==================================
    STEP_200_E:
      (* Hinweis:
         - Messachse nochmal auf Position fahren
      *)
      // - Zielposition: Messachse_FB begrenzt auf den Verfahrbereich
      Messachse.rpZielPosition   := ( BasisStationsParameter.pAuftrag[cWAND_1].rAuftragsHoehe + Messachse.ppParameterBaustein.rKorrekturOffset );
      Messachse.bpPositionierung := TRUE;

      steplAktion := STEP_210_E;

    // HOEHENMESSUNG ==================================
    STEP_210_E:
      IF ( Messachse.bpDone ) THEN
        Messachse.bpPositionierung := FALSE;
        IF ( BasisStationsParameter.stMKs.stStationsAufbau.bMessachseAmEndeVomTisch ) THEN
          steplAktion := STEP_310_E;
        ELSE
          steplAktion := STEP_300_E;
        END_IF
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_300_E:
      (* Hinweis:
         - Auswertung der Sensorik
      *)
      IF ( NOT blHoeheMessbar
           OR ( Messachse.epGlashoehenTyp = eGlasHoeheOK ) )
      THEN
        steplAktion := STEP_800_E;

      ELSE
        // - Zu hoch, zu niedrig oder kein gueltiges Messergebnis: Meldung, Scheibe neu anlegen
        M_MessergebnisMelden( epGlashoehenTyp := Messachse.epGlashoehenTyp );

        BasisStationsParameter.eStatusAuftrag := eAuftragWiederholen;
        steplAktion := STEP_1000_E;
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_310_E:
      (* Hinweis:
         - Auswertung der Sensorik, Messachse am Ende vom Tisch: bei fehlerhafter Hoehe fragt die Station den Bediener
      *)
      IF ( NOT blHoeheMessbar
           OR ( Messachse.epGlashoehenTyp = eGlasHoeheOK ) )
      THEN
        steplAktion := STEP_800_E;

      ELSE
        // - Zu hoch, zu niedrig oder kein gueltiges Messergebnis: Meldung, Bediener entscheidet
        M_MessergebnisMelden( epGlashoehenTyp := Messachse.epGlashoehenTyp );

        steplAktion := STEP_320_E;
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_320_E:
      (* Anmerkung:
         - Ampel
         - Moeglichkeit Fehlmessung quittieren --> Scheibe freigegeben zum Austransport
         - Knebelschalter Glas zurueck auf die Station fahren (Handfunktionen greifen im Automatikbetrieb)
         - Quittiern
      *)
      bpSignalFehlmessung := gbFlashbit05sec;
      bpAnlegenLampe      := gbFlashbit05sec;

      IF ( bpTasterQuittierung ) THEN
        bpAnlegenLampe      := FALSE;
        bpSignalFehlmessung := FALSE;

        steplAktion := STEP_800_E;
      END_IF

      (* Hinweis:
         - Scheibe zurueck fahren [Anlegen wiederholen]
      *)
      IF ( bpKnebelZurueck ) THEN
        steplAktion := STEP_330_E;
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_330_E:
      (* Hinweis:
         - Knebel und Hubrahmen werden von den Handfunktionen der Station bedient
      *)
      bpAnlegenLampe := FALSE;

      IF ( NOT Glastransport.bpSensorAuslauf ) THEN
        bpSignalFehlmessung := TRUE;
      ELSE
        bpSignalFehlmessung := gbFlashbit05sec;
      END_IF

      IF ( bpTasterQuittierung
           AND NOT Glastransport.bpSensorAuslauf )
      THEN
        bpAnlegenLampe      := FALSE;
        bpSignalFehlmessung := FALSE;

        blAnlegenErzwingen := TRUE;

        // - Die Laengenmessung hat vorher "Scheibe OK" gemeldet (Messachse am Ende vom Tisch)
        wSPS2MMITransportstateStation := BasisStationsParameter.stMKs.stStationsNummern.NummerIntern;
        wSPS2MMITRANSPORTSTATE := 0; // Scheibe nicht und wird zurueck geholt
        MsgToMmi(auftragsnr_w := SB0_SPS_TRANSPORTSTATE );

        BasisStationsParameter.eStatusAuftrag := eAuftragWiederholen;

        steplAktion := STEP_1000_E;
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_400_E:
      (* Hinweis:
         - Messachse auf Position fahren
      *)
      Messachse.rpZielPosition := BasisStationsParameter.pAuftrag[cWAND_1].rAuftragsHoehe - Messachse.ppParameterBaustein.rStreckePositionieren;
      Messachse.bpPositionierung := TRUE;

      steplAktion := STEP_410_E;

    // HOEHENMESSUNG ==================================
    STEP_410_E:
      IF ( Messachse.bpDone ) THEN
        Messachse.bpPositionierung := FALSE;
        steplAktion := STEP_420_E;
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_420_E:
      (* Hinweis:
         - Messung starten
      *)
      Messachse.rpZielPosition := BasisStationsParameter.pAuftrag[cWAND_1].rAuftragsHoehe;
      Messachse.bpVermessen_Oberkante_1_Sensor := TRUE;

      steplAktion := STEP_430_E;

    // HOEHENMESSUNG ==================================
    STEP_430_E:
      (* Hinweis:
         - Messende abwarten
      *)
      IF ( Messachse.bpDone ) THEN
        Messachse.bpVermessen_Oberkante_1_Sensor := FALSE;
        steplAktion := STEP_500_E;
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_500_E:
      (* Hinweis:
         - Auswertung der Messung
      *)
      IF ( NOT blHoeheMessbar
           OR ( Messachse.epGlashoehenTypMode2 = eGlasHoeheOK ) )
      THEN
        steplAktion := STEP_800_E;

      ELSE
        // - Zu hoch, zu niedrig oder kein gueltiges Messergebnis: Meldung, Scheibe neu anlegen
        M_MessergebnisMelden( epGlashoehenTyp := Messachse.epGlashoehenTypMode2 );

        BasisStationsParameter.eStatusAuftrag := eAuftragWiederholen;
        steplAktion := STEP_1000_E;
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_600_E:
      (* Hinweis:
         - Messachse verfahren lassen um Scheibenkanten zu suchen
      *)
      Messachse.rpErwarteteScheibenHoehe := BasisStationsParameter.pAuftrag[cWAND_1].rAuftragsHoehe;
      Messachse.bpVermessen_OberUndUnterkante_2_Sensoren := TRUE;

      steplAktion := STEP_610_E;

    // HOEHENMESSUNG ==================================
    STEP_610_E:
      (* Hinweis:
         - Scheibenkantensuche abgeschlossen
      *)
      IF ( Messachse.bpVermessenAbgeschlossen ) THEN
        Messachse.bpVermessen_OberUndUnterkante_2_Sensoren := FALSE;

        rpScheibenHoehe       := Messachse.rlMessErgebnis;
        rpAbstandZurNulllinie := Messachse.rlScheibenunterkante - Messachse.ppParameterBaustein.rAbstandSensorenOberUndUnterkante;

        steplAktion := STEP_700_E;
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_700_E:
      (* Hinweis:
         - Auswertung der Scheibenkantensuche
      *)
      IF ( NOT blHoeheMessbar
           OR ( Messachse.epGlashoehenTypMode2 = eGlasHoeheOK ) )
      THEN
        steplAktion := STEP_800_E;

      ELSE
        // - Zu hoch, zu niedrig oder Glasvermessung fehlerhaft (eGlasMessungWiederholen): Meldung, Scheibe neu anlegen
        M_MessergebnisMelden( epGlashoehenTyp := Messachse.epGlashoehenTypMode2 );

        BasisStationsParameter.eStatusAuftrag := eAuftragWiederholen;
        steplAktion := STEP_1000_E;
      END_IF

    // HOEHENMESSUNG ==================================
    STEP_800_E:
      (* Hinweis:
         - Auftragsstatus setzen und beenden
      *)
      BasisStationsParameter.eStatusAuftrag := eAuftragErfolgreich;

      steplAktion := STEP_1000_E;

    // HOEHENMESSUNG ==================================
    STEP_900_E:
      bpFehler := TRUE;
      BasisStationsParameter.eStatusAuftrag := eAuftragFehler;

      BasisStationsParameter.bFehler := TRUE;

    // HOEHENMESSUNG ==================================
    STEP_1000_E:
      BasisStationsParameter.bGlashoehenmessungAbgeschlossen := TRUE;

  // HOEHENMESSUNG ==================================
  END_CASE

  // Waehrend ein fehlerhaftes Messergebnis quittiert oder die Scheibe zurueckgefahren wird: Handfunktionen greifen
  bpBedienerEingriff := ( steplAktion = STEP_320_E ) OR ( steplAktion = STEP_330_E );

ELSE

  bpBedienerEingriff := FALSE;

  IF( steplAktion > STEP_0_E )THEN

    IF ( blMitMessachse ) THEN
      Messachse.bpPositionierung := FALSE;
      Messachse.bpVermessen_Oberkante_1_Sensor := FALSE;
      Messachse.bpVermessen_OberUndUnterkante_2_Sensoren := FALSE;
    END_IF

    Glastransport.bpVortransport := FALSE;

    bpFehler            := FALSE;
    bpAnlegenLampe      := FALSE;
    bpSignalFehlmessung := FALSE;

    BasisStationsParameter.bGlashoehenmessungAbgeschlossen := FALSE;

    steplAktion := STEP_0_E;
  END_IF

END_IF
END_FUNCTION_BLOCK