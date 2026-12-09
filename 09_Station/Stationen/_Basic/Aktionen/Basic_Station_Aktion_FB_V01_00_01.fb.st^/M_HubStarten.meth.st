(* METADATA
{
	"v3Meta": {
		"objectGuid": "6aa40a8d-331d-43d1-9f4c-53c247b4ef7c"
	}
}
*)
METHOD M_HubStarten
VAR_INPUT
  (* Hinweis:
     - Hub als Referenz uebergeben, nicht uebergeben (ungueltige Referenz) wird nichts gemacht
  *)
  Hub            : REFERENCE TO Hub_FB_V01_00_00;
  epZielPosition : Hub_EN; // Sollposition aus dem Auftrag (eHub, eHub_NachEintransport, eHub_NachAustransport)
END_VAR
//-------------------------------------------------------------------------------------------------
// HUB: STARTEN
//-------------------------------------------------------------------------------------------------
(* Hinweis:
   - Hub auf die Sollposition fahren (nur Oben / Unten, sonst keine Bewegung)
   - Nur mit der Ausbaustufe bHub
*)
IF ( __ISVALIDREF( Hub ) ) THEN
  IF ( BasisStationsParameter.stMKs.stStationsAufbau.bHub ) THEN
    Hub.bpStartHubAuf := ( epZielPosition = eHub_Oben );
    Hub.bpStartHubAb  := ( epZielPosition = eHub_Unten );
  END_IF
END_IF
END_METHOD