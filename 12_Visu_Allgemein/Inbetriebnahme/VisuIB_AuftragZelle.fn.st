(* METADATA
{
	"v3Meta": {
		"objectGuid": "35a3f6a5-0f65-4f29-8cd7-220a5acd849c"
	}
}
*)
// Zelle der Auftragstabelle: Auftrag im Klartext, Farbe blau = aktiv, gelb = wartet, weiss = kein Auftrag
FUNCTION VisuIB_AuftragZelle : VisuIB_Zelle_ST
VAR_INPUT
  epAuftrag   : Auftraege_Station_Visu_EN;
  bpVorhanden : BOOL := TRUE;
END_VAR
VAR
  slText : STRING(40);
  ilPos  : INT;
  ilN    : INT;
END_VAR
IF NOT bpVorhanden THEN
  VisuIB_AuftragZelle.sText   := '-';
  VisuIB_AuftragZelle.dwFarbe := VISU_IB.cFARBE_HINTERGRUND;
ELSE
  slText := TO_STRING(epAuftrag);
  // Unterstriche durch Leerzeichen ersetzen
  FOR ilN := 1 TO 8 DO
    ilPos := FIND(slText, '_');
    IF ilPos = 0 THEN
      EXIT;
    END_IF
    slText := REPLACE(slText, ' ', 1, ilPos);
  END_FOR
  VisuIB_AuftragZelle.sText := slText;
  IF epAuftrag = Auftraege_Station_Visu_EN.Kein_Auftrag THEN
    VisuIB_AuftragZelle.dwFarbe := VISU_IB.cFARBE_WEISS;
  ELSIF FIND(slText, 'Warte') = 1 THEN
    VisuIB_AuftragZelle.dwFarbe := VISU_IB.cFARBE_GELB_HELL;
  ELSE
    VisuIB_AuftragZelle.dwFarbe := VISU_IB.cFARBE_BLAU_HELL;
  END_IF
END_IF
END_FUNCTION
