(* METADATA
{
	"v3Meta": {
		"objectGuid": "0e6ffebb-2f8e-4d3e-883f-b07758de8e3e"
	}
}
*)
FUNCTION_BLOCK Basic_Station_Eintransport_FB_V01_00_01 EXTENDS Basic_Station_Aktion_FB_V01_00_01
VAR_INPUT

  // Bausteine
  Kippen          : REFERENCE TO Kippen_FB_V01_00_00;
  Hub             : REFERENCE TO Hub_FB_V01_00_00;
  Roellchenleiste : REFERENCE TO ZylinderPneumatik_3Wege_FB_V01_00_00;
  Wandverstellung : REFERENCE TO ZylinderPneumatik_3Wege_FB_V01_00_00;
  Geblaese        : REFERENCE TO Geblaese_Schuetz_FB_V01_00_00;

  (* Hinweis:
     - Nur mit den Ausbaustufen bMessachse und bTransportVerstellung wird die Referenz benutzt,
       ohne diese Ausbaustufe muss die Station sie nicht uebergeben
  *)
  Messachse         : REFERENCE TO Messachse_FB_V01_00_01;
  Dickenverstellung : REFERENCE TO ZylinderPneumatik_3Wege_FB_V01_00_00;

  (* Hinweis:
     - Nur mit der Ausbaustufe bDurchlaufSperreZumNachfolger wird die Referenz benutzt,
       ohne diese Ausbaustufe muss die Station sie nicht uebergeben
  *)
  Abschrankung      : REFERENCE TO ZylinderPneumatik_FB_V01_00_00;

END_VAR
VAR

  // BOOLEAN
  blVortransportGestartet : BOOL; // Vortransport zum Vorab-Sensor laeuft gemeinsam mit den Nachbewegungen
  blMessachseFertig       : BOOL; // Messachse auf Position oder nicht vorhanden
  blDickenverstellungFertig : BOOL; // Dickenverstellung auf Position oder nicht vorhanden
  blMitMessachse            : BOOL; // Messachse beteiligt (Ausbaustufe und Baustein uebergeben)
  blMitDickenverstellung    : BOOL; // Dickenverstellung beteiligt (Ausbaustufe der Wand und Baustein uebergeben)
  blMitAbschrankung         : BOOL; // Rueckwaertiger Eintransport vom Nachfolger durch die bewegliche Abschrankung (Baustein uebergeben)
  blAbschrankungFertig      : BOOL; // Abschrankung in der Endlage oder nicht beteiligt
  blLangsamKippenNachEintransport : BOOL; // Auftrag: nach dem Eintransport langsam kippen (90 / 84 Grad und duennes oder hohes Glas)

  // Steps_TE
  steplAktionMerker : STEPS_TE; // Schrittwechsel erkennen (Zeitueberwachung neu starten)

  // TIMER
  tonlUeberwachungSchritt : TON; // Zeitueberwachung der Wartestellen

END_VAR
VAR CONSTANT

  // TIME
  cZEIT_UEBERWACHUNG_SCHRITT : TIME := T#120S; // Gesamtueberwachung je Warteschritt (die Komponenten ueberwachen sich selbst)

  // REAL
  cGLASDICKE_LANGSAM_KIPPEN : REAL := 3.0;    // [mm] Glasdicke kleiner -> langsam kippen (90 / 84 Grad nach dem Eintransport)
  cGLASHOEHE_LANGSAM_KIPPEN : REAL := 1200.0; // [mm] Auftragshoehe groesser -> langsam kippen (90 / 84 Grad nach dem Eintransport)

END_VAR
//-------------------------------------------------------------------------------------------------
// EINTRANSPORT
//-------------------------------------------------------------------------------------------------
Eingaenge();

IF ( BasisStationsParameter.bEintransport[wWand]
     AND bpAutomatikAktiv )
