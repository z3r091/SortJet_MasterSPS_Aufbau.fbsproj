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
blVisuBlink   := Global_Vars.gbFlashbit05sec;
sVisuStoerung := '';
sVisuOffen    := '';

// Not-Halt
VISU_SAFETY.stNotHalt.sText         := SEL(EV_ToPLC_bNothalt_OK, 'AUSGELÖST', 'OK');
VISU_SAFETY.stNotHalt.sButton       := 'Quittieren';
VISU_SAFETY.stNotHalt.dwFarbe       := SEL(EV_ToPLC_bNothalt_OK, VISU_SAFETY.cFARBE_ROT, VISU_SAFETY.cFARBE_GRUEN);
VISU_SAFETY.stNotHalt.dwButtonFarbe := SEL(NOT EV_ToPLC_bNothalt_OK AND blVisuBlink, VISU_SAFETY.cFARBE_BUTTON, VISU_SAFETY.cFARBE_ROT);
IF NOT EV_ToPLC_bNothalt_OK THEN
  sVisuStoerung := CONCAT(sVisuStoerung, 'Not-Halt, ');
END_IF

// EDM
VISU_SAFETY.stEDM.sText         := SEL(bpEDMFehlerAktiv, 'OK', 'FEHLER');
VISU_SAFETY.stEDM.sButton       := 'Quittieren';
VISU_SAFETY.stEDM.dwFarbe       := SEL(bpEDMFehlerAktiv, VISU_SAFETY.cFARBE_GRUEN, VISU_SAFETY.cFARBE_ROT);
VISU_SAFETY.stEDM.dwButtonFarbe := SEL(bpEDMFehlerAktiv AND blVisuBlink, VISU_SAFETY.cFARBE_BUTTON, VISU_SAFETY.cFARBE_ROT);
IF bpEDMFehlerAktiv THEN
  sVisuStoerung := CONCAT(sVisuStoerung, 'EDM, ');
END_IF

// FSoE / Operator Acknowledge
VISU_SAFETY.stOA.sText         := SEL(EV_ToPLC_bOperatorAckReq, 'OK', 'QUITTIEREN!');
VISU_SAFETY.stOA.sButton       := 'Quittieren';
VISU_SAFETY.stOA.dwFarbe       := SEL(EV_ToPLC_bOperatorAckReq, VISU_SAFETY.cFARBE_GRUEN, VISU_SAFETY.cFARBE_ORANGE);
VISU_SAFETY.stOA.dwButtonFarbe := SEL(EV_ToPLC_bOperatorAckReq AND blVisuBlink, VISU_SAFETY.cFARBE_BUTTON, VISU_SAFETY.cFARBE_ROT);
IF EV_ToPLC_bOperatorAckReq THEN
  sVisuStoerung := CONCAT(sVisuStoerung, 'Quittierung FSoE, ');
END_IF

// Not-Halt-Freigabe SPS (Umschalter)
VISU_SAFETY.stSPS.sText         := SEL(bgNotHalt_SPS_OK, 'AUS', 'EIN');
VISU_SAFETY.stSPS.sButton       := SEL(bgNotHalt_SPS_OK, 'Einschalten', 'Ausschalten');
VISU_SAFETY.stSPS.dwFarbe       := SEL(bgNotHalt_SPS_OK, VISU_SAFETY.cFARBE_GRAU, VISU_SAFETY.cFARBE_GRUEN);
VISU_SAFETY.stSPS.dwButtonFarbe := VISU_SAFETY.cFARBE_BUTTON;

