(* METADATA
{
	"v3Meta": {
		"objectGuid": "bf598833-7982-4cc3-b44f-15b2748bd9d3"
	}
}
*)
{attribute 'excludefrombuild'}
ACTION A_Changelog
(* !!! VERSIONSÄNDERUNGEN WERDEN HIER DETAILLIERT DOKUMENTIERT !!!

- 2026-11-24 - V01_00_00: Tobias Brekerbohm
  - Erste Freigabe SortJet-Master

- 2026-12-07 - V01_00_01: Daniel Vogelsang
  - Methode M_FehlerKomponenten neu: gemeinsame Fehlerbehandlung Kippen, Hub und Geblaese der abgeleiteten Aktionen.
    Komponenten per Pointer (ADR, 0 = nicht uebergeben), da Referenz-Eingaenge beim Methodenaufruf immer belegt sein muessen
  - Methoden M_HubStarten und M_HubFertig neu: gemeinsame Hub-Ansteuerung und Fertig-Bedingung der abgeleiteten Aktionen
  - Methoden M_KippenStarten und M_KippenFertig neu: gemeinsame Kippen-Ansteuerung und Fertig-Bedingung der abgeleiteten Aktionen
  - Methoden M_HubStoppen und M_KippenStoppen neu (auch in M_FehlerKomponenten benutzt)
  - M_Hub* und M_Kippen*: Komponente als Referenz, Pruefung mit __ISVALIDREF (nicht zugewiesen = fertig bzw. keine Aktion)
*)
END_ACTION