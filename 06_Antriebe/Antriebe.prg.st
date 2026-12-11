(* METADATA
{
	"v3Meta": {
		"objectGuid": "130e50b5-3a19-47f5-9b2d-e0706d73a38e"
	}
}
*)
PROGRAM Antriebe
VAR
  i : INT := 0;

  // Nur belegte Achsen aufrufen (Achs-Instanz mit Antriebsinformationen und Stationsnummer)
  aiBelegteAchsen : ARRAY[0..64] OF INT; // Liste der belegten Achs-Indizes 0..64
  ilAnzahlAchsen  : INT;                 // Anzahl Eintraege in aiBelegteAchsen
  ilListe         : INT;
  ilNeuErmitteln  : INT;                 // Zyklen bis zum naechsten Neuermitteln der Liste
END_VAR

// Aufruf:
//    - Antrieb
IF NOT Main.blErsterZyklus THEN
  (* Hinweis:
     - Unbelegte Achs-Instanzen (keine Antriebsinformationen / keine Stationsnummer) werden nicht aufgerufen
     - Die Liste wird regelmaessig neu ermittelt (ca. alle 500 Zyklen), damit Achsen, die die Stationen erst
       bei der Initialisierung zuweisen, automatisch dazukommen
     - Achse 65 ist die Dummy-Achse fuer Antriebe ohne echte Achse und wird immer aufgerufen (meldet bpDone)
  *)
  IF ilNeuErmitteln <= 0 THEN
    ilNeuErmitteln := 500;
    ilAnzahlAchsen := 0;
    FOR i := 0 TO 64 DO
      IF __ISVALIDREF( pgAntriebe[i].ppAntriebsInformationen ) AND_THEN ( pgAntriebe[i].stStationsNummern.NummerSPS <> 0 ) THEN
        aiBelegteAchsen[ilAnzahlAchsen] := i;
        ilAnzahlAchsen := ilAnzahlAchsen + 1;
      END_IF
    END_FOR
  END_IF
  ilNeuErmitteln := ilNeuErmitteln - 1;

  FOR ilListe := 0 TO ilAnzahlAchsen - 1 DO
    i := aiBelegteAchsen[ilListe];
    // Visu "Antriebe_Verfahren": uebernommener Override gilt nur fuer die gewaehlte Achse
    IF ( AntriebeVerfahren.bpOverrideWirksam AND ( INT_TO_WORD( i ) = wgAuswahlAchsID ) ) THEN
      pgAntriebe[i]( rpOverride := AntriebeVerfahren.rpOverrideVisu );
    ELSE
      pgAntriebe[i]( rpOverride := rgMaschinenGeschwindigkeitsOverride );
    END_IF
  END_FOR
  pgAntriebe[65]();
END_IF

IF M_SB0_MMI_DRIVEOVERRIDE THEN

  IF IsBetweenWORD(tMmi2SpsInfo.wMmi2SpsOverrideValue, 0, 100) THEN
    rgMaschinenGeschwindigkeitsOverride := TO_REAL(tMmi2SpsInfo.wMmi2SpsOverrideValue);
  END_IF

  M_SB0_MMI_DRIVEOVERRIDE := FALSE;

END_IF
END_PROGRAM