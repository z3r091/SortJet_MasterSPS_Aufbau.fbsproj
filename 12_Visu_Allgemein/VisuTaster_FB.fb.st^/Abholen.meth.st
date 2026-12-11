(* METADATA
{
	"v3Meta": {
		"objectGuid": "0b047654-31f0-468a-9f4a-2805d128a7f7"
	}
}
*)
METHOD PUBLIC Abholen : BOOL
VAR
  uiStand : UINT;
END_VAR
// TRUE, wenn seit dem letzten Abholen mind. ein Klick erfasst wurde (mehrere Klicks dazwischen zaehlen einmal)
uiStand    := uiZaehler;
Abholen    := ( uiStand <> uiAbgeholt );
uiAbgeholt := uiStand;
END_METHOD
