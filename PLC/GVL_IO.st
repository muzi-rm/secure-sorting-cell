{attribute 'qualified_only'}
VAR_GLOBAL
	// ==== INPUTS ==== //
	xStartPB				: BOOL;		//Start Button
	xStopPB				: BOOL;		//Stop Button
	xEStop				: BOOL;		//Emergency Stop Button (TRUE = Pressed)
	xBigBoxSensor		: BOOL;		//TRUE if the box is big
	xBoxAtPusher			: BOOL; 		//TRUE if box is at the pusher
	xPusherRetracted		: BOOL;		//TRUE if the pusher is fully back
	xPusherExtended		: BOOL;		//True if the pusher is fully out
	xMotorRunning		: BOOL;		//Feedback: motor actually running
	xResetPB				: BOOL;		// Gets rid of the faults
	xAckPB	: BOOL;
	xManualSS	: BOOL;
	xPusherJogPB	: BOOL;
	xBeltJogPB	: BOOL;
	wHeartbeat : WORD;
	
	// ==== OUTPUTS ====//
	xConveyorMotor		: BOOL;		//Runs the belt
	xPusherValve				: BOOL;		//Pushed big boxes off
	xRunLight			: BOOL;		//Turns on green light
	xFaultLight			: BOOL;		//Turns on red light
END_VAR