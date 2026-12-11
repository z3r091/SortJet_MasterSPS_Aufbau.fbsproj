(* METADATA
{
	"v3Meta": {
		"objectGuid": "9d981f6a-9183-4e51-97c9-9ba0762b8a4e"
	}
}
*)
PROGRAM VisuInbetriebnahme_PRG
VAR

  // WORD
  wlI, wlR, wlW         : WORD;
  wlZ                   : WORD;   // Zeile in den Visu-Listen
  wlAnzahl, wlAktiv     : WORD;
  wlAnzahlSh, wlAktivSh : WORD;
  wlSchritt             : WORD;
  awlLogLetzter         : ARRAY[0..7] OF WORD;
  awlLogAnzahlAlt       : ARRAY[0..7] OF WORD;

  // BOOL
  blLogInit             : BOOL;
  blSpalteNeu           : BOOL;
  blUnbenutzt           : BOOL;
  blFehler              : BOOL;
  blWarnung             : BOOL;
  blAnzeige             : BOOL;   // Visu aktiv (VISU_VARS.bgVisuAktiv): reine Anzeigetexte / Tabellen aufbereiten

  // STRING
  slText                : STRING(120);
  fbSb                  : StringBuilder_FB; // Texte ohne CONCAT
  aslLogKopfAlt         : ARRAY[0..7] OF STRING(60);

  // ENUM
  elGruppe              : Fehlerkategorien_EN;

  // TRIGGER

  // Ablauftests
  wlAK                  : WORD;
  wlMaske               : WORD;
  wlNr                  : WORD;
  blAktiv               : BOOL;
  blStationGueltig      : BOOL;
  blShuttleGueltig      : BOOL;
  blStAnlegenFehler     : BOOL;
  blStStationFehler     : BOOL;
  blStStationWarnung    : BOOL;
  blShPosFehler         : BOOL;
  blShTransportFehler   : BOOL;
  slStAnlegen           : STRING(120);
  slStStation           : STRING(120);
  slShPos               : STRING(120);
  slShTransport         : STRING(120);

END_VAR
// *************************************************************************************************
// DATENAUFBEREITUNG FUER DIE INBETRIEBNAHME-VISUS
// - Status (Systemcheck), Auftraege_Stationen, Schrittketten_Logger, Scheiben_Quittierung, WatchIO
// - Die Visus verwenden VISU_IB bzw. VISU_VARS
// *************************************************************************************************

(* Hinweis:
   - Reine Anzeige (Tabellen, Texte mit CONCAT) nur wenn eine Visu aktiv ist (VISU_VARS.bgVisuAktiv, s. SlowTask)
   - Plausibilitaetspruefungen und Tasten laufen weiterhin in jedem Zyklus
*)
blAnzeige := VISU_VARS.bgVisuAktiv;

IF blAnzeige THEN
// -------------------------------------------------------------------------------------------------
// STATUS / SYSTEMCHECK
// -------------------------------------------------------------------------------------------------
wlAnzahl := 0;
wlAktiv  := 0;
FOR wlZ := 1 TO VISU_IB.cMAX_STATIONEN DO
  wlI := cERSTE_STATION + wlZ - 1;
  VISU_IB.astSysCheckStation[wlZ].bAusblenden := ( wlI > cLETZTE_STATION );
  IF NOT VISU_IB.astSysCheckStation[wlZ].bAusblenden THEN
    wlAnzahl := wlAnzahl + 1;
    VISU_IB.astSysCheckStation[wlZ].sNr := WORD_TO_STRING(wlI);
    IF SystemCheck.ablStationCheckAktiv[wlI] THEN
      wlAktiv := wlAktiv + 1;
      VISU_IB.astSysCheckStation[wlZ].astSpalte[0].sText   := 'aktiv';
      VISU_IB.astSysCheckStation[wlZ].astSpalte[0].dwFarbe := VISU_IB.cFARBE_GRUEN_HELL;
    ELSE
      VISU_IB.astSysCheckStation[wlZ].astSpalte[0].sText   := 'aus';
      VISU_IB.astSysCheckStation[wlZ].astSpalte[0].dwFarbe := VISU_IB.cFARBE_GRAU_HELL;
    END_IF
  END_IF
