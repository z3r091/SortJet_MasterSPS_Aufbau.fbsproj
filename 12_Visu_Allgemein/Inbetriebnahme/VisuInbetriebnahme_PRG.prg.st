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

  // STRING
  slText                : STRING(120);
  aslLogKopfAlt         : ARRAY[0..7] OF STRING(60);

  // ENUM
  elGruppe              : Fehlerkategorien_EN;

  // TRIGGER
  rtlQuittSenden        : R_TRIG;
  rtlFehlerSenden       : R_TRIG;
  rtlWatchIOSetzen      : R_TRIG;
  rtlWatchIOZurueck     : R_TRIG;
  rtlAKSystemcheck      : R_TRIG;
  rtlAKAutomatik        : R_TRIG;
  rtlAKStop             : R_TRIG;
  rtlStopAlle           : R_TRIG;
  rtlStAnlegen          : R_TRIG;
  rtlStStation          : R_TRIG;
  rtlStBelegt           : R_TRIG;
  rtlShPositionieren    : R_TRIG;
  rtlShEintransport     : R_TRIG;
  rtlShAustransport     : R_TRIG;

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
VISU_IB.sSysCheckStatus := CONCAT(CONCAT(CONCAT('Stationen ', WORD_TO_STRING(wlAktiv)), CONCAT(' / ', WORD_TO_STRING(wlAnzahl))),
                           CONCAT(CONCAT('   |   Shuttles ', WORD_TO_STRING(wlAktivSh)), CONCAT(' / ', CONCAT(WORD_TO_STRING(wlAnzahlSh), ' aktiv'))));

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
        VISU_IB.astLogZeile[wlR].astSpalte[wlI].sText   := CONCAT('STEP_', CONCAT(WORD_TO_STRING(wlSchritt), '_E'));
        VISU_IB.astLogZeile[wlR].astSpalte[wlI].dwFarbe := SEL(wlR = 0, VISU_IB.cFARBE_WEISS, VISU_IB.cFARBE_BLAU_HELL);
      END_IF
    END_FOR
  END_IF
END_FOR
blLogInit := TRUE;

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

rtlQuittSenden( CLK := VISU_IB.bQuittSenden );
IF rtlQuittSenden.Q AND NOT blFehler THEN
  Auftraege.bgNachrichtQuitturungGenerieren := TRUE;
  VISU_IB.sQuittLetzte := CONCAT(CONCAT(CONCAT('Zuletzt gesendet: ', WORD_TO_STRING(Auftraege.wgGlasSender)), ' -> '), WORD_TO_STRING(Auftraege.wgGlasEmpfaenger));
END_IF

// -------------------------------------------------------------------------------------------------
// WATCHIO: getrennt setzen / zuruecksetzen
// -------------------------------------------------------------------------------------------------
rtlWatchIOSetzen( CLK := bgVISUWatchIOSetzen );
IF rtlWatchIOSetzen.Q THEN
  WatchIo( TRUE, wgVISUWatchIONr );
END_IF
rtlWatchIOZurueck( CLK := bgVISUWatchIOZuruecksetzen );
IF rtlWatchIOZurueck.Q THEN
  WatchIo( FALSE, wgVISUWatchIONr );
END_IF

// -------------------------------------------------------------------------------------------------
// FEHLER AUSLOESEN (SpsError mit Zusatzdaten awgFehlerDaten)
// -------------------------------------------------------------------------------------------------
elGruppe := wgVISUFehlerGruppe;
sgVISUFehlerGruppe := TO_STRING(elGruppe);
IF FIND(sgVISUFehlerGruppe, 'eFehler_') = 1 THEN
  sgVISUFehlerGruppe := DELETE(sgVISUFehlerGruppe, 8, 1);
END_IF

rtlFehlerSenden( CLK := bgVISUFehlerAusloesen );
IF rtlFehlerSenden.Q THEN
  SpsError( wpFehlerGruppe    := wgVISUFehlerGruppe,
            wpErrorNr         := wgVISUFehlerNr,
            wpStationsnummmer := wgVISUFehlerStation,
            wpAutomatikkreis  := wgVISUFehlerAK,
            awpDaten          := awgFehlerDaten );
  sgVISUFehlerLetzter := CONCAT(CONCAT(CONCAT('Gesendet: Gruppe ', WORD_TO_STRING(wgVISUFehlerGruppe)), CONCAT(' / Nr. ', WORD_TO_STRING(wgVISUFehlerNr))),
                         CONCAT(CONCAT(' / Station ', WORD_TO_STRING(wgVISUFehlerStation)), CONCAT(' / AK ', WORD_TO_STRING(wgVISUFehlerAK))));
