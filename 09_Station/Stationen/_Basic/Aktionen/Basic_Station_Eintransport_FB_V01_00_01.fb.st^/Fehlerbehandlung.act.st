(* METADATA
{
	"v3Meta": {
		"objectGuid": "b7cbc691-9511-4844-a676-37747d20f92c"
	}
}
*)
ACTION Fehlerbehandlung
(* Hinweis:
   - Aufruf vor dem CASE, solange der Eintransport angefordert ist
   - Bei Fehler: Komponente stoppen, Fehlernummer uebernehmen, STEP_900_E
*)

// Ausnahmesituation
IF ( Glastransport.bpFehler ) THEN
  Glastransport.bpEintransport             := FALSE;
  Glastransport.bpEintransportRueckwaertig := FALSE;
  Glastransport.bpVortransport             := FALSE;
  Glastransport.bpVortransportRueckwaertig := FALSE;
  bpDrosselklappeOeffnen                   := FALSE;
  BasisStationsParameter.wFehlerNummer := Glastransport.wpFehlerNr;
  steplAktion := STEP_900_E;
END_IF

(* Fehlerbehandlung:
   - Kippen, Hub und Geblaese (Baustein und Motorschutz der Station) ueber die Methode M_FehlerKomponenten im Basis-FB
   - Die uebrigen Komponenten (Zylinder, Messachse ...) folgen darunter direkt in der Aktion
*)
M_FehlerKomponenten( pKippen   := ADR( Kippen ),
                     pHub      := ADR( Hub ),
                     pGeblaese := ADR( Geblaese ) );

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

(* Hinweis:
   - Optionale Komponenten nur abfragen, wenn sie beteiligt sind und die Station sie uebergeben hat
     (blMitMessachse, blMitDickenverstellung, blMitAbschrankung mit __ISVALIDREF, siehe Eingaenge)
*)
IF ( blMitMessachse ) THEN
  IF ( Messachse.bpFehler ) THEN
    Messachse.bpPositionierung := FALSE;
    BasisStationsParameter.wFehlerNummer := Messachse.wpFehlerNr;
    steplAktion := STEP_900_E;
  END_IF
END_IF

IF ( blMitDickenverstellung ) THEN
  IF ( Dickenverstellung.bpFehler ) THEN
    Dickenverstellung.bpStartPneumatik := FALSE;
    BasisStationsParameter.awFehlerInformationen[1] := cZYLINDER_DICKENVERSTELLUNG;
    BasisStationsParameter.wFehlerNummer := Dickenverstellung.wpFehlerNr;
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