THEN

  // - Fehlerbehandlung aller Komponenten (Bei Fehler: Komponente stoppen, Fehlernummer uebernehmen, STEP_900_E)
  Fehlerbehandlung();

  // - Zeitueberwachung der Wartestellen: Timer bei jedem Schrittwechsel neu starten
  IF ( steplAktion <> steplAktionMerker ) THEN
    tonlUeberwachungSchritt( IN := FALSE );
    steplAktionMerker := steplAktion;
  END_IF

  CASE steplAktion OF
    // EINTRANSPORT ===============================
    STEP_0_E:
      (* Hinweis:
         - Variablen zuruecksetzen
      *)
      bpFehler := FALSE;
      blVortransportGestartet := FALSE;

      (* Hinweis:
         - Pruefen ob die Querfahrt die Zielposition erreicht hat (ohne Querfahrt immer erreicht)
      *)
      IF ( bpZielPositionErreicht ) THEN
        steplAktion := STEP_10_E;
      END_IF

    // EINTRANSPORT ===============================
    STEP_10_E:
      (* Hinweis:
         - Pruefen ob die Geblase aktiv sind
      *)
      IF ( bpGeblaeseAktiv ) THEN
        bpDrosselklappeOeffnen := TRUE;

        Roellchenleiste.epOeffnungsStellung := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eDickenverstellung;
        Roellchenleiste.bpStartPneumatik := TRUE;

        Wandverstellung.epOeffnungsStellung := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eDickenverstellung;
        Wandverstellung.bpStartPneumatik := TRUE;

        (* Hinweis:
           - Dickenverstellung nach der Glasdicke aus dem Auftrag (entschieden in der Basis-Schrittkette)
           - Messachse auf die Auftragshoehe fahren (Messachse_FB begrenzt auf den Verfahrbereich)
        *)
        IF ( blMitDickenverstellung ) THEN
          Dickenverstellung.epOeffnungsStellung := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eDickenverstellung;
          Dickenverstellung.bpStartPneumatik := TRUE;
        END_IF

        IF ( blMitMessachse ) THEN
          Messachse.rpZielPosition   := BasisStationsParameter.pAuftrag[wWand].rAuftragsHoehe + Messachse.ppParameterBaustein.rKorrekturOffset;
          Messachse.bpPositionierung := TRUE;
        END_IF

        // - Kippen auf die Sollposition des Auftrags fahren
        M_KippenStarten( Kippen         := Kippen,
                         epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eKippen_SollPosition );

        // - Hub auf die Sollposition des Auftrags fahren (nur Oben / Unten, sonst keine Bewegung)
        M_HubStarten( Hub            := Hub,
                      epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eHub );

        (* Hinweis:
           - Bewegliche Abschrankung zum Nachfolger oeffnen (einfahren)
        *)
        IF ( blMitAbschrankung ) THEN
          Abschrankung.bpStartAusfahren := FALSE;
          Abschrankung.bpStartEinfahren := TRUE;
        END_IF

        steplAktion := STEP_20_E;
      END_IF

    // EINTRANSPORT ===============================
    STEP_20_E:
      tonlUeberwachungSchritt( IN := TRUE, PT := cZEIT_UEBERWACHUNG_SCHRITT );

      blMessachseFertig         := TRUE;
      blDickenverstellungFertig := TRUE;
      blAbschrankungFertig      := TRUE;

      IF ( blMitMessachse ) THEN
        blMessachseFertig := Messachse.bpDone;
      END_IF

      IF ( blMitDickenverstellung ) THEN
        blDickenverstellungFertig := Dickenverstellung.bpDone;
      END_IF

      IF ( blMitAbschrankung ) THEN
        blAbschrankungFertig := Abschrankung.bpDone;
      END_IF

      IF ( M_KippenFertig( Kippen := Kippen )
           AND blMessachseFertig
           AND blDickenverstellungFertig
           AND blAbschrankungFertig
           AND ( Roellchenleiste.bpDone OR NOT BasisStationsParameter.stMKs.stStationsAufbau.bRoellchenleiste[wWand] )
           AND ( Wandverstellung.bpDone OR NOT BasisStationsParameter.stMKs.stStationsAufbau.bWandverstellung[wWand] )
           AND M_HubFertig( Hub := Hub ) )
      THEN
        Roellchenleiste.bpStartPneumatik := FALSE;
        Wandverstellung.bpStartPneumatik := FALSE;

        M_KippenStoppen( Kippen := Kippen );
        M_HubStoppen( Hub := Hub );

        IF ( blMitDickenverstellung ) THEN
          Dickenverstellung.bpStartPneumatik := FALSE;
        END_IF

        IF ( blMitMessachse ) THEN
          Messachse.bpPositionierung := FALSE;
        END_IF

        steplAktion := STEP_100_E;
      END_IF

      (* Fehlerbehandlung:
         - Zeitueberwachung Vorbewegungen
      *)
      IF ( tonlUeberwachungSchritt.Q ) THEN
        BasisStationsParameter.awFehlerInformationen[1] := TO_WORD( steplAktion );
        BasisStationsParameter.wFehlerNummer := cMELDUNG_STATION_ABLAUF_ZEITUEBERSCHREITUNG;
        steplAktion := STEP_900_E;
      END_IF

    // EINTRANSPORT =====================
    STEP_100_E:
      // ---------------------------------------------------------------------------------------
      //  STARTEN DES EINTRANSPORTS
      //
      //  Hinweis:
      //  - n/c
      // ---------------------------------------------------------------------------------------
      Glastransport.eGlastyp                   := BasisStationsParameter.wGlasTyp[wWand];
      Glastransport.bpScheibentrennen          := BasisStationsParameter.bScheibentrennen[wWand];
      Glastransport.pAuftrag                   := BasisStationsParameter.pAuftrag[wWand];
      Glastransport.bpEintransport             := BasisStationsParameter.bEintransport[wWand] AND NOT BasisStationsParameter.bRueckwaertsTransportieren[wWand];
      Glastransport.bpEintransportRueckwaertig := BasisStationsParameter.bEintransport[wWand] AND     BasisStationsParameter.bRueckwaertsTransportieren[wWand];

      steplAktion := STEP_110_E;

    // EINTRANSPORT =====================
    STEP_110_E:
      IF  ( Glastransport.bpFreigabeFremdprozess
            AND BasisStationsParameter.pAuftrag[wWand].bLetzteScheibe )
      THEN
        // - Kippen und Hub vorzeitig auf die Sollposition nach dem Eintransport fahren (Richtung ist invertiert zur Eintransport-Position)
        M_KippenStarten( Kippen          := Kippen,
                         epZielPosition  := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eKippen_SollPosition_NachEintransport,
                         bpLangsamKippen := blLangsamKippenNachEintransport );

        M_HubStarten( Hub            := Hub,
                      epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eHub_NachEintransport );
      END_IF

      IF ( Glastransport.bpDone ) THEN
        Glastransport.bpEintransport             := FALSE;
        Glastransport.bpEintransportRueckwaertig := FALSE;
        bpDrosselklappeOeffnen                   := FALSE;

        (* Hinweis:
           - Bewegliche Abschrankung zum Nachfolger schliessen (ausfahren)
        *)
        IF ( blMitAbschrankung ) THEN
          Abschrankung.bpStartEinfahren := FALSE;
          Abschrankung.bpStartAusfahren := TRUE;
        END_IF

        steplAktion := STEP_150_E;
      END_IF

    // EINTRANSPORT =====================
    STEP_150_E:
      (* Hinweis:
         - Warten bis die bewegliche Abschrankung geschlossen ist (ohne Abschrankung sofort weiter)
      *)
      tonlUeberwachungSchritt( IN := TRUE, PT := cZEIT_UEBERWACHUNG_SCHRITT );

      blAbschrankungFertig := TRUE;

      IF ( blMitAbschrankung ) THEN
        blAbschrankungFertig := Abschrankung.bpDone;
      END_IF

      IF ( blAbschrankungFertig ) THEN
        IF ( blMitAbschrankung ) THEN
          Abschrankung.bpStartAusfahren := FALSE;
        END_IF

        IF ( BasisStationsParameter.pAuftrag[wWand].bLetzteScheibe) THEN
          steplAktion := STEP_200_E;
        ELSE
          steplAktion := STEP_1000_E;
        END_IF
      END_IF

      (* Fehlerbehandlung:
         - Zeitueberwachung Abschrankung schliessen
      *)
      IF ( tonlUeberwachungSchritt.Q ) THEN
        BasisStationsParameter.awFehlerInformationen[1] := TO_WORD( steplAktion );
        BasisStationsParameter.wFehlerNummer := cMELDUNG_STATION_ABLAUF_ZEITUEBERSCHREITUNG;
        steplAktion := STEP_900_E;
      END_IF

    // EINTRANSPORT =====================
    STEP_200_E:
      // ---------------------------------------------------------------------------------------
      //  OPTIONAL - KOMPONENTEN STEUERUNG
      //
      //  Hinweis:
      //  - Ausrichtung der Station fuer den Austransport
      //  - Der Vortransport zum Vorab-Sensor laeuft gleichzeitig mit den Nachbewegungen
      // ---------------------------------------------------------------------------------------

      // - Kippen und Hub auf die Sollposition nach dem Eintransport fahren (Richtung ist invertiert zur Eintransport-Position)
      M_KippenStarten( Kippen          := Kippen,
                       epZielPosition  := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eKippen_SollPosition_NachEintransport,
                       bpLangsamKippen := blLangsamKippenNachEintransport );

      M_HubStarten( Hub            := Hub,
                    epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eHub_NachEintransport );

      (* Hinweis:
         - Auslauf-Vorab (rueckwaerts Einlauf-Vorab): nach dem Sammeln positioniert der Vortransport die Scheibe auf den Vorab-Sensor
      *)
      blVortransportGestartet := (     (     NOT BasisStationsParameter.bRueckwaertsTransportieren[wWand]
                                         AND ( BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eGlastransport = eGlastransport_AufAuslaufVorab ) )
                                   OR  (     BasisStationsParameter.bRueckwaertsTransportieren[wWand]
                                         AND ( BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eGlastransport = eGlastransport_AufEinlaufVorab ) ) );
      Glastransport.bpVortransport             := blVortransportGestartet AND NOT BasisStationsParameter.bRueckwaertsTransportieren[wWand];
      Glastransport.bpVortransportRueckwaertig := blVortransportGestartet AND     BasisStationsParameter.bRueckwaertsTransportieren[wWand];

      steplAktion := STEP_210_E;

    // EINTRANSPORT =====================
    STEP_210_E:
      (* Hinweis:
         - Warten bis die Nachbewegungen und der Vortransport fertig sind
      *)
      tonlUeberwachungSchritt( IN := TRUE, PT := cZEIT_UEBERWACHUNG_SCHRITT );

      IF ( M_KippenFertig( Kippen := Kippen )
           AND M_HubFertig( Hub := Hub )
           AND ( Glastransport.bpDone OR NOT blVortransportGestartet ) )
      THEN
        M_KippenStoppen( Kippen := Kippen );
        M_HubStoppen( Hub := Hub );

        Glastransport.bpVortransport             := FALSE;
        Glastransport.bpVortransportRueckwaertig := FALSE;
        blVortransportGestartet                  := FALSE;
        steplAktion := STEP_1000_E;
      END_IF

      (* Fehlerbehandlung:
         - Zeitueberwachung Nachbewegungen / Vortransport
      *)
      IF ( tonlUeberwachungSchritt.Q ) THEN
        BasisStationsParameter.awFehlerInformationen[1] := TO_WORD( steplAktion );
        BasisStationsParameter.wFehlerNummer := cMELDUNG_STATION_ABLAUF_ZEITUEBERSCHREITUNG;
        steplAktion := STEP_900_E;
      END_IF

    // EINTRANSPORT =====================
    STEP_900_E:
      bpFehler := TRUE;
      bpDrosselklappeOeffnen := FALSE;
      BasisStationsParameter.bFehler := TRUE;

    // EINTRANSPORT =====================
    STEP_1000_E:
      BasisStationsParameter.bEintransportAbgeschlossen[wWand] := TRUE;

  // EINTRANSPORT =====================
  END_CASE
