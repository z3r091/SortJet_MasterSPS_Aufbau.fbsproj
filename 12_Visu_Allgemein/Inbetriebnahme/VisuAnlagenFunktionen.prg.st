(* METADATA
{
	"v3Meta": {
		"objectGuid": "5464842b-3dac-428b-88ba-be13dde4600f"
	}
}
*)
PROGRAM VisuAnlagenFunktionen
VAR

  // WORD
  wlSeite                : WORD;   // 1 = Station 1, 2 = Station 2 (Visu Anlagen_Funktionen)
  wlWand                 : WORD;
  awlStation             : ARRAY[1..2] OF WORD;
  awlStationAlt          : ARRAY[1..2] OF WORD;

  // BOOL
  blVor                  : BOOL;
  blZurueck              : BOOL;
  blSollVor              : BOOL;
  blSollZurueck          : BOOL;
  ablWand                : ARRAY[1..2, cWAND_1..cANZAHL_WAENDE] OF BOOL;
  ablY                   : ARRAY[1..2] OF BOOL;
  ablXGueltig            : ARRAY[1..2] OF BOOL;
  ablYGueltig            : ARRAY[1..2] OF BOOL;

  // Zuletzt von hier geschriebene Handbits (nur diese werden wieder zurueckgesetzt)
  ablXVorAlt             : ARRAY[1..2, cWAND_1..cANZAHL_WAENDE] OF BOOL;
  ablXZurueckAlt         : ARRAY[1..2, cWAND_1..cANZAHL_WAENDE] OF BOOL;
  ablYVorAlt             : ARRAY[1..2] OF BOOL;
  ablYZurueckAlt         : ARRAY[1..2] OF BOOL;

  // Visu Sensoren
  blSensorGueltig        : BOOL;

END_VAR
VAR CONSTANT
  cFARBE_SENSOR_AN       : DWORD := 16#FFFFC531;
  cFARBE_SENSOR_AUS      : DWORD := 16#FFE4E7EB;
  cFARBE_UNGUELTIG       : DWORD := 16#FFCBD2D9;

END_VAR
// *************************************************************************************************
// VISU "Anlagen_Funktionen": Riemen / Rollen von zwei Stationen gleichzeitig fahren
// - Glastransport X je Wand (bgVISUGlastransportVor/Zurueck) und Glastransport Y (bgVISUGlastransportYVor/Zurueck)
// - Y nur bei Stationen mit Glastransport Y (stAntriebsparameter.stGlastransportY ist belegt)
// - Die Handbits werden nur bei Aenderung geschrieben, damit der Handbetrieb der Station parallel nutzbar bleibt
// - Bits, die von hier gesetzt wurden, werden beim Loslassen, beim Abwaehlen und beim Stationswechsel zurueckgesetzt
// *************************************************************************************************
awlStation[1] := iGewaehlteStation1;
awlStation[2] := iGewaehlteStation2;
ablY[1]       := bgStation1Y;
ablY[2]       := bgStation2Y;
FOR wlWand := cWAND_1 TO cANZAHL_WAENDE DO
  ablWand[1, wlWand] := SEL( wlWand = cWAND_1, bgStation1W2, bgStation1W1 );
  ablWand[2, wlWand] := SEL( wlWand = cWAND_1, bgStation2W2, bgStation2W1 );
END_FOR