END_FOR
wlAnzahlSh := 0;
wlAktivSh  := 0;
FOR wlZ := 1 TO VISU_IB.cMAX_SHUTTLES DO
  wlI := cERSTES_SHUTTLE + wlZ - 1;
  VISU_IB.astSysCheckShuttle[wlZ].bAusblenden := ( wlI > cLETZTES_SHUTTLE );
  IF NOT VISU_IB.astSysCheckShuttle[wlZ].bAusblenden THEN
    wlAnzahlSh := wlAnzahlSh + 1;
    VISU_IB.astSysCheckShuttle[wlZ].sNr := WORD_TO_STRING(wlI);
    IF SystemCheck.ablShuttleCheckAktiv[wlI] THEN
      wlAktivSh := wlAktivSh + 1;
      VISU_IB.astSysCheckShuttle[wlZ].astSpalte[0].sText   := 'aktiv';
      VISU_IB.astSysCheckShuttle[wlZ].astSpalte[0].dwFarbe := VISU_IB.cFARBE_GRUEN_HELL;
    ELSE
      VISU_IB.astSysCheckShuttle[wlZ].astSpalte[0].sText   := 'aus';
      VISU_IB.astSysCheckShuttle[wlZ].astSpalte[0].dwFarbe := VISU_IB.cFARBE_GRAU_HELL;
    END_IF
  END_IF
END_FOR
fbSb.Init( ADR( VISU_IB.sSysCheckStatus ), SIZEOF( VISU_IB.sSysCheckStatus ) );
fbSb.AddText( 'Stationen ' );
fbSb.AddUDINT( wlAktiv );
fbSb.AddText( ' / ' );
fbSb.AddUDINT( wlAnzahl );
fbSb.AddText( '   |   Shuttles ' );
fbSb.AddUDINT( wlAktivSh );
fbSb.AddText( ' / ' );
fbSb.AddUDINT( wlAnzahlSh );
fbSb.AddText( ' aktiv' );

// -------------------------------------------------------------------------------------------------
// AUFTRAEGE (Job_Stationen / Job_Shuttle)
// -------------------------------------------------------------------------------------------------
FOR wlW := 1 TO 3 DO
  VISU_IB.abWandAusblenden[wlW] := ( wlW < cWAND_1 ) OR ( wlW > cANZAHL_WAENDE );
END_FOR
FOR wlZ := 1 TO VISU_IB.cMAX_STATIONEN DO
  wlI := cERSTE_STATION + wlZ - 1;
  VISU_IB.astAuftragStation[wlZ].bAusblenden := ( wlI > cLETZTE_STATION );
  IF NOT VISU_IB.astAuftragStation[wlZ].bAusblenden THEN
    VISU_IB.astAuftragStation[wlZ].sNr := WORD_TO_STRING(wlI);
    VISU_IB.astAuftragStation[wlZ].astSpalte[0] := VisuIB_AuftragZelle(epAuftrag := Job_Stationen.VisuAuftragsdaten[wlI].eStation);
    FOR wlW := 1 TO 3 DO
      IF NOT VISU_IB.abWandAusblenden[wlW] THEN
        VISU_IB.astAuftragStation[wlZ].astSpalte[wlW] := VisuIB_AuftragZelle(epAuftrag := Job_Stationen.VisuAuftragsdaten[wlI].eWand[wlW]);
      END_IF
    END_FOR
  END_IF
END_FOR
FOR wlZ := 1 TO VISU_IB.cMAX_SHUTTLES DO
  wlI := cERSTES_SHUTTLE + wlZ - 1;
  VISU_IB.astAuftragShuttle[wlZ].bAusblenden := ( wlI > cLETZTES_SHUTTLE );
  IF NOT VISU_IB.astAuftragShuttle[wlZ].bAusblenden THEN
    VISU_IB.astAuftragShuttle[wlZ].sNr := WORD_TO_STRING(wlI);
    VISU_IB.astAuftragShuttle[wlZ].astSpalte[0] := VisuIB_AuftragZelle(epAuftrag := Job_Shuttle.VisuAuftragsdaten[wlI].eStation);
    FOR wlW := 1 TO 3 DO
      IF NOT VISU_IB.abWandAusblenden[wlW] THEN
        VISU_IB.astAuftragShuttle[wlZ].astSpalte[wlW] := VisuIB_AuftragZelle(epAuftrag := Job_Shuttle.VisuAuftragsdaten[wlI].eWand[wlW]);
      END_IF
    END_FOR
  END_IF
END_FOR
FOR wlZ := 1 TO VISU_IB.cMAX_TS DO
  wlI := cERSTES_TRANSFERSHUTTLE + wlZ - 1;
  VISU_IB.astAuftragTS[wlZ].bAusblenden := ( wlI > cLETZTES_TRANSFERSHUTTLE );
  IF NOT VISU_IB.astAuftragTS[wlZ].bAusblenden THEN
    VISU_IB.astAuftragTS[wlZ].sNr := WORD_TO_STRING(wlI);
    VISU_IB.astAuftragTS[wlZ].astSpalte[0] := VisuIB_AuftragZelle(epAuftrag := Job_Shuttle.VisuAuftragsdaten[wlI].eStation);
  END_IF
END_FOR

