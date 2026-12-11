(* METADATA
{
	"v3Meta": {
		"objectGuid": "422df3af-4ae5-4189-9815-cfc44fd79acb"
	}
}
*)
METHOD PUBLIC AddText
VAR_IN_OUT CONSTANT
  sText : STRING;
END_VAR
VAR
  pQuelle : POINTER TO BYTE;
  pZiel   : POINTER TO BYTE;
END_VAR
// Text anhaengen (Literal oder STRING beliebiger Laenge)
IF ( pBuf = 0 ) THEN
  RETURN;
END_IF
pQuelle := ADR( sText );
pZiel   := pBuf + uiLen;
WHILE ( pQuelle^ <> 0 ) AND ( uiLen < uiMax ) DO
  pZiel^  := pQuelle^;
  pQuelle := pQuelle + 1;
  pZiel   := pZiel + 1;
  uiLen   := uiLen + 1;
END_WHILE
pZiel^ := 0;
END_METHOD
