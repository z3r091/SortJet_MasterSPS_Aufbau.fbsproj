(* METADATA
{
	"v3Meta": {
		"objectGuid": "d348a514-9560-46b8-982b-6ea9c8ff1739"
	}
}
*)
ACTION Fehlerbehandlung
(* Hinweis:
   - Aufruf vor dem CASE, solange das Anlegen angefordert ist
   - Bei Fehler: Komponente stoppen, Fehlernummer uebernehmen, STEP_900_E
   - Optionale Komponenten nur abfragen, wenn sie beteiligt sind und die Station sie uebergeben hat
     (blMitAnschlag, blMitHubrahmen, blMitMessachse mit __ISVALIDREF, siehe Eingaenge)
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

IF ( blMitMessachse ) THEN
  IF ( Messachse.bpFehler ) THEN
    Messachse.bpPositionierung := FALSE;
    BasisStationsParameter.wFehlerNummer := Messachse.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF
END_IF
END_ACTION