END_IF

// =================================================================================================
// ABLAUFTESTS
// =================================================================================================
blAktiv := Auftraege.bgInbetriebnahmeAblaeufe;
VISU_IB.sInitStatus := CONCAT('INIT: ', TO_STRING(Initialisierung.steplInitialisierung));

// -------------------------------------------------------------------------------------------------
// Automatikkreise: Kacheln 1..cMAX_AK, ausgeblendet ausserhalb cERSTER..cLETZTER_AUTOMATIKKREIS
// -------------------------------------------------------------------------------------------------
IF ( VISU_IB.wAKAuswahl < cERSTER_AUTOMATIKKREIS ) OR ( VISU_IB.wAKAuswahl > cLETZTER_AUTOMATIKKREIS ) THEN
  VISU_IB.wAKAuswahl := cERSTER_AUTOMATIKKREIS;
END_IF
FOR wlAK := 1 TO VISU_IB.cMAX_AK DO
  VISU_IB.abAKAusblenden[wlAK] := ( wlAK < cERSTER_AUTOMATIKKREIS ) OR ( wlAK > cLETZTER_AUTOMATIKKREIS );
  IF NOT VISU_IB.abAKAusblenden[wlAK] THEN
    IF Global_Vars.M_Automatik_Aktiv[wlAK] THEN
      VISU_IB.astAK[wlAK].sText := 'Automatik';   VISU_IB.astAK[wlAK].dwFarbe := VISU_IB.cFARBE_BLAU_HELL;
    ELSIF SystemCheck.abpCheck[wlAK] THEN
      VISU_IB.astAK[wlAK].sText := 'Systemcheck'; VISU_IB.astAK[wlAK].dwFarbe := VISU_IB.cFARBE_GELB_HELL;
    ELSIF Job_Stationen.abpReset[wlAK] THEN
      VISU_IB.astAK[wlAK].sText := 'Reset';       VISU_IB.astAK[wlAK].dwFarbe := VISU_IB.cFARBE_ORANGE;
    ELSE
      VISU_IB.astAK[wlAK].sText := 'Hand';        VISU_IB.astAK[wlAK].dwFarbe := VISU_IB.cFARBE_GRAU_HELL;
    END_IF
    VISU_IB.astAK[wlAK].sText := CONCAT(CONCAT('AK ', WORD_TO_STRING(wlAK)), CONCAT(': ', VISU_IB.astAK[wlAK].sText));
    IF wlAK = VISU_IB.wAKAuswahl THEN
      VISU_IB.astAK[wlAK].sText := CONCAT('> ', VISU_IB.astAK[wlAK].sText);
    END_IF
  END_IF
END_FOR
VISU_IB.sAKAuswahl := CONCAT('Gewählter Automatikkreis: ', WORD_TO_STRING(VISU_IB.wAKAuswahl));

rtlAKSystemcheck( CLK := VISU_IB.bAKSystemcheck );
IF rtlAKSystemcheck.Q THEN
  SystemCheck.abpCheck[VISU_IB.wAKAuswahl] := TRUE;
END_IF
rtlAKAutomatik( CLK := VISU_IB.bAKAutomatik );
IF rtlAKAutomatik.Q THEN
  MMI_Vars.tMmi2SpsInfo.wAutomatikStartTransportLineNr := VISU_IB.wAKAuswahl;
  MMI_Vars.M_SB0_MMI_SORTIERUNGAUTOMATIKSTART          := TRUE;
