(* METADATA
{
	"v3Meta": {
		"objectGuid": "e71d18ad-be72-46a0-818f-b835d457fbfa"
	}
}
*)
ACTION Auswertung
//-------------------------------------------------------------------------------------------------
// AUSWERTUNG DER BYTE REIHENFOLGE
//-------------------------------------------------------------------------------------------------

(* Hinweis:
   - Anzeige der Byte- Reihenfolge der Lade-ID auf dem Bus
     => Visualisierung
*)
SysMemCpy( ADR( aOutByteLadeID ), ADR( out_awSenderLadeID ), SIZEOF( aOutByteLadeID ) );

(* Hinweis:
   - Anzeige der ID ins ASCII- Format
     => Visualisierung
*)
IF ( bpDatenformatASCII ) AND VISU_VARS.bgVisuAktiv THEN // nur fuer die Visu

  // ID-Text ohne CONCAT (StringBuilder_FB)
  fbSb.Init( ADR( strScheibenID ), SIZEOF( strScheibenID ) );
  fbSb.AddText( ' ID: ' );
  FOR ilIndex := 0 TO 15 DO
    fbSb.AddText( ascii[aOutByteLadeID[ilIndex]] );
  END_FOR

END_IF
END_ACTION