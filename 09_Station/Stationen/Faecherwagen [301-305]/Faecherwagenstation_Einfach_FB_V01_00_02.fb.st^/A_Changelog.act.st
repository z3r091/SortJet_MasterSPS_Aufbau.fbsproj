(* METADATA
{
	"v3Meta": {
		"objectGuid": "4ce534fa-01bd-40e8-8600-4a4214a54ebb"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-03 - V01_00_01: Daniel Vogelsang
  - Einschleusen / Ausschleusen: Verriegelung gegeneinander. Eine Kette startet nur aus STEP_0_E, wenn die andere nicht aktiv ist
    (bEintransport / bAustransport). Der Auftrag bleibt stehen und wartet.
  - Einschleusen: Wartet ein Auftrag laenger als cZEIT_WARTEN_AUF_GEGENTRANSPORT (120 s, Basic) auf das Ende des anderen, wird
    cMELDUNG_FAECHERWAGEN_EIN_UND_AUSTRANSPORT_GLEICHZEITIG ausgeloest und bFehler gesetzt (beide Ketten STEP_900_E)
  - Meldungen: Bedingungen der WatchIo / WatchIoControl-Aufrufe einheitlich in Klammern gesetzt (wie Lineareinheit)
  - Meldungen: Abrollsicherung Rolltor von wlIoccMeldungsNummer + 13 auf + 19 verlegt (einheitlich in allen Faecherwagen-Varianten)

- 2026-12-04 - V01_00_02: Daniel Vogelsang
  - Einschleusen: BasisStationsParameter.wFehlerNummer wird an allen Fehlerstellen mit wpFehlerNr gesetzt (Ein- und Austransport
    gleichzeitig, Faecherwagen nicht vorhanden, nicht in Ladeposition; Anzeige Visu / SystemCheck / Hinweis im Handbetrieb,
    wie Lineareinheit)
*)
END_ACTION