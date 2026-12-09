(* METADATA
{
	"v3Meta": {
		"objectGuid": "32070f0d-d501-4776-aee3-7d6f5d6ac7b1"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-03 - V01_00_01: Daniel Vogelsang
  - Positionieren STEP_100_E: Zielposition mit LIMIT auf rpMinPosition / rpMaxPosition des Antriebs begrenzt
    (nur mit gesetzten Software-Endschaltern); vorher fuehrte eine Vorgabe ausserhalb zum Fehler Software-Endschalter
  - Vermessen_Oberkante_1_Sensor STEP_100_E: Bedingungen Geschwindigkeit an den Bereichsgrenzen und Pruefung
    Verfahrbereich von AND auf OR korrigiert (mit AND nie wahr, beide Funktionen griffen nicht);
    nur mit gesetzten Software-Endschaltern
*)
END_ACTION