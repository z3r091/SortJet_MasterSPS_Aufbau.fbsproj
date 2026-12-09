(* METADATA
{
	"v3Meta": {
		"objectGuid": "7c564c62-7e33-4df6-ae16-b5233fa209cf"
	}
}
*)
ACTION Eingaenge
blQuelleWandLeer := BasisStationsParameter.pAuftrag[wWand].stAuftragsInformationen.cBIT_SRCSTATION_EMPTY;

(* Hinweis:
   - Optionale Komponenten (Messachse, Abschrankung) uebergibt die Station ohne Ausbaustufe nicht
   - __ISVALIDREF( x ) prueft, ob die Referenz zugewiesen ist (TRUE = Baustein uebergeben),
     ein Zugriff auf eine nicht zugewiesene Referenz fuehrt zur Exception der SPS
   - Die Ausbaustufe entscheidet, ob die Komponente an der Aktion beteiligt ist
*)
blMitMessachse := (     __ISVALIDREF( Messachse )
                    AND BasisStationsParameter.stMKs.stStationsAufbau.bMessachse );

blMitAbschrankung := (     __ISVALIDREF( Abschrankung )
                       AND BasisStationsParameter.stMKs.stStationsAufbau.bDurchlaufSperreZumNachfolger
                       AND NOT BasisStationsParameter.bRueckwaertsTransportieren[wWand] );
END_ACTION