ELSE

  IF (steplAktion > STEP_0_E) THEN
    bpFehler := FALSE;
    bpDrosselklappeOeffnen := FALSE;
    BasisStationsParameter.bEintransportAbgeschlossen[wWand] := FALSE;

    Roellchenleiste.bpStartPneumatik         := FALSE;
    Wandverstellung.bpStartPneumatik         := FALSE;
    Glastransport.bpEintransport             := FALSE;
    Glastransport.bpEintransportRueckwaertig := FALSE;
    Glastransport.bpVortransport             := FALSE;
    Glastransport.bpVortransportRueckwaertig := FALSE;
    blVortransportGestartet                  := FALSE;

    M_KippenStoppen( Kippen := Kippen );
    M_HubStoppen( Hub := Hub );

    IF ( blMitDickenverstellung ) THEN
      Dickenverstellung.bpStartPneumatik := FALSE;
    END_IF

    IF ( blMitMessachse ) THEN
      Messachse.bpPositionierung := FALSE;
    END_IF

    IF ( __ISVALIDREF( Abschrankung )
         AND BasisStationsParameter.stMKs.stStationsAufbau.bDurchlaufSperreZumNachfolger )
    THEN
      Abschrankung.bpStartEinfahren := FALSE;
      Abschrankung.bpStartAusfahren := FALSE;
    END_IF

    steplAktion := STEP_0_E;
  END_IF

END_IF
END_FUNCTION_BLOCK