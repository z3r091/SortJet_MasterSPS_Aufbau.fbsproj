(* METADATA
{
	"v3Meta": {
		"objectGuid": "e4109364-d7d8-4830-aec7-06a32fc0e4fa"
	}
}
*)
ACTION HandfunktionenStatus
// Aktive Handfunktionen mit der Bitbelegung des MMI-Befehls zurueckmelden (siehe Aktion Handfunktionen).
IF    NOT BasisStationsParameter.stMKs.bDeaktivieren
      AND blBetriebsartHand
THEN
  dwpHandfunktionenReturn.1  := Glastransport_X.bpHandfahrenPlus;
  dwpHandfunktionenReturn.2  := Glastransport_X.bpHandfahrenMinus;
  dwpHandfunktionenReturn.3  := Glastransport_Y.bpHandfahrenPlus;
  dwpHandfunktionenReturn.4  := Glastransport_Y.bpHandfahrenMinus;
  dwpHandfunktionenReturn.5  := Hubrahmen.bpStartAusfahren;
  dwpHandfunktionenReturn.6  := Hubrahmen.bpStartEinfahren;
  dwpHandfunktionenReturn.7  := blStartePositionWaagerecht;
  dwpHandfunktionenReturn.8  := blStartePositionSenkrecht;
  dwpHandfunktionenReturn.10 := Kippen.bpReferenz;
ELSE
  dwpHandfunktionenReturn := 0;
END_IF

IF ( dwpHandfunktionenReturn <> dwlHandfunktionenZuletztGesendet ) THEN
  wSps2MmiStationsNummer        := BasisStationsParameter.stMKs.stStationsNummern.NummerIntern;
  dwSps2MmiHandfunktionenStatus := dwpHandfunktionenReturn;
  MsgToMmi( auftragsnr_w := SB0_SPS_HANDFUNKTION_STATUS );

  dwlHandfunktionenZuletztGesendet := dwpHandfunktionenReturn;
END_IF
END_ACTION