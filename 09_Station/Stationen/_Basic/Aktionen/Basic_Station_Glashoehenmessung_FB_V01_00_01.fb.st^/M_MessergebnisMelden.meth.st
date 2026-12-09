(* METADATA
{
	"v3Meta": {
		"objectGuid": "36731a47-e479-4093-9033-06b18336dae6"
	}
}
*)
METHOD M_MessergebnisMelden
VAR_INPUT
  epGlashoehenTyp : GlasHoehenTyp_EN; // Messergebnis der Messachse (epGlashoehenTyp bzw. epGlashoehenTypMode2)
END_VAR
VAR
  elMeldung : Fehlerkonstanten_EN;
END_VAR
//-------------------------------------------------------------------------------------------------
// MELDUNG: FEHLERHAFTES MESSERGEBNIS
//-------------------------------------------------------------------------------------------------
(* Hinweis:
   - Warnung an das MMI mit der Auftragshoehe in awFehlerInformationen[1]
   - Zu hoch / zu niedrig, sonst Fehlmessung (kein gueltiges Messergebnis)
*)
CASE epGlashoehenTyp OF

  eGlasZuHoch:
    elMeldung := cMELDUNG_MESSUNG_SCHEIBE_ZU_HOCH;

  eGlasZuNiedrig:
    elMeldung := cMELDUNG_MESSUNG_SCHEIBE_ZU_NIEDRIG;

  ELSE
    elMeldung := cMELDUNG_MESSUNG_FEHLMESSUNG;

END_CASE

BasisStationsParameter.awFehlerInformationen[1] := REAL_TO_WORD( BasisStationsParameter.pAuftrag[cWAND_1].rAuftragsHoehe );
SpsWarnung( eFehler_Station,
            elMeldung,
            BasisStationsParameter.stMKs.stStationsNummern.NummerIntern,
            AutomatikkreisBestimmen( BasisStationsParameter.stMKs.stStationsNummern.NummerSPS ),
            BasisStationsParameter.awFehlerInformationen );
END_METHOD