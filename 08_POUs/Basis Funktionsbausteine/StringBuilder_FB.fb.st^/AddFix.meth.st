(* METADATA
{
	"v3Meta": {
		"objectGuid": "9688f095-b460-44e4-a3e5-a303587b89c8"
	}
}
*)
METHOD PUBLIC AddFix
VAR_INPUT
  rWert       : REAL;
  uiNachkomma : UINT;
END_VAR
VAR
  diFaktor : DINT;
  diWert   : DINT;
  udiBetrag : UDINT;
  udiTeiler : UDINT;
END_VAR
// Zahl gerundet mit fester Anzahl Nachkommastellen (0..3) und Dezimalpunkt anhaengen, z.B. 12.50
CASE MIN( uiNachkomma, 3 ) OF
  0: diFaktor := 1;
  1: diFaktor := 10;
  2: diFaktor := 100;
ELSE
  diFaktor := 1000;
END_CASE

diWert := REAL_TO_DINT( rWert * DINT_TO_REAL( diFaktor ) );
IF ( diWert < 0 ) THEN
  AddByte( 45 ); // '-'
  udiBetrag := DINT_TO_UDINT( -( diWert + 1 ) ) + 1;
ELSE
  udiBetrag := DINT_TO_UDINT( diWert );
END_IF

AddUDINT( udiBetrag / DINT_TO_UDINT( diFaktor ) );

IF ( diFaktor > 1 ) THEN
  AddByte( 46 ); // '.'
  // Nachkommastellen mit fuehrenden Nullen
  udiBetrag := udiBetrag MOD DINT_TO_UDINT( diFaktor );
  udiTeiler := DINT_TO_UDINT( diFaktor ) / 10;
  WHILE ( udiTeiler > 0 ) DO
    AddByte( UDINT_TO_BYTE( ( udiBetrag / udiTeiler ) MOD 10 ) + 48 );
    udiTeiler := udiTeiler / 10;
  END_WHILE
END_IF
END_METHOD
