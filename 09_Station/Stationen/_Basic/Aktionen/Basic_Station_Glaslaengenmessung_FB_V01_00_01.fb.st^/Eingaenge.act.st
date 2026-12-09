(* METADATA
{
	"v3Meta": {
		"objectGuid": "058804c8-cade-4927-9dbd-1b7d07a42562"
	}
}
*)
ACTION Eingaenge
(* Hinweis:
   - Optionale Komponenten (Anschlag, Hubrahmen) uebergibt die Station ohne Ausbaustufe nicht
   - __ISVALIDREF( x ) prueft, ob die Referenz zugewiesen ist (TRUE = Baustein uebergeben),
     ein Zugriff auf eine nicht zugewiesene Referenz fuehrt zur Exception der SPS
   - Die Ausbaustufe entscheidet, ob die Komponente an der Aktion beteiligt ist
*)
blMitAnschlag := (     __ISVALIDREF( Anschlag )
                   AND BasisStationsParameter.stMKs.stStationsAufbau.bAnschlag );

blMitHubrahmen := (     __ISVALIDREF( Hubrahmen )
                    AND BasisStationsParameter.stMKs.stStationsAufbau.bHubrahmen );

blAnschlagFehler  := FALSE;
blAnschlagFertig  := TRUE;
blHubrahmenFehler := FALSE;
blHubrahmenFertig := TRUE;

IF ( blMitAnschlag ) THEN
  blAnschlagFehler := Anschlag.bpFehler;
  blAnschlagFertig := Anschlag.bpDone;
END_IF

IF ( blMitHubrahmen ) THEN
  blHubrahmenFehler := Hubrahmen.bpFehler;
  blHubrahmenFertig := Hubrahmen.bpDone;
END_IF

IF ( BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bScheibenmessungSensorVorabAuslauf ) THEN
  blSensorAuslaufLampe := Glastransport.bpSensorAuslaufVorAb;
ELSE
  blSensorAuslaufLampe := Glastransport.bpSensorAuslauf;
END_IF

blModellscheibe := ( BasisStationsParameter.wGlastyp[cWAND_1] = eScheibe_Modell );
END_ACTION