// -------------------------------------------------------------------------------------------------
// SCHRITTKETTEN-LOGGER
// - Eine Spalte wird nur neu aufgebaut, wenn in dieser Schrittkette ein neuer Schritt dazugekommen ist
// -------------------------------------------------------------------------------------------------
FOR wlI := 0 TO 7 DO
  VISU_IB.asLogKopf[wlI] := Schrittketten_Logger.sBezeichnung[wlI];
  blUnbenutzt := ( Schrittketten_Logger.sBezeichnung[wlI] = ' - ' ) OR ( Schrittketten_Logger.sBezeichnung[wlI] = '' );
  blSpalteNeu := NOT blLogInit
                 OR ( Schrittketten_Logger.wlSchrittkette[wlI, 31] <> awlLogLetzter[wlI] )
                 OR ( Schrittketten_Logger.awAnzahlEintraege[wlI] <> awlLogAnzahlAlt[wlI] )
                 OR ( VISU_IB.asLogKopf[wlI] <> aslLogKopfAlt[wlI] );
  IF blSpalteNeu THEN
    awlLogLetzter[wlI]   := Schrittketten_Logger.wlSchrittkette[wlI, 31];
    awlLogAnzahlAlt[wlI] := Schrittketten_Logger.awAnzahlEintraege[wlI];
    aslLogKopfAlt[wlI] := VISU_IB.asLogKopf[wlI];
    FOR wlR := 0 TO 31 DO
      IF wlR >= Schrittketten_Logger.awAnzahlEintraege[wlI] THEN
        // noch kein Eintrag in dieser Zeile
        VISU_IB.astLogZeile[wlR].astSpalte[wlI].sText   := '';
        VISU_IB.astLogZeile[wlR].astSpalte[wlI].dwFarbe := VISU_IB.cFARBE_WEISS;
      ELSIF blUnbenutzt THEN
        VISU_IB.astLogZeile[wlR].astSpalte[wlI].sText   := '-';
        VISU_IB.astLogZeile[wlR].astSpalte[wlI].dwFarbe := VISU_IB.cFARBE_HINTERGRUND;
      ELSE
        wlSchritt := Schrittketten_Logger.wlSchrittkette[wlI, 31 - wlR];
        fbSb.Init( ADR( VISU_IB.astLogZeile[wlR].astSpalte[wlI].sText ), SIZEOF( VISU_IB.astLogZeile[wlR].astSpalte[wlI].sText ) );
        fbSb.AddText( 'STEP_' );
        fbSb.AddUDINT( wlSchritt );
        fbSb.AddText( '_E' );
        VISU_IB.astLogZeile[wlR].astSpalte[wlI].dwFarbe := SEL(wlR = 0, VISU_IB.cFARBE_WEISS, VISU_IB.cFARBE_BLAU_HELL);
      END_IF
    END_FOR
  END_IF
END_FOR
blLogInit := TRUE;
END_IF // blAnzeige

// -------------------------------------------------------------------------------------------------
// ABLAUFTESTS AKTIV (Hauptschalter von Auftraege)
// -------------------------------------------------------------------------------------------------
VISU_IB.sAblaufStatus       := SEL(Auftraege.bgInbetriebnahmeAblaeufe, 'Ablauftests NICHT aktiv (in Visu Ablauftests einschalten)', 'Ablauftests aktiv');
VISU_IB.dwAblaufStatusFarbe := SEL(Auftraege.bgInbetriebnahmeAblaeufe, VISU_IB.cFARBE_GRAU, VISU_IB.cFARBE_GRUEN);

// -------------------------------------------------------------------------------------------------
// SCHEIBEN-QUITTIERUNG: Klartext und Plausibilitaetspruefung
// - Auftragstyp: 0 = Quelle ist eine Station, 1 = Quelle ist ein Shuttle (wie in den Schrittketten)
// -------------------------------------------------------------------------------------------------
CASE Auftraege.wgQuittungAuftragstyp OF
  0: VISU_IB.sQuittTyp := 'Quelle ist Station';
  1: VISU_IB.sQuittTyp := 'Quelle ist Shuttle';
ELSE
  VISU_IB.sQuittTyp := 'ungültig (nur 0 / 1)';
END_CASE

blFehler  := TRUE;
blWarnung := FALSE;
IF NOT Auftraege.bgInbetriebnahmeAblaeufe THEN
  slText := 'Ablauftests sind nicht aktiv';
ELSIF NOT VisuIB_NrGueltig(Auftraege.wgGlasSender) THEN
  slText := 'Glas-Sender ist keine vorhandene Station / kein Shuttle';
ELSIF NOT VisuIB_NrGueltig(Auftraege.wgGlasEmpfaenger) THEN
  slText := 'Glas-Empfänger ist keine vorhandene Station / kein Shuttle';
ELSIF Auftraege.wgGlasSender = Auftraege.wgGlasEmpfaenger THEN
  slText := 'Glas-Sender und Glas-Empfänger sind gleich';
