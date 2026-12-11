(* METADATA
{
	"v3Meta": {
		"objectGuid": "2f5f4772-16e2-4c66-b128-d6861f613a1d"
	}
}
*)
METHOD PUBLIC Init
VAR_INPUT
  pZiel     : POINTER TO BYTE;  // ADR( Zielstring )
  udiGroesse : UDINT;          // SIZEOF( Zielstring )
END_VAR
// Zielstring setzen und leeren: Init( ADR( sZiel ), SIZEOF( sZiel ) )
pBuf  := pZiel;
uiLen := 0;
IF ( pBuf = 0 ) OR ( udiGroesse = 0 ) THEN
  pBuf  := 0;
  uiMax := 0;
  RETURN;
END_IF
uiMax := UDINT_TO_UINT( MIN( udiGroesse - 1, 65534 ) );
pBuf^ := 0;
END_METHOD
