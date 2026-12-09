(* METADATA
{
	"v3Meta": {
		"objectGuid": "cf4d3206-fbdf-4987-b902-9ffb5283c4c6"
	}
}
*)
ACTION A_Aufrufe
//==================================================================================================
// AKTION AUFRUFE
//==================================================================================================
// Glastransport X
Glastransport_X( stStationsNummern                       := BasisStationsParameter.stMKs.stStationsNummern,
                 bpAutomatikAktiv                        := BasisStationsParameter.bAutomatik,
                 bpFreigabe                              := BasisStationsParameter.stFreigabe.bGlastransport,
                 InGlasTransportVorgaenger               := BasisStationsParameter.InGlasTransportVorgaenger[cWAND_1],
                 InGlasTransportNachfolger               := BasisStationsParameter.InGlasTransportNachfolger[cWAND_1],
                 bpMessrichtungNegativ                   := BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bMessrichtungNegativ,
                 bpOptionMessungSystemCheckAktiv         := BasisStationsParameter.stMKs.stStationsOptionen.stSystemcheck.bScheibenVermessenSystemCheck,
                 bpOptionMasterSlaveTransport            := BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bTransportMasterSlaveAustransport,
                 bpOptionAustransportISOLinie            := BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bAustransportISOLinie,
                 bpOptionScheibenmessungEintransport     := BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bScheibenmessungEintransport,
                 bpOptionNachSystemcheckAufAuslaufsensor := BasisStationsParameter.stMKs.stStationsOptionen.stSystemcheck.bScheibeNachSystemcheckAufAuslauf,
                 bpOptionSlaveAntrieb                    := FALSE );

// Glastransport Y
Glastransport_Y( stStationsNummern                       := BasisStationsParameter.stMKs.stStationsNummern,
                 bpAutomatikAktiv                        := BasisStationsParameter.bAutomatik,
                 bpFreigabe                              := BasisStationsParameter.stFreigabe.bGlastransport,
                 InGlasTransportVorgaenger               := BasisStationsParameter.InGlasTransportVorgaenger[cWAND_1],
                 InGlasTransportNachfolger               := BasisStationsParameter.InGlasTransportNachfolger[cWAND_1],
                 bpMessrichtungNegativ                   := BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bMessrichtungNegativ,
                 bpOptionMessungSystemCheckAktiv         := BasisStationsParameter.stMKs.stStationsOptionen.stSystemcheck.bScheibenVermessenSystemCheck,
                 bpOptionMasterSlaveTransport            := BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bTransportMasterSlaveAustransport,
                 bpOptionAustransportISOLinie            := BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bAustransportISOLinie,
                 bpOptionScheibenmessungEintransport     := BasisStationsParameter.stMKs.stStationsOptionen.stGlastransport.bScheibenmessungEintransport,
                 bpOptionNachSystemcheckAufAuslaufsensor := BasisStationsParameter.stMKs.stStationsOptionen.stSystemcheck.bScheibeNachSystemcheckAufAuslauf,
                 bpOptionSlaveAntrieb                    := FALSE );

// Kippen
Kippen( stStationsNummern := BasisStationsParameter.stMKs.stStationsNummern,
        bpFreigabe        := BasisStationsParameter.stFreigabe.bKippen,
        bpAutomatikAktiv  := NOT blBetriebsartHand,
        bpSensorEinlauf   := Glastransport_X.bpSensorEinlauf,
        bpSensorAuslauf   := Glastransport_X.bpSensorAuslauf );

// Hubrahmen
Hubrahmen( bpFreigabe := BasisStationsParameter.stFreigabe.bPneumatik );
END_ACTION