(* METADATA
{
	"v3Meta": {
		"objectGuid": "2eff54b5-5e0a-4b9e-8cee-fe9a62cd86bb"
	}
}
*)
METHOD M_FehlerKomponenten
VAR_INPUT
  (* Hinweis:
     - Nur die Komponenten uebergeben (ADR), die die Aktion benutzt, nicht uebergebene werden nicht geprueft
     - Pointer statt Referenz: Referenz-Eingaenge muessen beim Methodenaufruf immer belegt werden
  *)
  pKippen   : POINTER TO Kippen_FB_V01_00_00 := 0;
  pHub      : POINTER TO Hub_FB_V01_00_00 := 0;
  pGeblaese : POINTER TO Geblaese_Schuetz_FB_V01_00_00 := 0;
END_VAR
//-------------------------------------------------------------------------------------------------
// FEHLERBEHANDLUNG: GEMEINSAME KOMPONENTEN
//-------------------------------------------------------------------------------------------------
(* Hinweis:
   - Aufruf in der abgeleiteten Aktion vor dem CASE, solange die Aktion angefordert ist
   - Kippen, Hub und Geblaese; Geblaese-Motorschutz der Station ueber bpGeblaeseFehler immer
*)
IF ( pKippen <> 0 ) THEN
  IF ( pKippen^.bpFehler ) THEN
    M_KippenStoppen( Kippen := pKippen^ );
    BasisStationsParameter.wFehlerNummer := pKippen^.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF
END_IF

IF ( pHub <> 0 ) THEN
  IF ( pHub^.bpFehler ) THEN
    M_HubStoppen( Hub := pHub^ );
    BasisStationsParameter.wFehlerNummer := pHub^.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF
END_IF

IF ( bpGeblaeseFehler ) THEN
  BasisStationsParameter.wFehlerNummer := cMELDUNG_ANTRIEB_GEBLAESE;
  steplAktion := STEP_900_E;
END_IF

IF ( pGeblaese <> 0 ) THEN
  IF ( pGeblaese^.bpFehler ) THEN
    BasisStationsParameter.wFehlerNummer := cMELDUNG_ANTRIEB_GEBLAESE;
    steplAktion := STEP_900_E;
  END_IF
END_IF
END_METHOD