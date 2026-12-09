(* METADATA
{
	"v3Meta": {
		"objectGuid": "87d95e51-4be4-40a2-bc4d-d52509a64c03"
	}
}
*)
ACTION Handfunktionen
//==================================================================================================
// AKTION HANDFUNKTIONEN
//==================================================================================================
// Hinweis (Bitverteilung einheitlich fuer alle Stationen, 4 Seiten zu 7 Knoepfen):
// - Bit 1 / 2 = Glastransport X vor / zurueck
// - Bit 3 / 4 = Glastransport Y vor / zurueck
// - Bit 5 / 6 = Hubrahmen heben / senken
// - Bit 7 / 8 = Kippen waagerecht / senkrecht, Bit 10 = Kippen Referenz
IF ( blBetriebsartHand ) THEN

  // Glastransport X
  Glastransport_X.bpHandfahrenPlus  := (     ( dwlHandfunktionen.1 OR bgVISUGlastransportVor[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS, cWAND_1] )
                                         AND NOT ( dwlHandfunktionen.2 OR bgVISUGlastransportZurueck[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS, cWAND_1] ) );
  Glastransport_X.bpHandfahrenMinus := (     ( dwlHandfunktionen.2 OR bgVISUGlastransportZurueck[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS, cWAND_1] )
                                         AND NOT ( dwlHandfunktionen.1 OR bgVISUGlastransportVor[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS, cWAND_1] ) );

  // Glastransport Y
  Glastransport_Y.bpHandfahrenPlus  := (     ( dwlHandfunktionen.3 OR bgVISUGlastransportYVor[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS] )
                                         AND NOT ( dwlHandfunktionen.4 OR bgVISUGlastransportYZurueck[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS] ) );
  Glastransport_Y.bpHandfahrenMinus := (     ( dwlHandfunktionen.4 OR bgVISUGlastransportYZurueck[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS] )
                                         AND NOT ( dwlHandfunktionen.3 OR bgVISUGlastransportYVor[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS] ) );

  // Hubrahmen
  Hubrahmen.bpStartAusfahren := (     ( dwlHandfunktionen.5 OR bgVISUHubW1Auf[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS] )
                                  AND NOT ( dwlHandfunktionen.6 OR bgVISUHubW1Ab[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS] ) );
  Hubrahmen.bpStartEinfahren := (     ( dwlHandfunktionen.6 OR bgVISUHubW1Ab[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS] )
                                  AND NOT ( dwlHandfunktionen.5 OR bgVISUHubW1Auf[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS] ) );

  // Handfunktionen [Kippen]:
  //   - Positionieren auf Uebergabepositionen [Senkrecht 90 Grad / Waagerecht 0 Grad]
  //   - Referenzieren
  Kippen.bpReferenz := ((  dwlHandfunktionen.10
                          OR bgVISUKippenReferenz[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS] )
                         AND NOT (   dwlHandfunktionen.7
                                   OR dwlHandfunktionen.8
                                   OR bgVISUKippenUebergabePosition[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS]
                                   OR bgVISUKippenGrundstellung[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS] ));

  blStartePositionWaagerecht := (( dwlHandfunktionen.7
                                   OR bgVISUKippenGrundstellung[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS]
                                   OR bgVISUKippenW1Runter[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS])
                                  AND NOT (   dwlHandfunktionen.8
                                            OR dwlHandfunktionen.10
                                            OR bgVISUKippenW1Hoch[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS]
                                            OR bgVISUKippenUebergabePosition[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS]
                                            OR bgVISUKippenReferenz[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS]));

  blStartePositionSenkrecht :=  (( dwlHandfunktionen.8
                                   OR bgVISUKippenUebergabePosition[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS]
                                   OR bgVISUKippenW1Hoch[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS])
                                  AND NOT (   dwlHandfunktionen.7
                                            OR dwlHandfunktionen.10
                                            OR bgVISUKippenGrundstellung[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS]
                                            OR bgVISUKippenW1Runter[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS]
                                            OR bgVISUKippenReferenz[BasisStationsParameter.stMKs.stStationsNummern.NummerSPS]));

ELSE
  Glastransport_X.bpHandfahrenPlus  := FALSE;
  Glastransport_X.bpHandfahrenMinus := FALSE;
  Glastransport_Y.bpHandfahrenPlus  := FALSE;
  Glastransport_Y.bpHandfahrenMinus := FALSE;

END_IF

HandfunktionenStatus();
END_ACTION