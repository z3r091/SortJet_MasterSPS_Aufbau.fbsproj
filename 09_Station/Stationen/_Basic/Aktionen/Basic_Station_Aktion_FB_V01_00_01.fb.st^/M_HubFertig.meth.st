(* METADATA
{
	"v3Meta": {
		"objectGuid": "464a57de-9f71-4eef-a701-ee9b8f7058fc"
	}
}
*)
METHOD M_HubFertig : BOOL
VAR_INPUT
  (* Hinweis:
     - Hub als Referenz uebergeben, nicht uebergeben (ungueltige Referenz) gilt als fertig
  *)
  Hub : REFERENCE TO Hub_FB_V01_00_00;
END_VAR
//-------------------------------------------------------------------------------------------------
// HUB: FERTIG
//-------------------------------------------------------------------------------------------------
(* Hinweis:
   - Fertig, wenn der Hub auf Position ist, nicht gestartet wurde oder nicht vorhanden ist (Ausbaustufe bHub)
*)
M_HubFertig := TRUE;

IF ( __ISVALIDREF( Hub ) ) THEN
  IF ( BasisStationsParameter.stMKs.stStationsAufbau.bHub
       AND ( Hub.bpStartHubAuf OR Hub.bpStartHubAb ) )
  THEN
    M_HubFertig := Hub.bpDone;
  END_IF
END_IF
END_METHOD