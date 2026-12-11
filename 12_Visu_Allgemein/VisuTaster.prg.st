(* METADATA
{
	"v3Meta": {
		"objectGuid": "f54f070e-f176-48f1-9814-2750c7d84f30"
	}
}
*)
(* Erfassung der Visu-Taster (Eingabe 'tap'), die in der SlowTask ausgewertet werden
   - Aufruf in Main (MainTask), nur wenn eine Visu aktiv ist
   - Ein kurzer Klick ist kuerzer als der SlowTask-Zyklus und wuerde dort verloren gehen
   - Auswertung mit VisuTaster.fbXxx.Abholen() in VisuInbetriebnahme_PRG, VisuHand_PRG, VisuUebersicht_PRG
*)
PROGRAM VisuTaster
VAR
  // VisuInbetriebnahme_PRG
  fbQuittSenden      : VisuTaster_FB;
  fbFehlerAusloesen  : VisuTaster_FB;
  fbWatchIOSetzen    : VisuTaster_FB;
  fbWatchIOZurueck   : VisuTaster_FB;
  fbAKSystemcheck    : VisuTaster_FB;
  fbAKAutomatik      : VisuTaster_FB;
  fbAKStop           : VisuTaster_FB;
  fbStopAlle         : VisuTaster_FB;
  fbStAnlegen        : VisuTaster_FB;
  fbStStation        : VisuTaster_FB;
  fbStBelegt         : VisuTaster_FB;
  fbShPositionieren  : VisuTaster_FB;
  fbShEintransport   : VisuTaster_FB;
  fbShAustransport   : VisuTaster_FB;

  // VisuHand_PRG
  fbAnlageReset      : VisuTaster_FB;
  afbResetSt         : ARRAY[201..208] OF VisuTaster_FB;
  afbResetSh         : ARRAY[101..102] OF VisuTaster_FB;
  afbResetTS         : ARRAY[151..152] OF VisuTaster_FB;
  afbResetFW         : ARRAY[301..305] OF VisuTaster_FB;
  wlIdx              : WORD;

  // VisuUebersicht_PRG
  fbSkalierungNeuLernen : VisuTaster_FB;
END_VAR
// VisuInbetriebnahme_PRG
fbQuittSenden(     bTaster := VISU_IB.bQuittSenden );
fbFehlerAusloesen( bTaster := VISU_VARS.bgVISUFehlerAusloesen );
fbWatchIOSetzen(   bTaster := VISU_VARS.bgVISUWatchIOSetzen );
fbWatchIOZurueck(  bTaster := VISU_VARS.bgVISUWatchIOZuruecksetzen );
fbAKSystemcheck(   bTaster := VISU_IB.bAKSystemcheck );
fbAKAutomatik(     bTaster := VISU_IB.bAKAutomatik );
fbAKStop(          bTaster := VISU_IB.bAKStop );
fbStopAlle(        bTaster := VISU_IB.bStopAlle );
fbStAnlegen(       bTaster := VISU_IB.bStAnlegen );
fbStStation(       bTaster := VISU_IB.bStStation );
fbStBelegt(        bTaster := VISU_IB.bStBelegt );
fbShPositionieren( bTaster := VISU_IB.bShPositionieren );
fbShEintransport(  bTaster := VISU_IB.bShEintransport );
fbShAustransport(  bTaster := VISU_IB.bShAustransport );

// VisuHand_PRG
fbAnlageReset( bTaster := VISU_HAND.bAnlageResetTaster );
afbResetSt[201]( bTaster := VISU_HAND.st201.bResetTaster );
afbResetSt[202]( bTaster := VISU_HAND.st202.bResetTaster );
afbResetSt[203]( bTaster := VISU_HAND.st203.bResetTaster );
afbResetSt[204]( bTaster := VISU_HAND.st204.bResetTaster );
afbResetSt[205]( bTaster := VISU_HAND.st205.bResetTaster );
afbResetSt[206]( bTaster := VISU_HAND.st206.bResetTaster );
afbResetSt[207]( bTaster := VISU_HAND.st207.bResetTaster );
afbResetSt[208]( bTaster := VISU_HAND.st208.bResetTaster );
afbResetSh[101]( bTaster := VISU_HAND.st101.bResetTaster );
afbResetSh[102]( bTaster := VISU_HAND.st102.bResetTaster );
afbResetTS[151]( bTaster := VISU_HAND.st151.bResetTaster );
afbResetTS[152]( bTaster := VISU_HAND.st152.bResetTaster );
FOR wlIdx := 301 TO 305 DO
  afbResetFW[wlIdx]( bTaster := VISU_HAND.astFW[wlIdx].bResetTaster );
END_FOR

// VisuUebersicht_PRG
fbSkalierungNeuLernen( bTaster := VISU_UEBERSICHT.bSkalierungNeuLernen );
END_PROGRAM
