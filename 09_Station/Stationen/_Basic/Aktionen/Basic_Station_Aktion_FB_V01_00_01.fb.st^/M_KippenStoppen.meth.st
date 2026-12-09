(* METADATA
{
	"v3Meta": {
		"objectGuid": "65ca451f-8e84-4b99-9a59-3f61e9c7f795"
	}
}
*)
METHOD M_KippenStoppen
VAR_INPUT
  (* Hinweis:
     - Kippen als Referenz uebergeben, nicht uebergeben (ungueltige Referenz) wird nichts gemacht
  *)
  Kippen : REFERENCE TO Kippen_FB_V01_00_00;
END_VAR
//-------------------------------------------------------------------------------------------------
// KIPPEN: STOPPEN
//-------------------------------------------------------------------------------------------------
(* Hinweis:
   - Positionieren und Langsam-Kippen zuruecksetzen (Abschluss der Bewegung, Fehler, Abbruch der Aktion)
*)
IF ( __ISVALIDREF( Kippen ) ) THEN
  Kippen.bpPositionieren := FALSE;
  Kippen.bpLangsamKippen := FALSE;
END_IF
END_METHOD