FOR wlSeite := 1 TO 2 DO

  // -----------------------------------------------------------------------------------------------
  // Stationswechsel: alles zuruecksetzen, was fuer die bisherige Station gesetzt wurde
  // -----------------------------------------------------------------------------------------------
  IF awlStation[wlSeite] <> awlStationAlt[wlSeite] THEN
    FOR wlWand := cWAND_1 TO cANZAHL_WAENDE DO
      IF ablXVorAlt[wlSeite, wlWand] THEN
        bgVISUGlastransportVor[awlStationAlt[wlSeite], wlWand] := FALSE;
        ablXVorAlt[wlSeite, wlWand] := FALSE;
      END_IF
      IF ablXZurueckAlt[wlSeite, wlWand] THEN
        bgVISUGlastransportZurueck[awlStationAlt[wlSeite], wlWand] := FALSE;
        ablXZurueckAlt[wlSeite, wlWand] := FALSE;
      END_IF
    END_FOR
    IF ablYVorAlt[wlSeite] THEN
      bgVISUGlastransportYVor[awlStationAlt[wlSeite]] := FALSE;
      ablYVorAlt[wlSeite] := FALSE;
    END_IF
    IF ablYZurueckAlt[wlSeite] THEN
      bgVISUGlastransportYZurueck[awlStationAlt[wlSeite]] := FALSE;
      ablYZurueckAlt[wlSeite] := FALSE;
    END_IF
    awlStationAlt[wlSeite] := awlStation[wlSeite];
  END_IF

  // -----------------------------------------------------------------------------------------------
  // Gueltigkeit der Stationsnummer
  // -----------------------------------------------------------------------------------------------
  ablXGueltig[wlSeite] := ( awlStation[wlSeite] >= cERSTES_SHUTTLE ) AND ( awlStation[wlSeite] <= cLETZTE_STATION );
  ablYGueltig[wlSeite] := ( awlStation[wlSeite] >= cERSTE_STATION )  AND ( awlStation[wlSeite] <= cLETZTE_STATION );
  IF ablYGueltig[wlSeite] THEN
    ablYGueltig[wlSeite] := __ISVALIDREF( StationBasisParameter.starrStationBasisParameter[awlStation[wlSeite]].stAntriebsparameter.stGlastransportY );
  END_IF

  // -----------------------------------------------------------------------------------------------
  // Fahrrichtung (Station 2 optional vertauscht)
  // -----------------------------------------------------------------------------------------------
  IF ( wlSeite = 2 ) AND bgVisu2StationenDrehrichtungWechsel THEN
    blVor     := bgVisu2StationenZurueck;
    blZurueck := bgVisu2StationenVor;
  ELSE
    blVor     := bgVisu2StationenVor;
    blZurueck := bgVisu2StationenZurueck;
  END_IF

  // -----------------------------------------------------------------------------------------------
  // Glastransport X je Wand
  // -----------------------------------------------------------------------------------------------
  IF ablXGueltig[wlSeite] THEN
    FOR wlWand := cWAND_1 TO cANZAHL_WAENDE DO
      blSollVor     := ablWand[wlSeite, wlWand] AND blVor;
      blSollZurueck := ablWand[wlSeite, wlWand] AND blZurueck;
      IF blSollVor <> ablXVorAlt[wlSeite, wlWand] THEN
        bgVISUGlastransportVor[awlStation[wlSeite], wlWand] := blSollVor;
        ablXVorAlt[wlSeite, wlWand] := blSollVor;
      END_IF
      IF blSollZurueck <> ablXZurueckAlt[wlSeite, wlWand] THEN
        bgVISUGlastransportZurueck[awlStation[wlSeite], wlWand] := blSollZurueck;
        ablXZurueckAlt[wlSeite, wlWand] := blSollZurueck;
      END_IF
    END_FOR
  END_IF

  // -----------------------------------------------------------------------------------------------
  // Glastransport Y (z.B. Eckuebergabe)
  // -----------------------------------------------------------------------------------------------
  IF ablYGueltig[wlSeite] THEN
    blSollVor     := ablY[wlSeite] AND blVor;
    blSollZurueck := ablY[wlSeite] AND blZurueck;
    IF blSollVor <> ablYVorAlt[wlSeite] THEN
      bgVISUGlastransportYVor[awlStation[wlSeite]] := blSollVor;
      ablYVorAlt[wlSeite] := blSollVor;
    END_IF
    IF blSollZurueck <> ablYZurueckAlt[wlSeite] THEN
      bgVISUGlastransportYZurueck[awlStation[wlSeite]] := blSollZurueck;
      ablYZurueckAlt[wlSeite] := blSollZurueck;
    END_IF
  END_IF

END_FOR

// Sensoren der gewaehlten Stationen (abgStationsstatusVisu wird von allen Stationsbausteinen befuellt)
FOR wlSeite := 1 TO 2 DO
  blSensorGueltig := ( awlStation[wlSeite] >= 101 ) AND ( awlStation[wlSeite] <= cLETZTE_STATION );
  FOR wlWand := 1 TO 2 DO
    IF blSensorGueltig THEN
      adwgVisuAFSensorEinlauf[wlSeite, wlWand] := SEL( abgStationsstatusVisu[awlStation[wlSeite]].bSensorEinlauf[wlWand], cFARBE_SENSOR_AUS, cFARBE_SENSOR_AN );
      adwgVisuAFSensorAuslauf[wlSeite, wlWand] := SEL( abgStationsstatusVisu[awlStation[wlSeite]].bSensorAuslauf[wlWand], cFARBE_SENSOR_AUS, cFARBE_SENSOR_AN );
    ELSE
      adwgVisuAFSensorEinlauf[wlSeite, wlWand] := cFARBE_UNGUELTIG;
      adwgVisuAFSensorAuslauf[wlSeite, wlWand] := cFARBE_UNGUELTIG;
    END_IF
  END_FOR
END_FOR

// Y-Button in der Visu nur bei Stationen mit Glastransport Y
bgVisuStation1OhneY := NOT ablYGueltig[1];
bgVisuStation2OhneY := NOT ablYGueltig[2];
END_PROGRAM
