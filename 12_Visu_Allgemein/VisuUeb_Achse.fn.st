(* METADATA
{
	"v3Meta": {
		"objectGuid": "3979691c-e077-4914-8fb4-604417bd71fb"
	}
}
*)
FUNCTION VisuUeb_Achse : BOOL
VAR_IN_OUT
  stAchse   : VisuUeb_Achse_ST;
  bInit     : BOOL;  // Skalierung initialisiert (RETAIN)
  rMin      : REAL;  // gelerntes Minimum (RETAIN)
  rMax      : REAL;  // gelerntes Maximum (RETAIN)
END_VAR
VAR_INPUT
  rIst         : REAL;
  rZiel        : REAL;
  rSpeed       : REAL;
  bPositionierung : BOOL;
  bReferenziert   : BOOL;
  bFehler         : BOOL;
  bMinEnd         : BOOL;
  bMaxEnd         : BOOL;
  bNeuLernen      : BOOL;
  bBlink          : BOOL;
  rSkalaMin       : REAL;  // gemeinsamer Darstellungsbereich mehrerer Achsen (Max <= Min: eigener Bereich)
  rSkalaMax       : REAL;
END_VAR
VAR
  fbSb    : StringBuilder_FB; // ohne CONCAT
  rSpanne : REAL;
  rFaktor : REAL;
  iWeg    : INT;
  rDarstMin : REAL;
END_VAR
// Skalierung lernen (nur mit gueltiger Referenz)
IF bNeuLernen THEN
  bInit := FALSE;
END_IF
IF bReferenziert THEN
  IF NOT bInit THEN
    rMin  := rIst;
    rMax  := rIst;
    bInit := TRUE;
  END_IF
  rMin := MIN(rMin, rIst);
  rMax := MAX(rMax, rIst);
  IF bPositionierung THEN
    rMin := MIN(rMin, rZiel);
    rMax := MAX(rMax, rZiel);
  END_IF
END_IF

IF rSkalaMax > rSkalaMin THEN
  rDarstMin := rSkalaMin;
  rSpanne   := MAX(rSkalaMax - rSkalaMin, VISU_UEBERSICHT.cMIN_SPANNE_MM);
ELSE
  rDarstMin := rMin;
  rSpanne   := MAX(rMax - rMin, VISU_UEBERSICHT.cMIN_SPANNE_MM);
END_IF
iWeg    := VISU_UEBERSICHT.cBAHN_LAENGE_PX - VISU_UEBERSICHT.cWAGEN_LAENGE_PX;

rFaktor := LIMIT(0.0, (rIst - rDarstMin) / rSpanne, 1.0);
stAchse.iPixel := REAL_TO_INT(rFaktor * INT_TO_REAL(iWeg));
rFaktor := LIMIT(0.0, (rZiel - rDarstMin) / rSpanne, 1.0);
stAchse.iZielPixel := REAL_TO_INT(rFaktor * INT_TO_REAL(iWeg));

stAchse.rIstPos         := rIst;
stAchse.rZielPos        := rZiel;
stAchse.rSpeed          := rSpeed;
stAchse.bPositionierung := bPositionierung;
stAchse.bReferenziert   := bReferenziert;
fbSb.Init( ADR( stAchse.sIstPos ), SIZEOF( stAchse.sIstPos ) );
fbSb.AddText( 'Ist  ' );
fbSb.AddFix( rIst, 0 );
fbSb.AddText( ' mm' );
fbSb.Init( ADR( stAchse.sZielPos ), SIZEOF( stAchse.sZielPos ) );
IF bPositionierung THEN
  fbSb.AddText( 'Ziel  ' );
  fbSb.AddFix( rZiel, 0 );
  fbSb.AddText( ' mm' );
ELSE
  fbSb.AddText( 'Ziel  -' );
END_IF
fbSb.Init( ADR( stAchse.sSpeed ), SIZEOF( stAchse.sSpeed ) );
fbSb.AddText( 'v  ' );
fbSb.AddFix( rSpeed, 0 );
fbSb.AddText( ' mm/s' );
fbSb.Init( ADR( stAchse.sBereich ), SIZEOF( stAchse.sBereich ) );
fbSb.AddText( 'Bereich ' );
fbSb.AddFix( rMin, 0 );
fbSb.AddText( ' mm ... ' );
fbSb.AddFix( rMax, 0 );
fbSb.AddText( ' mm' );

IF bFehler THEN
  stAchse.dwKoerperFarbe := SEL(bBlink, 16#FF8C2F2F, VISU_UEBERSICHT.cFARBE_ROT);
ELSIF NOT bReferenziert THEN
  stAchse.dwKoerperFarbe := VISU_UEBERSICHT.cFARBE_ORANGE;
ELSIF bPositionierung THEN
  stAchse.dwKoerperFarbe := 16#FF1C64CC;
ELSE
  stAchse.dwKoerperFarbe := VISU_UEBERSICHT.cFARBE_BLAU;
END_IF
stAchse.dwMinEndFarbe := SEL(bMinEnd, VISU_UEBERSICHT.cFARBE_GRAU_HELL, VISU_UEBERSICHT.cFARBE_ROT);
stAchse.dwMaxEndFarbe := SEL(bMaxEnd, VISU_UEBERSICHT.cFARBE_GRAU_HELL, VISU_UEBERSICHT.cFARBE_ROT);
VisuUeb_Achse := bInit;
END_FUNCTION