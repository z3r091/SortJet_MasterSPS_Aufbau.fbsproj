(* METADATA
{
	"v3Meta": {
		"objectGuid": "b211a69e-d473-4dc0-bf58-fc8914298d91"
	}
}
*)
ACTION Auswertung
//-------------------------------------------------------------------------------------------------
// AUSWERTUNG DER BYTE REIHENFOLGE
//-------------------------------------------------------------------------------------------------

(* Hinweis:
   - Anzeige der Byte- Reihenfolge
     => Visualisierung
*)
SysMemCpy(ADR(aInByteAuftragsdatenScheibenID_1_0), ADR(in_stSenderAuftragsdaten.adwScheibenID_1[0]), 4 );
SysMemCpy(ADR(aInByteAuftragsdatenScheibenID_1_1), ADR(in_stSenderAuftragsdaten.adwScheibenID_1[1]), 4 );
SysMemCpy(ADR(aInByteAuftragsdatenScheibenID_1_2), ADR(in_stSenderAuftragsdaten.adwScheibenID_1[2]), 4 );
SysMemCpy(ADR(aInByteAuftragsdatenScheibenID_1_3), ADR(in_stSenderAuftragsdaten.adwScheibenID_1[3]), 4 );


(* Hinweis:
   - Anzeige der Byte- Reihenfolge (Gedreht)
     => Visualisierung
*)
aInDWordAuftragsdatenScheibenID[0] := SWAP_DWORD_SIEMENS(dwpWert := in_stSenderAuftragsdaten.adwScheibenID_1[0] );
aInDWordAuftragsdatenScheibenID[1] := SWAP_DWORD_SIEMENS(dwpWert := in_stSenderAuftragsdaten.adwScheibenID_1[1] );
aInDWordAuftragsdatenScheibenID[2] := SWAP_DWORD_SIEMENS(dwpWert := in_stSenderAuftragsdaten.adwScheibenID_1[2] );
aInDWordAuftragsdatenScheibenID[3] := SWAP_DWORD_SIEMENS(dwpWert := in_stSenderAuftragsdaten.adwScheibenID_1[3] );


//aInDWordAuftragsdatenScheibenID[0] := in_stSenderAuftragsdaten.adwScheibenID_1[0];
//aInDWordAuftragsdatenScheibenID[1] := in_stSenderAuftragsdaten.adwScheibenID_1[1];
//aInDWordAuftragsdatenScheibenID[2] := in_stSenderAuftragsdaten.adwScheibenID_1[2];
//aInDWordAuftragsdatenScheibenID[3] := in_stSenderAuftragsdaten.adwScheibenID_1[3];

SysMemCpy(ADR(aInByteSwapAuftragsdatenScheibenID_1_0), ADR(aInDWordAuftragsdatenScheibenID[0]), 4 );
SysMemCpy(ADR(aInByteSwapAuftragsdatenScheibenID_1_1), ADR(aInDWordAuftragsdatenScheibenID[1]), 4 );
SysMemCpy(ADR(aInByteSwapAuftragsdatenScheibenID_1_2), ADR(aInDWordAuftragsdatenScheibenID[2]), 4 );
SysMemCpy(ADR(aInByteSwapAuftragsdatenScheibenID_1_3), ADR(aInDWordAuftragsdatenScheibenID[3]), 4 );


(* Hinweis:
   - Anzeige der ID ins ASCII- Format
     => Visualisierung
*)
IF ( bpDatenformatASCII ) AND VISU_VARS.bgVisuAktiv THEN // nur fuer die Visu

  // ID-Text ohne CONCAT: ' ID: -a-b-c-...' (je Byte ein Zeichen aus der ascii-Tabelle)
  fbSb.Init( ADR( strScheibenID ), SIZEOF( strScheibenID ) );
  fbSb.AddText( ' ID: ' );
  FOR ilByte := 0 TO 3 DO
    fbSb.AddByte( 45 ); fbSb.AddText( ascii[aInByteSwapAuftragsdatenScheibenID_1_0[ilByte]] );
  END_FOR
  FOR ilByte := 0 TO 3 DO
    fbSb.AddByte( 45 ); fbSb.AddText( ascii[aInByteSwapAuftragsdatenScheibenID_1_1[ilByte]] );
  END_FOR
  FOR ilByte := 0 TO 3 DO
    fbSb.AddByte( 45 ); fbSb.AddText( ascii[aInByteSwapAuftragsdatenScheibenID_1_2[ilByte]] );
  END_FOR
  FOR ilByte := 0 TO 3 DO
    fbSb.AddByte( 45 ); fbSb.AddText( ascii[aInByteSwapAuftragsdatenScheibenID_1_3[ilByte]] );
  END_FOR

END_IF



(* Hinweis:
   - Anzeige des Live Counters
     => Visualisierung
*)
wlLiveCounterSender := SWAP_WORD( wpWert := in_wSenderLiveCounter) ;
END_ACTION