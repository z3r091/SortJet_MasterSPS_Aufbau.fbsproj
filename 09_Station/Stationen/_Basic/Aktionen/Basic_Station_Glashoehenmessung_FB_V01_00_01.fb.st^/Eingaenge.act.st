(* METADATA
{
	"v3Meta": {
		"objectGuid": "6d72ab9c-fbf1-46a0-96e4-1057edc0413b"
	}
}
*)
ACTION Eingaenge
(* Hinweis:
   - Optionale Komponenten (Messachse, Anschlag, Hubrahmen) uebergibt die Station ohne Ausbaustufe nicht
   - __ISVALIDREF( x ) prueft, ob die Referenz zugewiesen ist (TRUE = Baustein uebergeben),
     ein Zugriff auf eine nicht zugewiesene Referenz fuehrt zur Exception der SPS
   - Die Ausbaustufe entscheidet, ob die Komponente an der Aktion beteiligt ist
*)
blMitMessachse := (     __ISVALIDREF( Messachse )
                    AND BasisStationsParameter.stMKs.stStationsAufbau.bMessachse );

blMitAnschlag := (     __ISVALIDREF( Anschlag )
                   AND BasisStationsParameter.stMKs.stStationsAufbau.bAnschlag );

blMitHubrahmen := (     __ISVALIDREF( Hubrahmen )
                    AND BasisStationsParameter.stMKs.stStationsAufbau.bHubrahmen );

blAnschlagFehler  := FALSE;
blHubrahmenFehler := FALSE;
blHoeheMessbar    := FALSE;

IF ( blMitAnschlag ) THEN
  blAnschlagFehler := Anschlag.bpFehler;
END_IF

IF ( blMitHubrahmen ) THEN
  blHubrahmenFehler := Hubrahmen.bpFehler;
END_IF

IF ( blMitMessachse ) THEN
  blHoeheMessbar := ( Messachse.Antrieb.rpMaxPosition >= ( BasisStationsParameter.pAuftrag[cWAND_1].rAuftragsHoehe + Messachse.ppParameterBaustein.rKorrekturOffset ) );
END_IF
END_ACTION