ELSIF Auftraege.wgTransferWandGlasSenser = 0 THEN
  slText := 'Sender-Transferwand ist 0';
ELSIF Auftraege.wgTransferWandGlasEmpfaenger = 0 THEN
  slText := 'Empfänger-Transferwand ist 0';
ELSIF Auftraege.wgQuittungAuftragstyp > 1 THEN
  slText := 'Auftragstyp nur 0 oder 1';
ELSE
  blFehler := FALSE;
  // Hinweis (sperrt nicht): Auftragstyp passt nicht zum Sender
  IF ( Auftraege.wgQuittungAuftragstyp = 1 ) <> ( ( Auftraege.wgGlasSender >= cERSTES_SHUTTLE ) AND ( Auftraege.wgGlasSender <= cLETZTES_TRANSFERSHUTTLE ) ) THEN
    blWarnung := TRUE;
    slText    := 'Hinweis: Auftragstyp passt nicht zum Glas-Sender';
  ELSE
    slText    := 'Bereit zum Senden';
  END_IF
END_IF
VISU_IB.bQuittGesperrt      := blFehler;
VISU_IB.sQuittMeldung       := slText;
VISU_IB.dwQuittMeldungFarbe := SEL(blFehler, SEL(blWarnung, VISU_IB.cFARBE_GRUEN, VISU_IB.cFARBE_ORANGE), VISU_IB.cFARBE_ROT);

IF VisuTaster.fbQuittSenden.Abholen() AND NOT blFehler THEN
  Auftraege.bgNachrichtQuitturungGenerieren := TRUE;
  fbSb.Init( ADR( VISU_IB.sQuittLetzte ), SIZEOF( VISU_IB.sQuittLetzte ) );
  fbSb.AddText( 'Zuletzt gesendet: ' );
  fbSb.AddUDINT( Auftraege.wgGlasSender );
  fbSb.AddText( ' -> ' );
  fbSb.AddUDINT( Auftraege.wgGlasEmpfaenger );
END_IF

// -------------------------------------------------------------------------------------------------
// WATCHIO: getrennt setzen / zuruecksetzen
// -------------------------------------------------------------------------------------------------
IF VisuTaster.fbWatchIOSetzen.Abholen() THEN
  WatchIo( TRUE, wgVISUWatchIONr );
END_IF
IF VisuTaster.fbWatchIOZurueck.Abholen() THEN
  WatchIo( FALSE, wgVISUWatchIONr );
END_IF

// -------------------------------------------------------------------------------------------------
// FEHLER AUSLOESEN (SpsError mit Zusatzdaten awgFehlerDaten)
// -------------------------------------------------------------------------------------------------
IF blAnzeige THEN
  elGruppe := wgVISUFehlerGruppe;
  sgVISUFehlerGruppe := TO_STRING(elGruppe);
  IF FIND(sgVISUFehlerGruppe, 'eFehler_') = 1 THEN
    sgVISUFehlerGruppe := DELETE(sgVISUFehlerGruppe, 8, 1);
  END_IF
END_IF

IF VisuTaster.fbFehlerAusloesen.Abholen() THEN
  SpsError( wpFehlerGruppe    := wgVISUFehlerGruppe,
            wpErrorNr         := wgVISUFehlerNr,
            wpStationsnummmer := wgVISUFehlerStation,
            wpAutomatikkreis  := wgVISUFehlerAK,
            awpDaten          := awgFehlerDaten );
  fbSb.Init( ADR( sgVISUFehlerLetzter ), SIZEOF( sgVISUFehlerLetzter ) );
  fbSb.AddText( 'Gesendet: Gruppe ' );
  fbSb.AddUDINT( wgVISUFehlerGruppe );
  fbSb.AddText( ' / Nr. ' );
  fbSb.AddUDINT( wgVISUFehlerNr );
  fbSb.AddText( ' / Station ' );
  fbSb.AddUDINT( wgVISUFehlerStation );
  fbSb.AddText( ' / AK ' );
  fbSb.AddUDINT( wgVISUFehlerAK );
END_IF

// =================================================================================================
// ABLAUFTESTS
// =================================================================================================
blAktiv := Auftraege.bgInbetriebnahmeAblaeufe;
IF blAnzeige THEN
  slText := TO_STRING(Initialisierung.steplInitialisierung);
  fbSb.Init( ADR( VISU_IB.sInitStatus ), SIZEOF( VISU_IB.sInitStatus ) );
  fbSb.AddText( 'INIT: ' );
  fbSb.AddText( slText );
END_IF

