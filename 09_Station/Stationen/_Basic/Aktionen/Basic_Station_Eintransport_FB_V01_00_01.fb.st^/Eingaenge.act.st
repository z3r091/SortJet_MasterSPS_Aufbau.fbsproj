(* METADATA
{
	"v3Meta": {
		"objectGuid": "aa55f603-3a1a-4596-9b50-0c653ebd7a1f"
	}
}
*)
ACTION Eingaenge
(* Hinweis:
   - Optionale Komponenten (Messachse, Dickenverstellung, Abschrankung) uebergibt die Station ohne Ausbaustufe nicht
   - __ISVALIDREF( x ) prueft, ob die Referenz zugewiesen ist (TRUE = Baustein uebergeben),
     ein Zugriff auf eine nicht zugewiesene Referenz fuehrt zur Exception der SPS
   - Die Ausbaustufe entscheidet, ob die Komponente an der Aktion beteiligt ist
*)
blMitMessachse := (     __ISVALIDREF( Messachse )
                    AND BasisStationsParameter.stMKs.stStationsAufbau.bMessachse );

blMitDickenverstellung := (     __ISVALIDREF( Dickenverstellung )
                            AND BasisStationsParameter.stMKs.stStationsAufbau.bTransportVerstellung[wWand] );

blMitAbschrankung := (     __ISVALIDREF( Abschrankung )
                       AND BasisStationsParameter.stMKs.stStationsAufbau.bDurchlaufSperreZumNachfolger
                       AND BasisStationsParameter.bRueckwaertsTransportieren[wWand] );

blLangsamKippenNachEintransport := (     (    ( BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eKippen_SollPosition_NachEintransport = eKippen_Position_90Grad )
                                           OR ( BasisStationsParameter.pAuftrag[wWand].stAuftragsOptionen.eKippen_SollPosition_NachEintransport = eKippen_Position_84Grad ) )
                                     AND (    ( BasisStationsParameter.pAuftrag[wWand].rAuftragsDicke < cGLASDICKE_LANGSAM_KIPPEN )
                                           OR ( BasisStationsParameter.pAuftrag[wWand].rAuftragsHoehe > cGLASHOEHE_LANGSAM_KIPPEN ) ) );
END_ACTION