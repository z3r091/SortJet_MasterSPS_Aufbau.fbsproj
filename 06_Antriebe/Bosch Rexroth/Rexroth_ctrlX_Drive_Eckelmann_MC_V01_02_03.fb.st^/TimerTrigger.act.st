(* METADATA
{
	"v3Meta": {
		"objectGuid": "3499e106-2e80-4a0d-b507-279f4e7a646f"
	}
}
*)
ACTION TimerTrigger
FOR elFlankenerkennung := eSensoren.Sensor_1 TO eSensoren.Sensor_9 DO
  bRising[elFlankenerkennung]  := blSensoren[elFlankenerkennung] AND NOT blSensorenVorzyklus[elFlankenerkennung];
  bFalling[elFlankenerkennung] := NOT blSensoren[elFlankenerkennung] AND blSensorenVorzyklus[elFlankenerkennung];
  blSensorenVorzyklus[elFlankenerkennung] := blSensoren[elFlankenerkennung];
END_FOR;
END_ACTION