(* METADATA
{
	"v3Meta": {
		"objectGuid": "919ef3fc-1e72-4bf6-a958-dee04e73a6f6"
	}
}
*)
// Changelog des SortJet-Masterstands. Das Programm wird nicht aufgerufen und enthaelt keine Logik.
PROGRAM Changelog_Master
VAR
END_VAR
(*
##################################################################################################################################
#                                              CHANGELOG SORTJET MASTER-SPS                                                     #
##################################################################################################################################

- 2026-12-11 - V1.0.0.3: Tobias Brekerbohm (Laufzeitoptimierung)
  - Visu-Aufbereitung nur noch bei aktiver Visu: neuer Schalter 'Visu-Daten aktiv' in allen Visus mit SPS-Daten
    (VISU_VARS.bgVisuSchalter, faellt nach 60 min automatisch ab, Auswertung in SlowTask -> VISU_VARS.bgVisuAktiv).
    Ohne aktive Visu laufen A_VisuDaten, die Anzeigeteile von VisuInbetriebnahme_PRG und Interface_SLC.Visu,
    VisuUebersicht_PRG und die ID-Texte der Schnittstellen (Glaston, Einlauflinie) nicht. VisuHand_PRG laeuft weiter,
    weil es die Visu-Schalter zuruecksetzt, sobald eine Station gesperrt ist.
    VISU_VARS.bgVisuClientVerbunden ist fuer eine automatische Client-Erkennung vorgesehen (noch offen), bis dahin FALSE.
  - Neu: StringBuilder_FB (08_POUs/Basis Funktionsbausteine) als Ersatz fuer CONCAT-Ketten (schreibt direkt in den Zielstring,
    Zahlen ohne *_TO_STRING). Umgestellt: A_VisuDaten, VisuAv_Zahl, VisuInbetriebnahme_PRG, Interface_SLC.Visu,
    VisuUebersicht_PRG, VisuUeb_MmText, VisuUeb_Achse, VisuUeb_Station, Auswertung der Schnittstellen Glaston und Einlauflinie.
  - A_VisuDaten: NC-Fehlerliste wird nur noch neu aufgebaut, wenn ein Eintrag dazugekommen ist.
  - Visus: Feste Beschriftungen stehen jetzt direkt in der Visu statt ueber %s und String-Variablen (sL_*, sLbl*, asLbl,
    asOverrideStufe, sgVisuAF* ...); die nicht mehr benutzten Variablen sind entfernt.
  - Neu: VisuTaster_FB und Programm VisuTaster (Aufruf in Main): Visu-Taster werden in der MainTask erfasst und mit
    Abholen() ausgewertet, damit in der SlowTask kein kurzer Klick verloren geht. Betrifft die Taster in VisuInbetriebnahme_PRG,
    die Reset-Taster in VisuHand_PRG (VisuHand_Reset_FB: neuer Eingang bKlick statt eigener Flanke) und VisuUebersicht_PRG.
  - Main: Aktion Visu entfernt. VisuAnlagenFunktionen direkt in Main (Tipp-Taster), WatchIO-Status und VisuInbetriebnahme_PRG
    in der SlowTask. Entfernt: WatchIO-Umschalten ueber bgVISUSetWatchIO und die Durchmesserberechnung (bgBerechnen, biDurchmesser*,
    biWeg* ) - in keiner Visu und nirgends sonst verwendet.
  - Rexroth_ctrlX_Drive_Eckelmann_MC V01_02_03 (Nachtrag, reine Laufzeitoptimierung): unbelegte Instanzen setzen Defaults nur einmal,
    l_fb_CoeS277Lesen im Ruhezustand nicht mehr jeden Zyklus, DiagnoseAuswertung nur bei geaenderter Fehlernummer,
    Dummy-Achse 65 fuehrt Defaults nur noch einmal aus.
  - Antriebe: Es werden nur noch belegte Achs-Instanzen aufgerufen (Liste, ca. alle 500 Zyklen neu ermittelt) plus Dummy-Achse 65.

- 2026-12-10 - V1.0.0.2: Tobias Brekerbohm
  - Rexroth_ctrlX_Drive_Eckelmann_MC V01_02_02 -> V01_02_03:
    - BETRIEBSART_Messung: Die Flanken der Messtaster (bFalling Sensor 1, bRising Sensor 2) werden jetzt am Anfang der Aktion ausgewertet,
      in STEP_325_E und STEP_350_E. Vorher ging eine Flanke verloren, wenn sie beim Anfahren oder nach einer Parameteraenderung
      (Ruecksprung 350 -> 325) in Schritt 325 kam.
    - BETRIEBSART_Messung STEP_350_E: Ist der Einlaufsensor (Messung_1) frei, ohne dass Messtaster 1 erkannt wurde (nur ohne Drehrichtungsumkehr),
      gibt es jetzt den Fehler cSensorZustandFehlerhaftBeiMessung (106) und STEP_900_E. Vorher fuhr der Antrieb endlos weiter.
    - TimerTrigger: Die Laufvariable der Flankenerkennung ist jetzt vom Typ eSensoren (elFlankenerkennung) statt WORD.
  - Antriebsspezifische Datentypen von 01_Data types nach 06_Antriebe/Bosch Rexroth/Datentypen verschoben, damit 06_Antriebe
    als Ganzes exportiert werden kann: AntriebsBetriebsart_EN, Endschalterquelle_EN, Restwegmode_SEW_EN, AntriebsInformationen, Antrieb_Optionen_ST.
  - Neue GVL 06_Antriebe/_GVL/AntriebeSimulation: rgSimScheibenlaenge und abgSimSensorenExtern aus Global_Vars dorthin verschoben.
  - Konstanten "IO am Umrichter" (alle cXG31_x und cXG37_x) aus Konstanten nach 06_Antriebe/_GVL/AllgemeineAntriebsKonstanten verschoben.
  - Visu Safety neu gestaltet (800x400): Sammel-Statusleiste mit Klartext der Stoerursache (blinkt rot bei Stoerung),
    Kacheln fuer Not-Halt, EDM, FSoE/Operator Acknowledge und Not-Halt-Freigabe SPS mit Lampe, Klartext und Button
    (Quittier-Buttons blinken, solange eine Quittierung erforderlich ist), Kacheln fuer bis zu 4 Sicherheitskreise,
    Zeilen fuer bis zu 4 Tueren mit Zustand, Zuhaltung und Button.
  - Neu: GVL VISU_SAFETY und Structs VisuSafety_Kachel_ST, VisuSafety_SK_ST, VisuSafety_Tuer_ST in 12_Visu_Allgemein/Sicherheitstechnik.
  - Interface_SLC: neue Aktion Visu (Datenaufbereitung fuer die Visu).
  - Tuerschalter_FB: neuer Eingang bpVisuZuhaltungUmschalten. Die steigende Flanke schaltet die Zuhaltung um
    (gleiche Logik wie vorher per ST-Code direkt in der Visu, die FB-Ausgaenge werden nicht mehr von aussen beschrieben).
  - Tuerschalter_FB: Zuhaltung wurde bei jedem Download / Reset / EtherCAT-Neustart geloest ("Tuer ohne Anforderung
    geoeffnet" reagierte auf den Wegfall von bgEtherCatOK und auf den ersten Zyklus). Jetzt nur noch auswerten, wenn
    EtherCAT seit 3 s stabil laeuft und die Tuer 1 s offen bleibt.
  - Visu Anlagen_Funktionen (zwei Stationen gleichzeitig fahren): neues Programm VisuAnlagenFunktionen statt Code in Main.Visu.
    - Neu: Glastransport Y (z.B. Eckuebergabe) je Station mitfahren (Button Y-Riemen, nur bei Stationen mit stGlastransportY sichtbar).
    - Stationsnummer wird auf gueltigen Bereich geprueft (vorher Array-Zugriff ausserhalb des Bereichs moeglich).
    - Handbits werden nur bei Aenderung geschrieben und beim Loslassen, Abwaehlen und Stationswechsel zurueckgesetzt.
      Vorher blieben Bits haengen (Riemen lief weiter) und der Handbetrieb der gewaehlten Station war blockiert.
    - Visu neu gestaltet (800x300): Stationskarten mit Wand 1 / Wand 2 / Y-Riemen, Fahren-Buttons in der Mitte.
    - Sensoren je Station und Wand aus abgStationsstatusVisu (generisch). Die alten Variablen bgVISU_EINLAUFSENSOR_STATION_x /
      bgVISU_AUSLAUFSENSOR_STATION_x wurden nie gesetzt und sind entfallen.
  - Ordner 12_Visu_Uebersicht umbenannt in 12_Visu_Allgemein. Neu: Unterordner Inbetriebnahme mit VISU_IB, VisuInbetriebnahme_PRG,
    VisuAnlagenFunktionen, Hilfsfunktionen VisuIB_NrGueltig / VisuIB_AuftragZelle und Structs VisuIB_* (Aufruf aus Main.Visu).
  - Inbetriebnahme-Visus neu gestaltet und generisch (Nummern / Anzahl aus den Konstanten):
    - Status: Systemcheck je Station / Shuttle als Tabelle mit Klartext und Farbe, Zusammenfassung in der Kopfleiste.
    - Auftraege_Stationen (neu, aus Regency): Auftraege von Stationen, Shuttles, Transfershuttles im Klartext
      (Job_Stationen / Job_Shuttle; in Regency zeigte die Visu auf nicht vorhandene Programme Steuerung_* ).
    - Scheiben_Quittierung (neu, aus Regency): Button "Quittierung senden" (fehlte), Auftragstyp im Klartext
      (0 = Quelle ist Station, 1 = Quelle ist Shuttle), Plausibilitaetspruefung. Button "AKTIVIEREN" entfernt.
    - Schrittketten_Logger: Verlauf (32 Schritte je Schrittkette) als Tabelle, neuester Schritt oben. Eine Spalte wird nur
      neu aufgebaut, wenn in dieser Schrittkette ein neuer Schritt dazukommt.
      Schrittketten_Logger: Zaehler awAnzahlEintraege je Schrittkette, im ersten Zyklus wird der aktuelle Schritt einmal eingetragen.
      Die Visu zeigt nur belegte Zeilen (vorher erschienen leere Plaetze als STEP_0_E).
    - WatchIO: getrennt Setzen / Zuruecksetzen. "Fehler ausloesen" war nicht programmiert: jetzt SpsError mit Fehlergruppe
      (Klartext), Fehlernummer, Station, Automatikkreis und Zusatzdaten awgFehlerDaten[0..25].
    - Ablauftests: eine Seite statt Scrollen. Automatikkreise bis cLETZTER_AUTOMATIKKREIS als Kacheln (Auswahl per Antippen,
      Systemcheck / Automatik / Stop fuer den gewaehlten AK, STOP alle AK mit Bitmaske ueber alle AK).
      Stations- und Shuttlenummer als Eingabe statt fester Buttons, Plausibilitaetspruefung vor dem Senden
      (z. B. Quelle = Ziel, Wand 0, unbekannte Station, Glasdaten 0). Buttons "Start / Ende aufgekippt" entfernt.
      Behoben: Shuttle-Buttons 102-106 / 152-157 schrieben auf bgShuttleAuswahl_101 / _151, "Station belegt" und STOP
      zeigten auf nicht vorhandene Programme (Steuerung_Stationen, ResetMaschine).
  - Fehlerkategorien_EN und Auftraege_Station_Visu_EN: Attribut to_string (Klartext in der Visu), Werte unveraendert.
  - Listen in Status, Auftraege_Stationen und Schrittketten_Logger als Einzelzeilen statt Tabellenelement (Tabellen wurden nicht
    dargestellt). Zeilen ueber cLETZTE_... werden ausgeblendet, Hoechstzahl VISU_IB.cMAX_STATIONEN (30), cMAX_SHUTTLES (10), cMAX_TS (10).
    Ablauftests zeigt statt der Positionstabellen die aktuelle Position des gewaehlten Shuttles.
  - MK_Shuttle_102: rlLaengeMaxGlas 0.0 -> 2000.0 (maximal zulaessige Glaslaenge [mm], wie bei Dreisbusch), Kommentare buendig.
  - MK_Shuttle_101: rlLaengeMaxGlas 0.0 -> 2800.0 (maximal zulaessige Glaslaenge [mm] = Shuttlelaenge rLaengeStation).

- 2026-12-09 - V1.0.0.1: Daniel Vogelsang
  - Basisschrittketten und Stationsbausteine mit Versionsnummer im Namen versehen (V01_00_00 / V01_00_01), jeweils mit A_Changelog.
  - Rexroth_ctrlX_Drive_Eckelmann_MC V01_02_02, Nachtrag: Die Simulation wird ueber das Compiler-Define SIMULATION aktiviert,
    dazu kommen abgSimSensorenExtern und die Referenz der Riemenantriebe in der Simulation.

- 2026-11-24 - V1.0.0.0:
  - Erste Freigabe SortJet-Master.

*)
;
END_PROGRAM