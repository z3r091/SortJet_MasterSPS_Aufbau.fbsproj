(* METADATA
{
	"v3Meta": {
		"objectGuid": "e5734df1-2783-4e57-b8f3-75adf18084e2"
	}
}
*)
METHOD M_KippenStarten
VAR_INPUT
  (* Hinweis:
     - Kippen als Referenz uebergeben, nicht uebergeben (ungueltige Referenz) wird nichts gemacht
  *)
  Kippen          : REFERENCE TO Kippen_FB_V01_00_00;
  epZielPosition  : Kippen_EN; // Sollposition aus dem Auftrag (eKippen_SollPosition, ..._NachEintransport, ..._NachAustransport)
  bpLangsamKippen : BOOL := FALSE; // Umrichter: mit reduzierter Geschwindigkeit und Beschleunigung positionieren
END_VAR
//-------------------------------------------------------------------------------------------------
// KIPPEN: STARTEN
//-------------------------------------------------------------------------------------------------
(* Hinweis:
   - Ohne die Ausbaustufe bKippen ist der Kippen-Baustein deaktiviert (bpAktivieren) und meldet sofort bpDone
*)
IF ( __ISVALIDREF( Kippen ) ) THEN
  Kippen.epZielPosition  := epZielPosition;
  Kippen.bpLangsamKippen := bpLangsamKippen;
  Kippen.bpPositionieren := TRUE;
END_IF
END_METHOD