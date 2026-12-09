(* METADATA
{
	"v3Meta": {
		"objectGuid": "c2fe002e-0b22-485e-9bdf-0824de2250ed"
	}
}
*)
ACTION Fehlerbehandlung
(* Hinweis:
   - Aufruf vor dem CASE, solange der Austransport angefordert ist
   - Bei Fehler: Komponente stoppen, Fehlernummer uebernehmen, STEP_900_E
*)

// Ausnahmesituation
IF ( Glastransport.bpFehler ) THEN
  Glastransport.bpAustransport             := FALSE;
  Glastransport.bpAustransportRueckwaertig := FALSE;
  Glastransport.bpVortransport             := FALSE;
  Glastransport.bpVortransportRueckwaertig := FALSE;
  Glastransport.bpReferenz                 := FALSE;
  bpDrosselklappeOeffnen                   := FALSE;
  BasisStationsParameter.wFehlerNummer := Glastransport.wpFehlerNr;
  steplAktion := STEP_900_E;
END_IF

(* Fehlerbehandlung:
   - Kippen, Hub und Geblaese (Baustein und Motorschutz der Station) ueber die Methode M_FehlerKomponenten im Basis-FB
   - Die uebrigen Komponenten (Messachse, Abschrankung) folgen darunter direkt in der Aktion
*)
M_FehlerKomponenten( pKippen   := ADR( Kippen ),
                     pHub      := ADR( Hub ),
                     pGeblaese := ADR( Geblaese ) );

(* Hinweis:
   - Optionale Komponenten nur abfragen, wenn sie beteiligt sind und die Station sie uebergeben hat
     (blMitMessachse, blMitAbschrankung mit __ISVALIDREF, siehe Eingaenge)
*)
IF ( blMitMessachse ) THEN
  IF ( Messachse.bpFehler ) THEN
    Messachse.bpPositionierung := FALSE;
    BasisStationsParameter.wFehlerNummer := Messachse.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF
END_IF

IF ( blMitAbschrankung ) THEN
  IF ( Abschrankung.bpFehler ) THEN
    Abschrankung.bpStartEinfahren := FALSE;
    Abschrankung.bpStartAusfahren := FALSE;
    BasisStationsParameter.awFehlerInformationen[1] := cZYLINDER_ABSCHRANKUNG;
    BasisStationsParameter.wFehlerNummer := Abschrankung.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF
END_IF
END_ACTION