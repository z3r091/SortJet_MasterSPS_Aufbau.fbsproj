(* METADATA
{
	"v3Meta": {
		"objectGuid": "9f76ef9d-9087-4a1a-8fed-c68f0838b509"
	}
}
*)
METHOD M_KippenFertig : BOOL
VAR_INPUT
  (* Hinweis:
     - Kippen als Referenz uebergeben, nicht uebergeben (ungueltige Referenz) gilt als fertig
  *)
  Kippen : REFERENCE TO Kippen_FB_V01_00_00;
END_VAR
//-------------------------------------------------------------------------------------------------
// KIPPEN: FERTIG
//-------------------------------------------------------------------------------------------------
(* Hinweis:
   - Fertig, wenn das Kippen auf Position ist oder nicht gestartet wurde
   - Ohne die Ausbaustufe bKippen meldet der deaktivierte Kippen-Baustein sofort bpDone
*)
M_KippenFertig := TRUE;

IF ( __ISVALIDREF( Kippen ) ) THEN
  M_KippenFertig := ( Kippen.bpDone OR NOT Kippen.bpPositionieren );
END_IF
END_METHOD