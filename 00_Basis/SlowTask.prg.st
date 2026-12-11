(* METADATA
{
	"v3Meta": {
		"objectGuid": "14e1f1f9-a11c-4000-82c5-ba9f94dc3c1b"
	}
}
*)
PROGRAM SlowTask
VAR

  // EtherCAT Reset
  bpSlave                    : POINTER TO ETCSlave;

  // BOOL
  blECatOK                   : BOOL;
  blRestartEtherCatMMI       : BOOL;

  // STEPS
  steplEtherCat_Restart      : Steps_TE;

  // TIMER
  tonlWaitInit               : TON;
  tonl_Step                  : TON;
  tonlEtherCat_Start_TimeOut : TON;

  // TRIGGER
  rtrigECatOK                : R_TRIG;

  // VISU ein/aus
  tonlVisuSchalterAutoAus    : TON;
END_VAR

(* Hinweis:
   - Visu-Aufbereitung (Texte, Farben, Tabellen) nur, wenn jemand zuschaut:
     ueber den Schalter 'Visu-Daten aktiv' in den Visus (faellt nach 60 min automatisch ab)
   - bgVisuClientVerbunden ist fuer eine automatische Client-Erkennung vorgesehen (noch offen: passende
     VisuElems-Schnittstelle fuer die Client-Abfrage in dieser CODESYS-Version), bis dahin immer FALSE
   - Ausgewertet in AntriebeVerfahren, VisuInbetriebnahme_PRG, Interface_SLC.Visu, VisuUebersicht_PRG
     und den Schnittstellen (Glaston, Einlauflinie); VisuHand_PRG laeuft immer (setzt Visu-Schalter zurueck)
*)
tonlVisuSchalterAutoAus( IN := VISU_VARS.bgVisuSchalter, PT := T#60M );
IF tonlVisuSchalterAutoAus.Q THEN
  VISU_VARS.bgVisuSchalter := FALSE;
END_IF

VISU_VARS.bgVisuAktiv := VISU_VARS.bgVisuClientVerbunden OR VISU_VARS.bgVisuSchalter;

// Visu WatchIO: Status des gewaehlten Bits (Setzen / Zuruecksetzen in VisuInbetriebnahme_PRG)
IF VISU_VARS.bgVisuAktiv THEN
  bgVISUWatchIOAktiv := GetBitStatus(wgVISUWatchIONr);
END_IF

// Inbetriebnahme-Visus: Status, Auftraege, Schrittketten-Logger, Scheiben-Quittierung, WatchIO / Fehler
VisuInbetriebnahme_PRG();

StationBasisZuweisungen.M_AufrufeZuweisungen();
EtherCAT_Restart();
END_PROGRAM