// Sicherheitskreise
FOR wVisuIndex := 1 TO VISU_SAFETY.cMAX_SK DO
  VISU_SAFETY.astSK[wVisuIndex].bAusblenden := ( wVisuIndex < cERSTER_SICHERHEITSKREIS ) OR ( wVisuIndex > cLETZTER_SICHERHEITSKREIS );
  VISU_SAFETY.astSK[wVisuIndex].sName       := CONCAT('SK ', WORD_TO_STRING(wVisuIndex));
  blVisuOK := GetBitFromWord(EV_ToPLC_SK_OK, (wVisuIndex-1));
  VISU_SAFETY.astSK[wVisuIndex].sText         := SEL(blVisuOK, 'ABGEFALLEN', 'OK');
  VISU_SAFETY.astSK[wVisuIndex].dwFarbe       := SEL(blVisuOK, VISU_SAFETY.cFARBE_ROT, VISU_SAFETY.cFARBE_GRUEN);
  VISU_SAFETY.astSK[wVisuIndex].dwKachelFarbe := SEL(blVisuOK, VISU_SAFETY.cFARBE_ROT_HELL, VISU_SAFETY.cFARBE_GRUEN_HELL);
  IF NOT VISU_SAFETY.astSK[wVisuIndex].bAusblenden AND NOT blVisuOK THEN
    sVisuStoerung := CONCAT(sVisuStoerung, CONCAT(VISU_SAFETY.astSK[wVisuIndex].sName, ', '));
  END_IF
END_FOR

// Tueren
FOR wVisuIndex := 1 TO VISU_SAFETY.cMAX_TUEREN DO
  VISU_SAFETY.astTuer[wVisuIndex].bAusblenden := ( wVisuIndex < cERSTE_TUER ) OR ( wVisuIndex > cLETZTE_TUER );
  VISU_SAFETY.astTuer[wVisuIndex].sName       := CONCAT('Tür ', WORD_TO_STRING(wVisuIndex));

  IF NOT VISU_SAFETY.astTuer[wVisuIndex].bAusblenden THEN
    // Button: Zuhaltung loesen / aktivieren, Auswertung (Flanke) im Tuerschalter_FB
    aTuer[wVisuIndex].bpVisuZuhaltungUmschalten := VISU_SAFETY.astTuer[wVisuIndex].bButton;

    VISU_SAFETY.astTuer[wVisuIndex].sZustand      := SEL(aTuer[wVisuIndex].bpTuerGeschlossen, 'OFFEN', 'GESCHLOSSEN');
    VISU_SAFETY.astTuer[wVisuIndex].dwFarbe       := SEL(aTuer[wVisuIndex].bpTuerGeschlossen, VISU_SAFETY.cFARBE_ORANGE, VISU_SAFETY.cFARBE_GRUEN);
    VISU_SAFETY.astTuer[wVisuIndex].sZuhaltung    := SEL(aTuer[wVisuIndex].out_bTuerZuhaltungDeaktivieren, 'Zuhaltung aktiv', 'Zuhaltung gelöst');
    VISU_SAFETY.astTuer[wVisuIndex].sButton       := SEL(aTuer[wVisuIndex].out_bTuerZuhaltungDeaktivieren, 'Zuhaltung lösen', 'Zuhaltung aktivieren');
    VISU_SAFETY.astTuer[wVisuIndex].dwButtonFarbe := SEL(aTuer[wVisuIndex].out_bTuerZuhaltungDeaktivieren, VISU_SAFETY.cFARBE_BUTTON, VISU_SAFETY.cFARBE_GRUEN);
    IF NOT aTuer[wVisuIndex].bpTuerGeschlossen THEN
      sVisuOffen := CONCAT(sVisuOffen, CONCAT(VISU_SAFETY.astTuer[wVisuIndex].sName, ', '));
    END_IF
  END_IF
END_FOR

// Sammelstatus
IF LEN(sVisuStoerung) > 2 THEN
  sVisuStoerung               := LEFT(sVisuStoerung, LEN(sVisuStoerung) - 2);
  VISU_SAFETY.sStatus         := CONCAT('STÖRUNG: ', sVisuStoerung);
  VISU_SAFETY.dwStatusFarbe   := SEL(blVisuBlink, VISU_SAFETY.cFARBE_ROT_DUNKEL, VISU_SAFETY.cFARBE_ROT);
ELSE
  VISU_SAFETY.sStatus         := 'SICHERHEIT: ALLES OK';
  IF LEN(sVisuOffen) > 2 THEN
    sVisuOffen          := LEFT(sVisuOffen, LEN(sVisuOffen) - 2);
    VISU_SAFETY.sStatus := CONCAT(VISU_SAFETY.sStatus, CONCAT('   (offen: ', CONCAT(sVisuOffen, ')')));
  END_IF
  VISU_SAFETY.dwStatusFarbe   := VISU_SAFETY.cFARBE_GRUEN;
END_IF
END_ACTION
