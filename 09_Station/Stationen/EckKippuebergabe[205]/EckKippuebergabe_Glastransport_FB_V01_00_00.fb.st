(* METADATA
{
	"v3Meta": {
		"objectGuid": "39f96053-596c-4c1c-a70b-b409adb38c45"
	}
}
*)
FUNCTION_BLOCK EckKippuebergabe_Glastransport_FB_V01_00_00 EXTENDS Basic_Glastransport_FB_V01_00_00
// Hinweis:
// - Je Achse der Eckuebergabe eine Instanz (Glastransport_X, Glastransport_Y)
// - Ein Antrieb je Achse, kein Slave-Antrieb

// Master aufrufen
SUPER^();
END_FUNCTION_BLOCK