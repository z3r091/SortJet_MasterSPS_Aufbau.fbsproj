(* METADATA
{
	"v3Meta": {
		"objectGuid": "a3df9545-2d57-4faf-b956-134a1cd7573d"
	}
}
*)
METHOD PUBLIC AddByte
VAR_INPUT
  byZeichen : BYTE;
END_VAR
VAR
  pZiel : POINTER TO BYTE;
END_VAR
// Ein Zeichen anhaengen (ASCII-Code, z.B. 45 = '-')
IF ( pBuf = 0 ) OR ( uiLen >= uiMax ) THEN
  RETURN;
END_IF
pZiel  := pBuf + uiLen;
pZiel^ := byZeichen;
pZiel  := pZiel + 1;
pZiel^ := 0;
uiLen  := uiLen + 1;
END_METHOD