// -------------------------------------------------------------------------------------------------
// Automatikkreise: Kacheln 1..cMAX_AK, ausgeblendet ausserhalb cERSTER..cLETZTER_AUTOMATIKKREIS
// -------------------------------------------------------------------------------------------------
IF ( VISU_IB.wAKAuswahl < cERSTER_AUTOMATIKKREIS ) OR ( VISU_IB.wAKAuswahl > cLETZTER_AUTOMATIKKREIS ) THEN
  VISU_IB.wAKAuswahl := cERSTER_AUTOMATIKKREIS;
END_IF
IF blAnzeige THEN
FOR wlAK := 1 TO VISU_IB.cMAX_AK DO
  VISU_IB.abAKAusblenden[wlAK] := ( wlAK < cERSTER_AUTOMATIKKREIS ) OR ( wlAK > cLETZTER_AUTOMATIKKREIS );
  IF NOT VISU_IB.abAKAusblenden[wlAK] THEN
    fbSb.Init( ADR( VISU_IB.astAK[wlAK].sText ), SIZEOF( VISU_IB.astAK[wlAK].sText ) );
    IF wlAK = VISU_IB.wAKAuswahl THEN
      fbSb.AddText( '> ' );
    END_IF
    fbSb.AddText( 'AK ' );
    fbSb.AddUDINT( wlAK );
    fbSb.AddText( ': ' );
    IF Global_Vars.M_Automatik_Aktiv[wlAK] THEN
      fbSb.AddText( 'Automatik' );   VISU_IB.astAK[wlAK].dwFarbe := VISU_IB.cFARBE_BLAU_HELL;
    ELSIF SystemCheck.abpCheck[wlAK] THEN
      fbSb.AddText( 'Systemcheck' ); VISU_IB.astAK[wlAK].dwFarbe := VISU_IB.cFARBE_GELB_HELL;
    ELSIF Job_Stationen.abpReset[wlAK] THEN
      fbSb.AddText( 'Reset' );       VISU_IB.astAK[wlAK].dwFarbe := VISU_IB.cFARBE_ORANGE;
    ELSE
      fbSb.AddText( 'Hand' );        VISU_IB.astAK[wlAK].dwFarbe := VISU_IB.cFARBE_GRAU_HELL;
    END_IF
  END_IF
END_FOR
fbSb.Init( ADR( VISU_IB.sAKAuswahl ), SIZEOF( VISU_IB.sAKAuswahl ) );
fbSb.AddText( 'Gewählter Automatikkreis: ' );
fbSb.AddUDINT( VISU_IB.wAKAuswahl );
END_IF // blAnzeige

IF VisuTaster.fbAKSystemcheck.Abholen() THEN
  SystemCheck.abpCheck[VISU_IB.wAKAuswahl] := TRUE;
END_IF
IF VisuTaster.fbAKAutomatik.Abholen() THEN
  MMI_Vars.tMmi2SpsInfo.wAutomatikStartTransportLineNr := VISU_IB.wAKAuswahl;
  MMI_Vars.M_SB0_MMI_SORTIERUNGAUTOMATIKSTART          := TRUE;
