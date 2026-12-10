(* METADATA
{
	"v3Meta": {
		"objectGuid": "bbfce8be-dc05-400f-acfb-a30b7fd621a1"
	}
}
*)
// Prueft, ob eine Nummer eine vorhandene Station, ein Shuttle, ein Transfershuttle oder eine Fremdanlage ist
FUNCTION VisuIB_NrGueltig : BOOL
VAR_INPUT
  wpNr : WORD;
END_VAR
VisuIB_NrGueltig := ( ( wpNr >= cERSTES_SHUTTLE )            AND ( wpNr <= cLETZTES_SHUTTLE ) )
                 OR ( ( wpNr >= cERSTES_TRANSFERSHUTTLE )    AND ( wpNr <= cLETZTES_TRANSFERSHUTTLE ) )
                 OR ( ( wpNr >= cERSTE_STATION )             AND ( wpNr <= cLETZTE_STATION ) )
                 OR ( ( wpNr >= cERSTE_FREMDANLAGE )         AND ( wpNr <= cLETZTE_FREMDANLAGE ) )
                 OR ( ( wpNr >= cERSTE_FREMDANLAGE_EINLAUF ) AND ( wpNr <= cLETZTE_FREMDANLAGE_EINLAUF ) )
                 OR ( ( wpNr >= cERSTE_FREMDANLAGE_AUSLAUF ) AND ( wpNr <= cLETZTE_FREMDANLAGE_AUSLAUF ) );
END_FUNCTION
