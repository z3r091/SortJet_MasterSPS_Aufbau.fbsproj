(* METADATA
{
	"v3Meta": {
		"objectGuid": "c7484e4e-f4e8-4ab1-82ae-e05b0f22b4ef"
	}
}
*)
ACTION Fehlerbehandlung
(* Hinweis:
   - Aufruf vor dem CASE, solange die Messkopplung angefordert ist
   - Bei Fehler: Komponente stoppen, Fehlernummer uebernehmen, STEP_900_E
*)

// Ausnahmesituation
IF ( Glastransport.bpFehler ) THEN
  Glastransport.bpMesskopplung := FALSE;
  BasisStationsParameter.wFehlerNummer :=  Glastransport.wpFehlerNr;
  steplAktion := STEP_900_E;
END_IF

(* Fehlerbehandlung:
   - Kippen und Hub (und Motorschutz Geblaese der Station) ueber die Methode M_FehlerKomponenten im Basis-FB
   - Die uebrigen Komponenten (Roellchenleiste, Wandverstellung) folgen darunter direkt in der Aktion
*)
M_FehlerKomponenten( pKippen := ADR( Kippen ),
                     pHub    := ADR( Hub ) );

IF ( Roellchenleiste.bpFehler ) THEN
  Roellchenleiste.bpStartPneumatik := FALSE;
  BasisStationsParameter.awFehlerInformationen[1] := cZYLINDER_ROELLCHENLEISTE;
  BasisStationsParameter.wFehlerNummer := Roellchenleiste.wpFehlerNr;
  steplAktion := STEP_900_E;
END_IF

IF ( Wandverstellung.bpFehler ) THEN
  Wandverstellung.bpStartPneumatik := FALSE;
  BasisStationsParameter.awFehlerInformationen[1] := cZYLINDER_WANDVERSTELLUNG;
  BasisStationsParameter.wFehlerNummer := Wandverstellung.wpFehlerNr;
  steplAktion := STEP_900_E;
END_IF
END_ACTION