(* METADATA
{
	"v3Meta": {
		"objectGuid": "f398e717-0dce-40bc-90e9-88259e087e99"
	}
}
*)
FUNCTION VisuAv_Zahl : STRING(40)
VAR_INPUT
  rWert       : REAL;
  uiNachkomma : UINT := 1; // 0..3 Nachkommastellen
  sEinheit    : STRING(12);
END_VAR
VAR
  fbSb  : StringBuilder_FB;
  sZahl : STRING(40);
END_VAR
// Zahl gerundet mit fester Anzahl Nachkommastellen (Dezimalpunkt) und Einheit
// - Ohne CONCAT (StringBuilder_FB); im Programm besser direkt StringBuilder_FB.AddFix verwenden
fbSb.Init( ADR( sZahl ), SIZEOF( sZahl ) );
fbSb.AddFix( rWert, uiNachkomma );
fbSb.AddText( sEinheit );
VisuAv_Zahl := sZahl;
END_FUNCTION