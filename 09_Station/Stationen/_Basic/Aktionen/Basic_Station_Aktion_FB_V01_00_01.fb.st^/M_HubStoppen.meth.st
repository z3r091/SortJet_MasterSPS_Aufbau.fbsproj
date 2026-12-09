(* METADATA
{
	"v3Meta": {
		"objectGuid": "3fba8313-3f5e-424c-8a35-93f6f9506ffb"
	}
}
*)
METHOD M_HubStoppen
VAR_INPUT
  (* Hinweis:
     - Hub als Referenz uebergeben, nicht uebergeben (ungueltige Referenz) wird nichts gemacht
  *)
  Hub : REFERENCE TO Hub_FB_V01_00_00;
END_VAR
//-------------------------------------------------------------------------------------------------
// HUB: STOPPEN
//-------------------------------------------------------------------------------------------------
(* Hinweis:
   - Startsignale Auf / Ab zuruecksetzen (Abschluss der Bewegung, Fehler, Abbruch der Aktion)
*)
IF ( __ISVALIDREF( Hub ) ) THEN
  Hub.bpStartHubAuf := FALSE;
  Hub.bpStartHubAb  := FALSE;
END_IF
END_METHOD