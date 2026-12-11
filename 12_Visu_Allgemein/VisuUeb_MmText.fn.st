(* METADATA
{
	"v3Meta": {
		"objectGuid": "478effab-2bb6-4cba-a63b-7b7e6c506f75"
	}
}
*)
FUNCTION VisuUeb_MmText : STRING(40)
VAR_INPUT
  sPrefix : STRING(20);
  rWert   : REAL;
  sEinheit: STRING(10) := ' mm';
END_VAR
VAR
  fbSb  : StringBuilder_FB; // ohne CONCAT
  sText : STRING(40);
END_VAR
fbSb.Init( ADR( sText ), SIZEOF( sText ) );
fbSb.AddText( sPrefix );
fbSb.AddFix( rWert, 0 );
fbSb.AddText( sEinheit );
VisuUeb_MmText := sText;
END_FUNCTION