END_IF
// Stopp: wAutomatikStopArea ist eine Bitmaske (AK n = Bit n-1)
rtlAKStop( CLK := VISU_IB.bAKStop );
IF rtlAKStop.Q THEN
  MMI_Vars.tMmi2SpsInfo.wAutomatikStopArea   := SHL(WORD#1, VISU_IB.wAKAuswahl - 1);
  MMI_Vars.M_SB0_MMI_SortierungAutomatik_Stop := TRUE;
END_IF
rtlStopAlle( CLK := VISU_IB.bStopAlle );
IF rtlStopAlle.Q THEN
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

rtlStAnlegen( CLK := VISU_IB.bStAnlegen );
IF rtlStAnlegen.Q AND NOT blStAnlegenFehler THEN
  Auftraege.bgInbetriebnahmeAnlegeAuftrag := TRUE;
  VISU_IB.sLetzterAuftrag := CONCAT('Zuletzt gesendet: Anlegeauftrag Station ', WORD_TO_STRING(wlNr));
END_IF
rtlStStation( CLK := VISU_IB.bStStation );
IF rtlStStation.Q AND NOT blStStationFehler THEN
  Auftraege.bgInbetriebnahmeStationsauftrag := TRUE;
  VISU_IB.sLetzterAuftrag := CONCAT('Zuletzt gesendet: Stationsauftrag Station ', WORD_TO_STRING(wlNr));
END_IF
// Wand der Station als belegt setzen (Empfaenger-Wand)
rtlStBelegt( CLK := VISU_IB.bStBelegt );
IF rtlStBelegt.Q
   AND ( wlNr >= cERSTE_STATION ) AND ( wlNr <= cLETZTE_STATION )
   AND ( Auftraege.wlInbetriebnahmeQuellwand >= cWAND_1 ) AND ( Auftraege.wlInbetriebnahmeQuellwand <= cANZAHL_WAENDE )
THEN
  Job_Stationen.AuftragsdatenWand[wlNr, Auftraege.wlInbetriebnahmeQuellwand].wAuftrag := eStation_Belegt;
  VISU_IB.sLetzterAuftrag := CONCAT(CONCAT('Station ', WORD_TO_STRING(wlNr)), CONCAT(' Wand ', CONCAT(WORD_TO_STRING(Auftraege.wlInbetriebnahmeQuellwand), ' als belegt gesetzt')));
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

rtlShPositionieren( CLK := VISU_IB.bShPositionieren );
IF rtlShPositionieren.Q AND NOT blShPosFehler THEN
  Auftraege.bgInbetriebnahmeShuttelverfahrAuftrag := TRUE;
  VISU_IB.sLetzterAuftrag := CONCAT('Zuletzt gesendet: Positionieren Shuttle ', WORD_TO_STRING(wlNr));
END_IF
rtlShEintransport( CLK := VISU_IB.bShEintransport );
IF rtlShEintransport.Q AND NOT blShTransportFehler THEN
  Auftraege.bgInbetriebnahmeShuttleEintransportAuftrag := TRUE;
  Auftraege.bgInbetriebnahmeShuttleAustransportAuftrag := FALSE;
  Auftraege.bgInbetriebnahmeShuttelAuftrag             := TRUE;
  VISU_IB.sLetzterAuftrag := CONCAT('Zuletzt gesendet: Eintransport Shuttle ', WORD_TO_STRING(wlNr));
END_IF
rtlShAustransport( CLK := VISU_IB.bShAustransport );
IF rtlShAustransport.Q AND NOT blShTransportFehler THEN
  Auftraege.bgInbetriebnahmeShuttleEintransportAuftrag := FALSE;
  Auftraege.bgInbetriebnahmeShuttleAustransportAuftrag := TRUE;
  Auftraege.bgInbetriebnahmeShuttelAuftrag             := TRUE;
  VISU_IB.sLetzterAuftrag := CONCAT('Zuletzt gesendet: Austransport Shuttle ', WORD_TO_STRING(wlNr));
END_IF

// -------------------------------------------------------------------------------------------------
// Aktuelle Position des gewaehlten Shuttles / Transfershuttles
// -------------------------------------------------------------------------------------------------
wlNr := Auftraege.wlInbetriebnahmeShuttlenummer;
IF ( wlNr >= cERSTES_SHUTTLE ) AND ( wlNr <= cLETZTES_SHUTTLE ) THEN
  VISU_IB.sPosAktuell := CONCAT(CONCAT('Aktuelle Position: ', REAL_TO_STRING(Globale_Bausteine.aShuttle[wlNr].Querfahrt.rpAktPosition)), ' mm');
ELSIF ( wlNr >= cERSTES_TRANSFERSHUTTLE ) AND ( wlNr <= cLETZTES_TRANSFERSHUTTLE ) THEN
  VISU_IB.sPosAktuell := CONCAT(CONCAT('Aktuelle Position: ', REAL_TO_STRING(Globale_Bausteine.aTransfershuttles[wlNr].Querfahrt.rpAktPosition)), ' mm');
ELSE
  VISU_IB.sPosAktuell := 'Aktuelle Position: - (kein Shuttle gewählt)';
END_IF
END_PROGRAM
