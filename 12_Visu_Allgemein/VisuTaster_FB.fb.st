(* METADATA
{
	"v3Meta": {
		"objectGuid": "3592b647-fcc6-47bb-9081-d6413a668f46"
	}
}
*)
(* Visu-Taster ohne verlorene Klicks
   - Aufruf in der schnellen Task (MainTask, s. VisuTaster): jede steigende Flanke zaehlt uiZaehler hoch
   - Auswertung in der langsamen Task mit Abholen(): liefert einmal TRUE je Klick, auch wenn der Taster
     zwischen zwei Durchlaeufen der langsamen Task schon wieder losgelassen wurde
   - uiZaehler schreibt nur die schnelle Task, uiAbgeholt nur die langsame => kein Schreibkonflikt
*)
FUNCTION_BLOCK VisuTaster_FB
VAR_INPUT
  bTaster : BOOL; // Visu-Variable (Eingabe 'tap')
END_VAR
VAR
  rtlTaster  : R_TRIG;
  uiZaehler  : UINT;
  uiAbgeholt : UINT;
END_VAR
rtlTaster( CLK := bTaster );
IF ( rtlTaster.Q ) THEN
  uiZaehler := uiZaehler + 1;
END_IF
END_FUNCTION_BLOCK
