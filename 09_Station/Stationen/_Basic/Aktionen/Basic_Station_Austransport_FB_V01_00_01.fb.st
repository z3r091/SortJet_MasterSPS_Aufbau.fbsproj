(* METADATA
{
	"v3Meta": {
		"objectGuid": "281ccc1c-3965-40cf-8682-0228b96383da"
	}
}
*)
FUNCTION_BLOCK Basic_Station_Austransport_FB_V01_00_01 EXTENDS Basic_Station_Aktion_FB_V01_00_01
VAR_INPUT

  // Bausteine
  Kippen          : REFERENCE TO Kippen_FB_V01_00_00;
  Hub             : REFERENCE TO Hub_FB_V01_00_00;
  Geblaese        : REFERENCE TO Geblaese_Schuetz_FB_V01_00_00;

  (* Hinweis:
     - Nur mit der Ausbaustufe bMessachse wird die Referenz benutzt,
       ohne diese Ausbaustufe muss die Station sie nicht uebergeben
  *)
  Messachse       : REFERENCE TO Messachse_FB_V01_00_01;

  (* Hinweis:
     - Nur mit der Ausbaustufe bDurchlaufSperreZumNachfolger wird die Referenz benutzt,
       ohne diese Ausbaustufe muss die Station sie nicht uebergeben
  *)
  Abschrankung      : REFERENCE TO ZylinderPneumatik_FB_V01_00_00;

END_VAR
VAR

  // BOOLEAN
  blQuelleWandLeer        : BOOL; // Auftrag: die Quellstation ist nach dem Austransport leer
  blVortransportGestartet : BOOL; // Vortransport vor dem Austransport (Option der Station) laeuft gemeinsam mit den Vorbewegungen
  blMessachseFertig       : BOOL; // Messachse auf Position oder nicht vorhanden
  blMitMessachse          : BOOL; // Messachse beteiligt (Ausbaustufe und Baustein uebergeben)
  blMitAbschrankung       : BOOL; // Austransport zum Nachfolger durch die bewegliche Abschrankung (Baustein uebergeben)
  blAbschrankungFertig    : BOOL; // Abschrankung in der Endlage oder nicht beteiligt

  // Steps_TE
  steplAktionMerker : STEPS_TE; // Schrittwechsel erkennen (Zeitueberwachung neu starten)

  // TIMER
  tonlUeberwachungSchritt : TON; // Zeitueberwachung der Wartestellen

END_VAR
VAR CONSTANT

  // TIME
  cZEIT_UEBERWACHUNG_SCHRITT : TIME := T#120S; // Gesamtueberwachung je Warteschritt (die Komponenten ueberwachen sich selbst)

END_VAR
//-------------------------------------------------------------------------------------------------
// AUSTRANSPORT
//-------------------------------------------------------------------------------------------------
Eingaenge();

