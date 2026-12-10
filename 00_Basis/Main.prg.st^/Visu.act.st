(* METADATA
{
	"v3Meta": {
		"objectGuid": "1fc5ffc2-022f-40cb-89a8-869cde770942"
	}
}
*)
ACTION Visu
bgVISUWatchIOAktiv := GetBitStatus(wgVISUWatchIONr);
rtlChangeWatchIOStatus( CLK := bgVISUSetWatchIO );
IF rtlChangeWatchIOStatus.Q THEN
  WatchIo( NOT bgVISUWatchIOAktiv, wgVISUWatchIONr );
END_IF

// Visu Anlagen_Funktionen: zwei Stationen gleichzeitig fahren (X je Wand und Y)
VisuAnlagenFunktionen();

// Inbetriebnahme-Visus: Status, Auftraege, Schrittketten-Logger, Scheiben-Quittierung, WatchIO / Fehler
VisuInbetriebnahme_PRG();

IF bgBerechnen THEN
  biDurchmesserSoll := ((biDurchmesserIst/biWegSoll )*biWegIst);
END_IF
END_ACTION