(* METADATA
{
	"v3Meta": {
		"objectGuid": "3f73408b-13de-40c9-ac94-7156fb0c3ba1"
	}
}
*)
ACTION Visu
//-------------------------------------------------------------------------------------------------
// AKTION Visu
// Datenaufbereitung fuer die Visu "Safety": Texte, Farben, Blinken, Sammelstatus, Tuerbuttons
//-------------------------------------------------------------------------------------------------
(* Hinweis:
   - Tuer-Buttons werden in jedem Zyklus an den Tuerschalter_FB durchgereicht (Flankenauswertung dort)
   - Die Namen 'SK n' / 'Tür n' werden nur einmal gebildet
   - Texte und Farben nur, wenn eine Visu aktiv ist (VISU_VARS.bgVisuAktiv, s. SlowTask)
*)
FOR wVisuIndex := 1 TO VISU_SAFETY.cMAX_TUEREN DO
  IF ( wVisuIndex >= cERSTE_TUER ) AND ( wVisuIndex <= cLETZTE_TUER ) THEN
    aTuer[wVisuIndex].bpVisuZuhaltungUmschalten := VISU_SAFETY.astTuer[wVisuIndex].bButton;
  END_IF
END_FOR

IF NOT blVisuNamenInit THEN
  blVisuNamenInit := TRUE;
  FOR wVisuIndex := 1 TO VISU_SAFETY.cMAX_SK DO
    fbSb.Init( ADR( VISU_SAFETY.astSK[wVisuIndex].sName ), SIZEOF( VISU_SAFETY.astSK[wVisuIndex].sName ) );
    fbSb.AddText( 'SK ' );
    fbSb.AddUDINT( wVisuIndex );
  END_FOR
  FOR wVisuIndex := 1 TO VISU_SAFETY.cMAX_TUEREN DO
    fbSb.Init( ADR( VISU_SAFETY.astTuer[wVisuIndex].sName ), SIZEOF( VISU_SAFETY.astTuer[wVisuIndex].sName ) );
    fbSb.AddText( 'Tür ' );
    fbSb.AddUDINT( wVisuIndex );
  END_FOR
END_IF

IF VISU_VARS.bgVisuAktiv THEN
blVisuBlink   := Global_Vars.gbFlashbit05sec;
// Sammeltexte ohne CONCAT: Eintraege durch ', ' getrennt
fbSbStoerung.Init( ADR( sVisuStoerung ), SIZEOF( sVisuStoerung ) );
fbSbOffen.Init( ADR( sVisuOffen ), SIZEOF( sVisuOffen ) );
blVisuStoerung := FALSE;
blVisuOffen    := FALSE;

// Not-Halt
VISU_SAFETY.stNotHalt.sText         := SEL(EV_ToPLC_bNothalt_OK, 'AUSGELÖST', 'OK');
VISU_SAFETY.stNotHalt.sButton       := 'Quittieren';
VISU_SAFETY.stNotHalt.dwFarbe       := SEL(EV_ToPLC_bNothalt_OK, VISU_SAFETY.cFARBE_ROT, VISU_SAFETY.cFARBE_GRUEN);
VISU_SAFETY.stNotHalt.dwButtonFarbe := SEL(NOT EV_ToPLC_bNothalt_OK AND blVisuBlink, VISU_SAFETY.cFARBE_BUTTON, VISU_SAFETY.cFARBE_ROT);
IF NOT EV_ToPLC_bNothalt_OK THEN
  fbSbStoerung.AddText( 'Not-Halt' );
  blVisuStoerung := TRUE;
END_IF

// EDM
VISU_SAFETY.stEDM.sText         := SEL(bpEDMFehlerAktiv, 'OK', 'FEHLER');
VISU_SAFETY.stEDM.sButton       := 'Quittieren';
VISU_SAFETY.stEDM.dwFarbe       := SEL(bpEDMFehlerAktiv, VISU_SAFETY.cFARBE_GRUEN, VISU_SAFETY.cFARBE_ROT);
VISU_SAFETY.stEDM.dwButtonFarbe := SEL(bpEDMFehlerAktiv AND blVisuBlink, VISU_SAFETY.cFARBE_BUTTON, VISU_SAFETY.cFARBE_ROT);
IF bpEDMFehlerAktiv THEN
  IF blVisuStoerung THEN fbSbStoerung.AddText( ', ' ); END_IF
  fbSbStoerung.AddText( 'EDM' );
  blVisuStoerung := TRUE;
END_IF

// FSoE / Operator Acknowledge
VISU_SAFETY.stOA.sText         := SEL(EV_ToPLC_bOperatorAckReq, 'OK', 'QUITTIEREN!');
VISU_SAFETY.stOA.sButton       := 'Quittieren';
VISU_SAFETY.stOA.dwFarbe       := SEL(EV_ToPLC_bOperatorAckReq, VISU_SAFETY.cFARBE_GRUEN, VISU_SAFETY.cFARBE_ORANGE);
VISU_SAFETY.stOA.dwButtonFarbe := SEL(EV_ToPLC_bOperatorAckReq AND blVisuBlink, VISU_SAFETY.cFARBE_BUTTON, VISU_SAFETY.cFARBE_ROT);
IF EV_ToPLC_bOperatorAckReq THEN
  IF blVisuStoerung THEN fbSbStoerung.AddText( ', ' ); END_IF
  fbSbStoerung.AddText( 'Quittierung FSoE' );
  blVisuStoerung := TRUE;
