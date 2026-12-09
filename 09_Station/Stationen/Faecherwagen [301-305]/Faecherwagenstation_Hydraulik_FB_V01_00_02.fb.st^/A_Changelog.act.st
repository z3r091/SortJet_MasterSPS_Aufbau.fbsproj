(* METADATA
{
	"v3Meta": {
		"objectGuid": "108d083e-6658-4f52-81bc-90114f75c94d"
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
  - Meldungen: Hinweis mit den Meldungsnummern, eine Nummer je Zeile
  - Meldungen: Bedingungen der WatchIo / WatchIoControl-Aufrufe einheitlich in Klammern gesetzt (wie Lineareinheit)
  - Meldungen: Abrollsicherung Rolltor von wlIoccMeldungsNummer + 13 auf + 19 verlegt (einheitlich in allen Faecherwagen-Varianten)
  - Unbenutzte Deklaration tonlTimeoutHydraulik entfernt

- 2026-12-04 - V01_00_02: Daniel Vogelsang
  - BasisStationsParameter.wFehlerNummer wird an allen Fehlerstellen mit wpFehlerNr gesetzt (Anzeige Visu / SystemCheck /
    Hinweis im Handbetrieb, wie Lineareinheit): Einschleusen (inkl. Ein- und Austransport gleichzeitig), Hubrahmen,
    Verfahren und Zentrierung (dort in STEP_900_E bei der einmaligen Fehlermeldung)
*)
END_ACTION