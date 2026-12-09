(* METADATA
{
	"v3Meta": {
		"objectGuid": "b285ec17-ff7d-4018-ad28-1b315e3efc6c"
	}
}
*)
ACTION Fehlerbehandlung
(* Hinweis:
   - Aufruf vor dem CASE, solange die Glashoehenmessung angefordert ist
   - Bei Fehler: Komponente stoppen, Fehlernummer uebernehmen, STEP_900_E
   - Optionale Komponenten nur abfragen, wenn sie beteiligt sind und die Station sie uebergeben hat
     (blMitMessachse, blMitAnschlag, blMitHubrahmen mit __ISVALIDREF, siehe Eingaenge)
*)

// Ausnahmesituation
IF ( blMitMessachse ) THEN
  IF ( Messachse.bpFehler ) THEN
    Messachse.bpPositionierung := FALSE;
    Messachse.bpVermessen_Oberkante_1_Sensor := FALSE;
    Messachse.bpVermessen_OberUndUnterkante_2_Sensoren := FALSE;
    BasisStationsParameter.wFehlerNummer := Messachse.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF
END_IF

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
  Glastransport.bpVortransport := FALSE;
  BasisStationsParameter.wFehlerNummer := Glastransport.wpFehlerNr;
  steplAktion := STEP_900_E;
END_IF
END_ACTION