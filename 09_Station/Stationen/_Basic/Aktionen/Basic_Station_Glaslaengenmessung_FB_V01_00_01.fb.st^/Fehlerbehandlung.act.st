(* METADATA
{
	"v3Meta": {
		"objectGuid": "43c62405-bc4a-498d-994c-9f4a0d9483b3"
	}
}
*)
ACTION Fehlerbehandlung
(* Hinweis:
   - Aufruf vor dem CASE, solange die Glaslaengenmessung angefordert ist
   - Bei Fehler: Komponente stoppen, Fehlernummer uebernehmen, STEP_900_E
   - Optionale Komponenten nur abfragen, wenn sie beteiligt sind und die Station sie uebergeben hat
     (blMitAnschlag, blMitHubrahmen mit __ISVALIDREF, siehe Eingaenge)
*)

// Ausnahmesituation
IF ( blMitAnschlag ) THEN
  IF ( blAnschlagFehler ) THEN
    Anschlag.bpStartAusfahren := FALSE;
    Anschlag.bpStartEinfahren := FALSE;
    BasisStationsParameter.awFehlerInformationen[1] := cZYLINDER_ANSCHLAG;
    BasisStationsParameter.wFehlerNummer := Anschlag.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF
END_IF

IF ( blMitHubrahmen ) THEN
  IF ( blHubrahmenFehler ) THEN
    Hubrahmen.bpStartAusfahren := FALSE;
    Hubrahmen.bpStartEinfahren := FALSE;
    BasisStationsParameter.awFehlerInformationen[1] := cZYLINDER_HUBRAHMEN;
    BasisStationsParameter.wFehlerNummer := Hubrahmen.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF
END_IF

IF ( Glastransport.bpFehler ) THEN
  Glastransport.bpGlaslaengenmessung := FALSE;
  BasisStationsParameter.wFehlerNummer := Glastransport.wpFehlerNr;
  steplAktion := STEP_900_E;
END_IF
END_ACTION