END_IF
// Stopp: wAutomatikStopArea ist eine Bitmaske (AK n = Bit n-1)
IF VisuTaster.fbAKStop.Abholen() THEN
  MMI_Vars.tMmi2SpsInfo.wAutomatikStopArea   := SHL(WORD#1, VISU_IB.wAKAuswahl - 1);
  MMI_Vars.M_SB0_MMI_SortierungAutomatik_Stop := TRUE;
END_IF
IF VisuTaster.fbStopAlle.Abholen() THEN
  wlMaske := 0;
  FOR wlAK := cERSTER_AUTOMATIKKREIS TO cLETZTER_AUTOMATIKKREIS DO
    wlMaske := wlMaske OR SHL(WORD#1, wlAK - 1);
  END_FOR
  MMI_Vars.tMmi2SpsInfo.wAutomatikStopArea   := wlMaske;
  MMI_Vars.M_SB0_MMI_SortierungAutomatik_Stop := TRUE;
END_IF

// -------------------------------------------------------------------------------------------------
// Stationsauftrag: Plausibilitaetspruefung
// -------------------------------------------------------------------------------------------------
wlNr := Auftraege.wlInbetriebnahmeStationsnummer;
blStationGueltig := ( ( wlNr >= cERSTE_STATION )             AND ( wlNr <= cLETZTE_STATION ) )
                 OR ( ( wlNr >= cERSTE_FREMDANLAGE )         AND ( wlNr <= cLETZTE_FREMDANLAGE ) )
                 OR ( ( wlNr >= cERSTE_FREMDANLAGE_EINLAUF ) AND ( wlNr <= cLETZTE_FREMDANLAGE_EINLAUF ) )
                 OR ( ( wlNr >= cERSTE_FREMDANLAGE_AUSLAUF ) AND ( wlNr <= cLETZTE_FREMDANLAGE_AUSLAUF ) );

// Anlegeauftrag
blStAnlegenFehler := TRUE;
IF NOT blAktiv THEN
  slStAnlegen := 'Ablauftests sind nicht aktiv';
ELSIF NOT blStationGueltig THEN
  slStAnlegen := 'Stationsnummer ist keine vorhandene Station';
ELSIF Auftraege.rlInbetriebnahmeScheibenlaenge <= 0 THEN
  slStAnlegen := 'Glaslänge ist 0';
ELSIF Auftraege.rlInbetriebnahmeScheibenhoehe <= 0 THEN
  slStAnlegen := 'Glashöhe ist 0';
ELSE
  blStAnlegenFehler := FALSE;
  slStAnlegen := 'Anlegeauftrag: bereit';
END_IF

// Stationsauftrag
blStStationFehler  := TRUE;
blStStationWarnung := FALSE;
IF NOT blAktiv THEN
  slStStation := 'Ablauftests sind nicht aktiv';
ELSIF NOT blStationGueltig THEN
  slStStation := 'Stationsnummer ist keine vorhandene Station';
ELSIF Auftraege.rlInbetriebnahmeScheibenlaenge <= 0 THEN
  slStStation := 'Glaslänge ist 0';
ELSIF Auftraege.rlInbetriebnahmeScheibenhoehe <= 0 THEN
  slStStation := 'Glashöhe ist 0';
ELSIF Auftraege.wlInbetriebnahme_Glasdicke = 0 THEN
  slStStation := 'Glasdicke ist 0';
ELSIF Auftraege.wlInbetriebnahmeScheibenanzahlWand1 = 0 THEN
  slStStation := 'Scheibenzahl ist 0';
ELSIF Auftraege.wlInbetriebnahmeQuellwand = 0 THEN
  slStStation := 'Empfänger-Wand ist 0';
ELSIF Auftraege.wlTransferwand = 0 THEN
  slStStation := 'Sender-Wand ist 0';
ELSIF ( Auftraege.wlInbetriebnahmeStation_TransferStation_1 <> 0 ) AND NOT VisuIB_NrGueltig(Auftraege.wlInbetriebnahmeStation_TransferStation_1) THEN
  slStStation := 'Transferstation 1 ist keine vorhandene Station / kein Shuttle';
ELSIF Auftraege.wlInbetriebnahmeStation_TransferStation_1 = wlNr THEN
  slStStation := 'Transferstation 1 ist gleich der Station (Quelle = Ziel)';
ELSIF ( Auftraege.wlInbetriebnahmeStation_TransferStation_2 <> 0 ) AND NOT VisuIB_NrGueltig(Auftraege.wlInbetriebnahmeStation_TransferStation_2) THEN
  slStStation := 'Transferstation 2 ist keine vorhandene Station / kein Shuttle';
ELSIF ( Auftraege.wlInbetriebnahmeStation_TransferStation_2 <> 0 )
      AND ( ( Auftraege.wlInbetriebnahmeStation_TransferStation_2 = wlNr )
            OR ( Auftraege.wlInbetriebnahmeStation_TransferStation_2 = Auftraege.wlInbetriebnahmeStation_TransferStation_1 ) ) THEN
  slStStation := 'Transferstation 2 ist gleich Station oder Transferstation 1';
ELSE
  blStStationFehler := FALSE;
  IF Auftraege.wlInbetriebnahmeStation_TransferStation_1 = 0 THEN
    blStStationWarnung := TRUE;
    slStStation := 'Hinweis: keine Transferstation angegeben';
  ELSE
    slStStation := 'Stationsauftrag: bereit';
  END_IF
END_IF

VISU_IB.bStAnlegenGesperrt := blStAnlegenFehler;
VISU_IB.sStAnlegenMeldung  := slStAnlegen;
VISU_IB.dwStAnlegenFarbe   := SEL(blStAnlegenFehler, VISU_IB.cFARBE_GRUEN, VISU_IB.cFARBE_ROT);
VISU_IB.bStStationGesperrt := blStStationFehler;
VISU_IB.sStStationMeldung  := slStStation;
VISU_IB.dwStStationFarbe   := SEL(blStStationFehler, SEL(blStStationWarnung, VISU_IB.cFARBE_GRUEN, VISU_IB.cFARBE_ORANGE), VISU_IB.cFARBE_ROT);

IF VisuTaster.fbStAnlegen.Abholen() AND NOT blStAnlegenFehler THEN
  Auftraege.bgInbetriebnahmeAnlegeAuftrag := TRUE;
  fbSb.Init( ADR( VISU_IB.sLetzterAuftrag ), SIZEOF( VISU_IB.sLetzterAuftrag ) );
  fbSb.AddText( 'Zuletzt gesendet: Anlegeauftrag Station ' );
  fbSb.AddUDINT( wlNr );
END_IF
IF VisuTaster.fbStStation.Abholen() AND NOT blStStationFehler THEN
  Auftraege.bgInbetriebnahmeStationsauftrag := TRUE;
  fbSb.Init( ADR( VISU_IB.sLetzterAuftrag ), SIZEOF( VISU_IB.sLetzterAuftrag ) );
  fbSb.AddText( 'Zuletzt gesendet: Stationsauftrag Station ' );
  fbSb.AddUDINT( wlNr );
END_IF
// Wand der Station als belegt setzen (Empfaenger-Wand)
IF VisuTaster.fbStBelegt.Abholen()
   AND ( wlNr >= cERSTE_STATION ) AND ( wlNr <= cLETZTE_STATION )
   AND ( Auftraege.wlInbetriebnahmeQuellwand >= cWAND_1 ) AND ( Auftraege.wlInbetriebnahmeQuellwand <= cANZAHL_WAENDE )
THEN
  Job_Stationen.AuftragsdatenWand[wlNr, Auftraege.wlInbetriebnahmeQuellwand].wAuftrag := eStation_Belegt;
  fbSb.Init( ADR( VISU_IB.sLetzterAuftrag ), SIZEOF( VISU_IB.sLetzterAuftrag ) );
  fbSb.AddText( 'Station ' );
  fbSb.AddUDINT( wlNr );
  fbSb.AddText( ' Wand ' );
  fbSb.AddUDINT( Auftraege.wlInbetriebnahmeQuellwand );
  fbSb.AddText( ' als belegt gesetzt' );
END_IF

// -------------------------------------------------------------------------------------------------
// Shuttleauftrag: Plausibilitaetspruefung
// -------------------------------------------------------------------------------------------------
wlNr := Auftraege.wlInbetriebnahmeShuttlenummer;
blShuttleGueltig := ( ( wlNr >= cERSTES_SHUTTLE )         AND ( wlNr <= cLETZTES_SHUTTLE ) )
                 OR ( ( wlNr >= cERSTES_TRANSFERSHUTTLE ) AND ( wlNr <= cLETZTES_TRANSFERSHUTTLE ) );

blShPosFehler := TRUE;
IF NOT blAktiv THEN
  slShPos := 'Ablauftests sind nicht aktiv';
ELSIF NOT blShuttleGueltig THEN
  slShPos := 'Shuttlenummer ist kein vorhandenes Shuttle / Transfershuttle';
ELSIF Auftraege.rlInbetriebnahmeShuttleposition < 0 THEN
  slShPos := 'Ziel-Position ist negativ';
ELSE
  blShPosFehler := FALSE;
  slShPos := 'Positionieren: bereit';
END_IF

blShTransportFehler := TRUE;
IF NOT blAktiv THEN
  slShTransport := 'Ablauftests sind nicht aktiv';
ELSIF NOT blShuttleGueltig THEN
  slShTransport := 'Shuttlenummer ist kein vorhandenes Shuttle / Transfershuttle';
ELSIF Auftraege.rlInbetriebnahmeScheibenlaenge <= 0 THEN
  slShTransport := 'Glaslänge ist 0 (Glasdaten im Stationsauftrag)';
ELSIF Auftraege.rlInbetriebnahmeScheibenhoehe <= 0 THEN
  slShTransport := 'Glashöhe ist 0 (Glasdaten im Stationsauftrag)';
ELSIF Auftraege.wlInbetriebnahmeShuttle_Glasdicke = 0 THEN
  slShTransport := 'Glasdicke ist 0';
ELSIF Auftraege.wlInbetriebnahmeShuttle_Scheibenanzahl = 0 THEN
  slShTransport := 'Scheibenzahl ist 0';
ELSIF Auftraege.rlInbetriebnahmeShuttleStationsWand = 0 THEN
  slShTransport := 'Shuttle-Wand / Ebene ist 0';
ELSIF Auftraege.wlInbetriebnahmeShuttle_TransferWand = 0 THEN
  slShTransport := 'Transfer-Wand ist 0';
ELSIF NOT VisuIB_NrGueltig(Auftraege.wlInbetriebnahmeShuttle_Transferstation_1) THEN
  slShTransport := 'Transferstation 1 ist keine vorhandene Station / kein Shuttle';
ELSIF Auftraege.wlInbetriebnahmeShuttle_Transferstation_1 = wlNr THEN
  slShTransport := 'Transferstation 1 ist gleich dem Shuttle (Quelle = Ziel)';
ELSIF ( Auftraege.wlInbetriebnahmeShuttle_Transferstation_2 <> 0 ) AND NOT VisuIB_NrGueltig(Auftraege.wlInbetriebnahmeShuttle_Transferstation_2) THEN
  slShTransport := 'Transferstation 2 ist keine vorhandene Station / kein Shuttle';
ELSIF ( Auftraege.wlInbetriebnahmeShuttle_Transferstation_2 <> 0 )
      AND ( ( Auftraege.wlInbetriebnahmeShuttle_Transferstation_2 = wlNr )
            OR ( Auftraege.wlInbetriebnahmeShuttle_Transferstation_2 = Auftraege.wlInbetriebnahmeShuttle_Transferstation_1 ) ) THEN
  slShTransport := 'Transferstation 2 ist gleich Shuttle oder Transferstation 1';
ELSE
  blShTransportFehler := FALSE;
  slShTransport := 'Ein- / Austransport: bereit';
END_IF

VISU_IB.bShPosGesperrt       := blShPosFehler;
VISU_IB.sShPosMeldung        := slShPos;
VISU_IB.dwShPosFarbe         := SEL(blShPosFehler, VISU_IB.cFARBE_GRUEN, VISU_IB.cFARBE_ROT);
VISU_IB.bShTransportGesperrt := blShTransportFehler;
VISU_IB.sShTransportMeldung  := slShTransport;
VISU_IB.dwShTransportFarbe   := SEL(blShTransportFehler, VISU_IB.cFARBE_GRUEN, VISU_IB.cFARBE_ROT);

IF VisuTaster.fbShPositionieren.Abholen() AND NOT blShPosFehler THEN
  Auftraege.bgInbetriebnahmeShuttelverfahrAuftrag := TRUE;
  fbSb.Init( ADR( VISU_IB.sLetzterAuftrag ), SIZEOF( VISU_IB.sLetzterAuftrag ) );
  fbSb.AddText( 'Zuletzt gesendet: Positionieren Shuttle ' );
  fbSb.AddUDINT( wlNr );
END_IF
IF VisuTaster.fbShEintransport.Abholen() AND NOT blShTransportFehler THEN
  Auftraege.bgInbetriebnahmeShuttleEintransportAuftrag := TRUE;
  Auftraege.bgInbetriebnahmeShuttleAustransportAuftrag := FALSE;
  Auftraege.bgInbetriebnahmeShuttelAuftrag             := TRUE;
  fbSb.Init( ADR( VISU_IB.sLetzterAuftrag ), SIZEOF( VISU_IB.sLetzterAuftrag ) );
  fbSb.AddText( 'Zuletzt gesendet: Eintransport Shuttle ' );
  fbSb.AddUDINT( wlNr );
END_IF
IF VisuTaster.fbShAustransport.Abholen() AND NOT blShTransportFehler THEN
  Auftraege.bgInbetriebnahmeShuttleEintransportAuftrag := FALSE;
  Auftraege.bgInbetriebnahmeShuttleAustransportAuftrag := TRUE;
  Auftraege.bgInbetriebnahmeShuttelAuftrag             := TRUE;
  fbSb.Init( ADR( VISU_IB.sLetzterAuftrag ), SIZEOF( VISU_IB.sLetzterAuftrag ) );
  fbSb.AddText( 'Zuletzt gesendet: Austransport Shuttle ' );
  fbSb.AddUDINT( wlNr );
END_IF

// -------------------------------------------------------------------------------------------------
// Aktuelle Position des gewaehlten Shuttles / Transfershuttles
// - aus abgStationsstatusVisu (von den Stationen in der MainTask beschrieben): kein Zugriff auf die Stations-Instanzen
//   aus der SlowTask, sonst gelten deren E/A-Kanaele als von zwei Tasks benutzt (C0373)
// -------------------------------------------------------------------------------------------------
IF blAnzeige THEN
  wlNr := Auftraege.wlInbetriebnahmeShuttlenummer;
  IF ( wlNr >= cERSTES_SHUTTLE ) AND ( wlNr <= cLETZTES_SHUTTLE ) THEN
    fbSb.Init( ADR( VISU_IB.sPosAktuell ), SIZEOF( VISU_IB.sPosAktuell ) );
    fbSb.AddText( 'Aktuelle Position: ' );
    fbSb.AddFix( abgStationsstatusVisu[wlNr].rQuerfahrtIstPos, 1 );
    fbSb.AddText( ' mm' );
  ELSIF ( wlNr >= cERSTES_TRANSFERSHUTTLE ) AND ( wlNr <= cLETZTES_TRANSFERSHUTTLE ) THEN
    fbSb.Init( ADR( VISU_IB.sPosAktuell ), SIZEOF( VISU_IB.sPosAktuell ) );
    fbSb.AddText( 'Aktuelle Position: ' );
    fbSb.AddFix( abgStationsstatusVisu[wlNr].rQuerfahrtIstPos, 1 );
    fbSb.AddText( ' mm' );
  ELSE
    VISU_IB.sPosAktuell := 'Aktuelle Position: - (kein Shuttle gewählt)';
  END_IF
END_IF
END_PROGRAM