(* METADATA
{
	"v3Meta": {
		"objectGuid": "eb629b4f-07e9-4dde-8e3b-0257b9f92739"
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

blAnschlagFehler       := FALSE;
blAnschlagAusgefahren  := TRUE;
blAnschlagFertig       := TRUE;
blHubrahmenFehler      := FALSE;
blHubrahmenEingefahren := TRUE;
blMessachseFertig      := TRUE;

IF ( blMitAnschlag ) THEN
  blAnschlagFehler      := Anschlag.bpFehler;
  blAnschlagAusgefahren := ( Anschlag.epStatusZylinder = eZylinderAusgefahren ) OR NOT bpAnschlagAutomatischFahren;
  blAnschlagFertig      := Anschlag.bpDone;
END_IF

IF ( blMitHubrahmen ) THEN
  blHubrahmenFehler      := Hubrahmen.bpFehler;
  blHubrahmenEingefahren := ( Hubrahmen.epStatusZylinder = eZylinderEingefahren );
END_IF

IF ( blMitMessachse
     AND BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bScheibenVermessen )
THEN
  blMessachseFertig := Messachse.bpDone;
END_IF

// Scheibe liegt an: Einlaufsensor belegt, auf der Gegenseite frei (mit Vorab-Sensor, wenn die Station damit misst)
IF ( BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bScheibenmessungSensorVorabAuslauf ) THEN
  blSensorAuslaufBelegt := Glastransport.bpSensorAuslaufVorAb;
ELSE
  blSensorAuslaufBelegt := Glastransport.bpSensorAuslauf;
END_IF
blSensorAnlegeseite := Glastransport.bpSensorEinlauf AND NOT blSensorAuslaufBelegt;

blModellscheibe := ( BasisStationsParameter.wGlastyp[cWAND_1] = eScheibe_Modell );
END_ACTION