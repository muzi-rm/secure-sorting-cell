{attribute 'qualified_only'}
VAR_GLOBAL
	// ==== INPUTS ==== //
	StartPB				: BOOL;		//Start Button
	StopPB				: BOOL;		//Stop Button
	EStop				: BOOL;		//Emergency Stop Button (TRUE = Pressed)
	BigBoxSensor		: BOOL;		//TRUE if the box is big
	BoxAtPusher			: BOOL; 		//TRUE if box is at the pusher
	PusherRetracted		: BOOL;		//TRUE if the pusher is fully back
	PusherExtended		: BOOL;		//True if the pusher is fully out
	MotorRunning		: BOOL;		//Feedback: motor actually running
	ResetPB				: BOOL;		// Gets rid of the faults
	
	// ==== OUTPUTS ====//
	ConveyorMotor		: BOOL;		//Runs the belt
	Pusher				: BOOL;		//Pushed big boxes off
	RunLight			: BOOL;		//Turns on green light
	FaultLight			: BOOL;		//Turns on red light
END_VAR