IF ( BasisStationsParameter.bAustransport[wWand]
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
    // AUSTRANSPORT =====================
    STEP_0_E:
      (* Hinweis:
         - Geblaese aktiv und die Querfahrt hat die Zielposition erreicht (ohne Querfahrt immer erreicht)
      *)
      bpFehler := FALSE;
      blVortransportGestartet := FALSE;

      IF ( bpGeblaeseAktiv
           AND bpZielPositionErreicht )
      THEN
        M_KippenStoppen( Kippen := Kippen );
        bpDrosselklappeOeffnen := TRUE;

        steplAktion := STEP_10_E;
      END_IF

    // AUSTRANSPORT =====================
    STEP_10_E:
      (* Hinweis:
         - Ansteuerung Kippen
         - Hub auf die Sollposition des Auftrags fahren (nur Oben / Unten, sonst keine Bewegung)
         - Messachse auf die Auftragshoehe fahren (Messachse_FB begrenzt auf den Verfahrbereich)
         - Vortransport (Option der Station): Scheibe vor dem Austransport positionieren,
           laeuft gemeinsam mit den Bewegungen
      *)
      M_KippenStarten( Kippen         := Kippen,
                       epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eKippen_SollPosition );

      M_HubStarten( Hub            := Hub,
                    epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eHub );

      IF ( blMitMessachse ) THEN
        Messachse.rpZielPosition   := BasisStationsParameter.pAuftrag[wWand].rAuftragsHoehe + Messachse.ppParameterBaustein.rKorrekturOffset;
        Messachse.bpPositionierung := TRUE;
      END_IF

      blVortransportGestartet := BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bVortransport;
      Glastransport.pAuftrag                   := BasisStationsParameter.pAuftrag[wWand];
      Glastransport.bpVortransport             := blVortransportGestartet AND NOT BasisStationsParameter.bRueckwaertsTransportieren[wWand];
      Glastransport.bpVortransportRueckwaertig := blVortransportGestartet AND     BasisStationsParameter.bRueckwaertsTransportieren[wWand];

      steplAktion := STEP_20_E;

    // AUSTRANSPORT =====================
    STEP_20_E:
      (* Hinweis:
         - Warten bis die Bewegungen und der Vortransport fertig sind
         - Der Vortransport wird abgebrochen, sobald der Empfaenger bereit zum Eintransport ist
         - Zeitueberwachung nur, solange nicht auf den Nachfolger gewartet wird
           (Abschrankung und Vortransport warten auf bBereitZumEintransport, das darf beliebig lange dauern)
      *)
      tonlUeberwachungSchritt( IN := (    BasisStationsParameter.InGlasTransportNachfolger[wWand].bBereitZumEintransport
                                       OR NOT ( blMitAbschrankung OR blVortransportGestartet ) ),
                               PT := cZEIT_UEBERWACHUNG_SCHRITT );

      blMessachseFertig := TRUE;

      IF ( blMitMessachse ) THEN
        blMessachseFertig := Messachse.bpDone;
      END_IF

      (* Hinweis:
         - Bewegliche Abschrankung zum Nachfolger erst oeffnen (einfahren), wenn der Nachfolger bereit zum Eintransport ist
           (z.B. Drehstation steht in der Zielposition), vorher bleibt sie geschlossen
      *)
      blAbschrankungFertig := TRUE;

      IF ( blMitAbschrankung ) THEN
        // Erst auswerten, dann Kommando setzen: ein altes bpDone darf im Zyklus des Startens nicht als fertig zaehlen
        blAbschrankungFertig := ( Abschrankung.bpStartEinfahren AND Abschrankung.bpDone );

        IF ( BasisStationsParameter.InGlasTransportNachfolger[wWand].bBereitZumEintransport ) THEN
          Abschrankung.bpStartAusfahren := FALSE;
          Abschrankung.bpStartEinfahren := TRUE;
        END_IF
      END_IF

      Glastransport.bpAbbruchVortransport := blVortransportGestartet AND BasisStationsParameter.InGlasTransportNachfolger[wWand].bBereitZumEintransport;

      IF ( M_KippenFertig( Kippen := Kippen )
           AND blMessachseFertig
           AND blAbschrankungFertig
           AND M_HubFertig( Hub := Hub )
           AND ( Glastransport.bpDone OR NOT blVortransportGestartet ) )
      THEN
        M_KippenStoppen( Kippen := Kippen );
        M_HubStoppen( Hub := Hub );

        Glastransport.bpAbbruchVortransport      := FALSE;
        Glastransport.bpVortransport             := FALSE;
        Glastransport.bpVortransportRueckwaertig := FALSE;
        blVortransportGestartet                  := FALSE;

        IF ( blMitMessachse ) THEN
          Messachse.bpPositionierung := FALSE;
        END_IF

        steplAktion := STEP_100_E;
      END_IF

      (* Fehlerbehandlung:
         - Zeitueberwachung Vorbewegungen / Vortransport
      *)
      IF ( tonlUeberwachungSchritt.Q ) THEN
        BasisStationsParameter.awFehlerInformationen[1] := TO_WORD( steplAktion );
        BasisStationsParameter.wFehlerNummer := cMELDUNG_STATION_ABLAUF_ZEITUEBERSCHREITUNG;
        steplAktion := STEP_900_E;
      END_IF

    // AUSTRANSPORT =====================
    STEP_100_E:
      (* Hinweis:
         - Austransport starten
      *)
      Glastransport.pAuftrag := BasisStationsParameter.pAuftrag[wWand];
      Glastransport.bpAustransport             := BasisStationsParameter.bAustransport[wWand] AND NOT BasisStationsParameter.bRueckwaertsTransportieren[wWand];
      Glastransport.bpAustransportRueckwaertig := BasisStationsParameter.bAustransport[wWand] AND     BasisStationsParameter.bRueckwaertsTransportieren[wWand];

      steplAktion := STEP_110_E;

    // AUSTRANSPORT =====================
    STEP_110_E:
      (* Hinweis:
         - Bei letzter Scheibe und Station leer -> Kippen
      *)
      IF ( Glastransport.bpFreigabeFremdprozess
           AND BasisStationsParameter.pAuftrag[wWand].bLetzteScheibe
           AND blQuelleWandLeer )
      THEN
        // - Kippen und Hub vorzeitig auf die Sollposition nach dem Austransport fahren
        M_KippenStarten( Kippen         := Kippen,
                         epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eKippen_SollPosition_NachAustransport );

        M_HubStarten( Hub            := Hub,
                      epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eHub_NachAustransport );
      END_IF

      (* Hinweis:
         - Austransport abgeschlossen
      *)
      IF ( Glastransport.bpDone ) THEN
        Glastransport.bpAustransport             := FALSE;
        Glastransport.bpAustransportRueckwaertig := FALSE;
        bpDrosselklappeOeffnen                   := FALSE;

        (* Hinweis:
           - Bewegliche Abschrankung zum Nachfolger schliessen (ausfahren)
        *)
        IF ( blMitAbschrankung ) THEN
          Abschrankung.bpStartEinfahren := FALSE;
          Abschrankung.bpStartAusfahren := TRUE;
        END_IF

        steplAktion := STEP_200_E;

      END_IF

    // AUSTRANSPORT =====================
    STEP_200_E:
      (* Hinweis:
         - Austransport ist vorbei: die Achsen des Glastransports abnullen (Zaehlerueberlauf des Gebers),
           ein Slave-Antrieb des eigenen Glastransports wird dabei vom Master abgekoppelt
         - Nur nach dem Austransport, nie im Eintransport
         - Bei letzter Scheibe und Station leer -> Kippen, gemeinsam mit dem Abnullen
      *)
      Glastransport.bpReferenz := TRUE;

      IF BasisStationsParameter.pAuftrag[wWand].bLetzteScheibe
         AND blQuelleWandLeer
      THEN
        // - Kippen und Hub auf die Sollposition nach dem Austransport fahren
        M_KippenStarten( Kippen         := Kippen,
                         epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eKippen_SollPosition_NachAustransport );

        M_HubStarten( Hub            := Hub,
                      epZielPosition := BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eHub_NachAustransport );
      END_IF

      steplAktion := STEP_210_E;

    // AUSTRANSPORT =====================
    STEP_210_E:
      (* Hinweis:
         - Warten bis Nachbewegungen, Abnullen und Abschrankung fertig sind
      *)
      tonlUeberwachungSchritt( IN := TRUE, PT := cZEIT_UEBERWACHUNG_SCHRITT );

      blAbschrankungFertig := TRUE;

      IF ( blMitAbschrankung ) THEN
        blAbschrankungFertig := Abschrankung.bpDone;
      END_IF

      IF ( M_KippenFertig( Kippen := Kippen )
           AND M_HubFertig( Hub := Hub )
           AND Glastransport.bpDone
           AND blAbschrankungFertig )
      THEN
        M_KippenStoppen( Kippen := Kippen );
        M_HubStoppen( Hub := Hub );

        Glastransport.bpReferenz := FALSE;

        IF ( blMitAbschrankung ) THEN
          Abschrankung.bpStartAusfahren := FALSE;
        END_IF

        steplAktion := STEP_1000_E;
      END_IF

      (* Fehlerbehandlung:
         - Zeitueberwachung Nachbewegungen / Abnullen / Abschrankung schliessen
      *)
      IF ( tonlUeberwachungSchritt.Q ) THEN
        BasisStationsParameter.awFehlerInformationen[1] := TO_WORD( steplAktion );
        BasisStationsParameter.wFehlerNummer := cMELDUNG_STATION_ABLAUF_ZEITUEBERSCHREITUNG;
        steplAktion := STEP_900_E;
      END_IF

    // AUSTRANSPORT =====================
    STEP_900_E:
      bpFehler := TRUE;
      bpDrosselklappeOeffnen := FALSE;
      BasisStationsParameter.bFehler := TRUE;

    // AUSTRANSPORT =====================
    STEP_1000_E:
      BasisStationsParameter.bAustransportAbgeschlossen[wWand] := TRUE;

  // AUSTRANSPORT =====================
  END_CASE
ELSE

  IF (steplAktion > STEP_0_E) THEN
    bpFehler := FALSE;
    bpDrosselklappeOeffnen := FALSE;
    BasisStationsParameter.bAustransportAbgeschlossen[wWand] := FALSE;

    Glastransport.bpAustransport             := FALSE;
    Glastransport.bpAustransportRueckwaertig := FALSE;
    Glastransport.bpVortransport             := FALSE;
    Glastransport.bpVortransportRueckwaertig := FALSE;
    Glastransport.bpAbbruchVortransport      := FALSE;
    Glastransport.bpReferenz                 := FALSE;
    blVortransportGestartet                  := FALSE;

    M_KippenStoppen( Kippen := Kippen );
    M_HubStoppen( Hub := Hub );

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