END_IF

// Not-Halt-Freigabe SPS (Umschalter)
VISU_SAFETY.stSPS.sText         := SEL(bgNotHalt_SPS_OK, 'AUS', 'EIN');
VISU_SAFETY.stSPS.sButton       := SEL(bgNotHalt_SPS_OK, 'Einschalten', 'Ausschalten');
VISU_SAFETY.stSPS.dwFarbe       := SEL(bgNotHalt_SPS_OK, VISU_SAFETY.cFARBE_GRAU, VISU_SAFETY.cFARBE_GRUEN);
VISU_SAFETY.stSPS.dwButtonFarbe := VISU_SAFETY.cFARBE_BUTTON;

// Sicherheitskreise
FOR wVisuIndex := 1 TO VISU_SAFETY.cMAX_SK DO
  VISU_SAFETY.astSK[wVisuIndex].bAusblenden := ( wVisuIndex < cERSTER_SICHERHEITSKREIS ) OR ( wVisuIndex > cLETZTER_SICHERHEITSKREIS );
  blVisuOK := GetBitFromWord(EV_ToPLC_SK_OK, (wVisuIndex-1));
  VISU_SAFETY.astSK[wVisuIndex].sText         := SEL(blVisuOK, 'ABGEFALLEN', 'OK');
  VISU_SAFETY.astSK[wVisuIndex].dwFarbe       := SEL(blVisuOK, VISU_SAFETY.cFARBE_ROT, VISU_SAFETY.cFARBE_GRUEN);
  VISU_SAFETY.astSK[wVisuIndex].dwKachelFarbe := SEL(blVisuOK, VISU_SAFETY.cFARBE_ROT_HELL, VISU_SAFETY.cFARBE_GRUEN_HELL);
  IF NOT VISU_SAFETY.astSK[wVisuIndex].bAusblenden AND NOT blVisuOK THEN
    IF blVisuStoerung THEN fbSbStoerung.AddText( ', ' ); END_IF
    fbSbStoerung.AddText( VISU_SAFETY.astSK[wVisuIndex].sName );
    blVisuStoerung := TRUE;
  END_IF
END_FOR

// Tueren
FOR wVisuIndex := 1 TO VISU_SAFETY.cMAX_TUEREN DO
  VISU_SAFETY.astTuer[wVisuIndex].bAusblenden := ( wVisuIndex < cERSTE_TUER ) OR ( wVisuIndex > cLETZTE_TUER );

  IF NOT VISU_SAFETY.astTuer[wVisuIndex].bAusblenden THEN
    VISU_SAFETY.astTuer[wVisuIndex].sZustand      := SEL(aTuer[wVisuIndex].bpTuerGeschlossen, 'OFFEN', 'GESCHLOSSEN');
    VISU_SAFETY.astTuer[wVisuIndex].dwFarbe       := SEL(aTuer[wVisuIndex].bpTuerGeschlossen, VISU_SAFETY.cFARBE_ORANGE, VISU_SAFETY.cFARBE_GRUEN);
    VISU_SAFETY.astTuer[wVisuIndex].sZuhaltung    := SEL(aTuer[wVisuIndex].out_bTuerZuhaltungDeaktivieren, 'Zuhaltung aktiv', 'Zuhaltung gelöst');
    VISU_SAFETY.astTuer[wVisuIndex].sButton       := SEL(aTuer[wVisuIndex].out_bTuerZuhaltungDeaktivieren, 'Zuhaltung lösen', 'Zuhaltung aktivieren');
    VISU_SAFETY.astTuer[wVisuIndex].dwButtonFarbe := SEL(aTuer[wVisuIndex].out_bTuerZuhaltungDeaktivieren, VISU_SAFETY.cFARBE_BUTTON, VISU_SAFETY.cFARBE_GRUEN);
    IF NOT aTuer[wVisuIndex].bpTuerGeschlossen THEN
      IF blVisuOffen THEN fbSbOffen.AddText( ', ' ); END_IF
      fbSbOffen.AddText( VISU_SAFETY.astTuer[wVisuIndex].sName );
      blVisuOffen := TRUE;
    END_IF
  END_IF
END_FOR

// Sammelstatus
fbSb.Init( ADR( VISU_SAFETY.sStatus ), SIZEOF( VISU_SAFETY.sStatus ) );
IF blVisuStoerung THEN
  fbSb.AddText( 'STÖRUNG: ' );
  fbSb.AddText( sVisuStoerung );
  VISU_SAFETY.dwStatusFarbe   := SEL(blVisuBlink, VISU_SAFETY.cFARBE_ROT_DUNKEL, VISU_SAFETY.cFARBE_ROT);
ELSE
  fbSb.AddText( 'SICHERHEIT: ALLES OK' );
  IF blVisuOffen THEN
    fbSb.AddText( '   (offen: ' );
    fbSb.AddText( sVisuOffen );
    fbSb.AddText( ')' );
  END_IF
  VISU_SAFETY.dwStatusFarbe   := VISU_SAFETY.cFARBE_GRUEN;
END_IF
END_IF // bgVisuAktiv
END_ACTION