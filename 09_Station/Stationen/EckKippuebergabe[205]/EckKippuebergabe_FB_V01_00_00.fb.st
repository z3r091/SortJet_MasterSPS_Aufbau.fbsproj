(* METADATA
{
	"v3Meta": {
		"objectGuid": "de0af597-c0c4-4b92-bd56-ba79b780f800"
	}
}
*)
FUNCTION_BLOCK EckKippuebergabe_FB_V01_00_00 EXTENDS Basic_Station_FB_V01_00_00

// Hinweis:
// - Eckuebergabe mit zwei Glastransport-Achsen (X und Y) auf einer Ebene
// - Die Riemen sitzen im Hubrahmen: Hubrahmen oben = Riemenachse arbeitet, unten = andere Achse
// - Welche Achse welchen Ein-/Austransport macht, kommt je Nachbar aus
//   stSchnittstellendaten.aEintransporte/aAustransporte.Achsrichtung
// - Kommt die Scheibe nicht ueber die Austransport-Achse, uebernimmt diese nach dem Eintransport
//   die Scheibe per Vortransport

VAR

  // BOOLEAN
  blHubrahmenPositionieren : BOOL; // Anforderung aus den Schrittketten: Hubrahmen auf elHubrahmenZielAchse stellen
  blHubrahmenInPosition    : BOOL; // Hubrahmen steht auf elHubrahmenZielAchse
  blAktionImFehler         : BOOL; // Eine der wandweisen Aktionen steht im Fehler

  blStartePositionWaagerecht : BOOL;
  blStartePositionSenkrecht  : BOOL;
  blBewegungAbgeschlossen    : BOOL;

  //  STEPS
  steplKippenSenkrecht     : Steps_TE;
  steplKippenWaagerecht    : Steps_TE;

  // ENUM
  elRiemenAchse        : Achsrichtung_EN; // Achse der Riemen im Hubrahmen (MK)
  elAchseEintransport  : Achsrichtung_EN; // Achse des aktuellen Eintransports (Auftrag)
  elAchseAustransport  : Achsrichtung_EN; // Achse fuer den Austransport (Schnittstellendaten)
  elAchseSchnittstelle : Achsrichtung_EN; // Achse, deren Signale an die Nachbarstationen gehen
  elHubrahmenZielAchse : Achsrichtung_EN; // Achse, auf die der Hubrahmen gestellt wird

  // BAUSTEINE
  Glastransport_X : EckKippuebergabe_Glastransport_FB_V01_00_00;
  Glastransport_Y : EckKippuebergabe_Glastransport_FB_V01_00_00;
  Hubrahmen       : ZylinderPneumatik_FB_V01_00_00; // Ausgefahren = oben, eingefahren = unten
  Kippen          : Kippen_FB_V01_00_00;

  // AKTIONEN (WANDWEISE)
  Eintransport : ARRAY[cWAND_1..cANZAHL_WAENDE] OF EckKippuebergabe_Eintransport_FB_V01_00_00;
  Austransport : ARRAY[cWAND_1..cANZAHL_WAENDE] OF EckKippuebergabe_Austransport_FB_V01_00_00;
  Vortransport : ARRAY[cWAND_1..cANZAHL_WAENDE] OF EckKippuebergabe_Vortransport_FB_V01_00_00;

  // REFERENZEN
  GlastransportEin           : REFERENCE TO EckKippuebergabe_Glastransport_FB_V01_00_00; // Achse des aktuellen Eintransports
  GlastransportAus           : REFERENCE TO EckKippuebergabe_Glastransport_FB_V01_00_00; // Austransport-Achse
  GlastransportSchnittstelle : REFERENCE TO EckKippuebergabe_Glastransport_FB_V01_00_00; // Achse fuer die Signale an die Nachbarstationen

END_VAR
//==================================================================================================
// MASTER AUFRUFEN
//==================================================================================================
SUPER^(BasisStationsParameter := BasisStationsParameter);

//==================================================================================================
// DEAKTIVIEREN
//==================================================================================================
IF ( BasisStationsParameter.stMKs.bDeaktivieren ) THEN
  HandfunktionenStatus();
  RETURN;
END_IF

//==================================================================================================
// AKTIONEN
//==================================================================================================
A_Aufrufe();

IO_Zuweisung();

SystemCheck();

(* Hinweis:
   - Automatik-Aktionen je Wand
*)
FOR wlIndex := cWAND_1 TO cANZAHL_WAENDE DO
  Eintransport[wlIndex]( BasisStationsParameter := BasisStationsParameter,
                         wWand                  := wlIndex,
                         bpAutomatikAktiv       := blBetriebsartAutomatik,
                         Glastransport          := GlastransportSchnittstelle,
                         bpHubrahmenInPosition  := blHubrahmenInPosition,
                         elAchseEintransport    := elAchseEintransport,
                         elAchseAustransport    := elAchseAustransport,
                         Glastransport_X        := Glastransport_X,
                         Glastransport_Y        := Glastransport_Y,
                         GlastransportEin       := GlastransportEin,
                         GlastransportAus       := GlastransportAus,
                         Hubrahmen              := Hubrahmen,
                         Kippen                 := Kippen,
                         blHubrahmenPositionieren := blHubrahmenPositionieren,
                         elHubrahmenZielAchse     := elHubrahmenZielAchse );

  Vortransport[wlIndex]( BasisStationsParameter := BasisStationsParameter,
                         wWand                  := wlIndex,
                         bpAutomatikAktiv       := blBetriebsartAutomatik,
                         Glastransport          := GlastransportSchnittstelle,
                         bpHubrahmenInPosition  := blHubrahmenInPosition,
                         elAchseAustransport    := elAchseAustransport,
                         Glastransport_X        := Glastransport_X,
                         Glastransport_Y        := Glastransport_Y,
                         GlastransportAus       := GlastransportAus,
                         Hubrahmen              := Hubrahmen,
                         blHubrahmenPositionieren := blHubrahmenPositionieren,
                         elHubrahmenZielAchse     := elHubrahmenZielAchse );

  Austransport[wlIndex]( BasisStationsParameter := BasisStationsParameter,
                         wWand                  := wlIndex,
                         bpAutomatikAktiv       := blBetriebsartAutomatik,
                         Glastransport          := GlastransportSchnittstelle,
                         bpHubrahmenInPosition  := blHubrahmenInPosition,
                         elAchseAustransport    := elAchseAustransport,
                         Glastransport_X        := Glastransport_X,
                         Glastransport_Y        := Glastransport_Y,
                         GlastransportAus       := GlastransportAus,
                         Hubrahmen              := Hubrahmen,
                         Kippen                 := Kippen,
                         blHubrahmenPositionieren := blHubrahmenPositionieren,
                         elHubrahmenZielAchse     := elHubrahmenZielAchse );
END_FOR

Reset();
Referenz();
Handfunktionen();
Kippen_PositionSenkrecht();
Kippen_PositionWaagerecht();

A_Hubrahmen();
END_FUNCTION_BLOCK