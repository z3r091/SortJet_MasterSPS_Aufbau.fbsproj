(* METADATA
{
	"v3Meta": {
		"objectGuid": "abfa713b-695b-4d59-81f6-3a32edb5db53"
	}
}
*)
METHOD PUBLIC AddDINT
VAR_INPUT
  diWert : DINT;
END_VAR
// Ganzzahl mit Vorzeichen anhaengen
IF ( diWert < 0 ) THEN
  AddByte( 45 ); // '-'
  AddUDINT( DINT_TO_UDINT( -( diWert + 1 ) ) + 1 ); // auch fuer DINT-Minimum
ELSE
  AddUDINT( DINT_TO_UDINT( diWert ) );
END_IF
END_METHOD
