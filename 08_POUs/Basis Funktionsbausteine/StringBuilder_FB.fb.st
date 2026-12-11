(* METADATA
{
	"v3Meta": {
		"objectGuid": "56ac3c99-ce1a-4ffc-a714-74b550dedff8"
	}
}
*)
(* Schneller Ersatz fuer CONCAT-Ketten
   - Schreibt direkt in den Zielstring und merkt sich die aktuelle Laenge:
     keine 256-Byte-Zwischenstrings, kein LEN, keine Kopie der Rueckgabewerte
   - Zahlen werden direkt als Ziffern geschrieben (kein *_TO_STRING)
   - Zu lange Texte werden am Ende des Zielstrings abgeschnitten

   Beispiel:
     fbSb.Init( ADR( sZiel ), SIZEOF( sZiel ) );
     fbSb.AddText( 'Achse ' );
     fbSb.AddUDINT( wAchse );
     fbSb.AddText( ': ' );
     fbSb.AddFix( rPosition, 2 );
     fbSb.AddText( ' mm' );
*)
FUNCTION_BLOCK StringBuilder_FB
VAR
  pBuf  : POINTER TO BYTE; // Zielstring
  uiMax : UINT;            // max. Zeichen (ohne Endekennung)
  uiLen : UINT;            // aktuelle Laenge
END_VAR
END_FUNCTION_BLOCK
