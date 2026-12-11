(* METADATA
{
	"v3Meta": {
		"objectGuid": "3db750ae-3312-45d0-9b35-16a595879730"
	}
}
*)
METHOD PUBLIC AddUDINT
VAR_INPUT
  udiWert : UDINT;
END_VAR
VAR
  abZiffer : ARRAY[0..9] OF BYTE;
  iAnzahl  : INT;
END_VAR
// Ganzzahl ohne Vorzeichen anhaengen (auch fuer BYTE / WORD / UINT)
REPEAT
  abZiffer[iAnzahl] := UDINT_TO_BYTE( udiWert MOD 10 ) + 48;
  udiWert := udiWert / 10;
  iAnzahl := iAnzahl + 1;
UNTIL ( udiWert = 0 )
END_REPEAT

WHILE ( iAnzahl > 0 ) DO
  iAnzahl := iAnzahl - 1;
  AddByte( abZiffer[iAnzahl] );
END_WHILE
END_METHOD
