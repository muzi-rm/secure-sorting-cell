PROGRAM PLC_PRG
VAR
	xRunning	: BOOL;		//PLC's memory
	iStep	: INT := 1;	//1=Conveying 2=Pushing 3=Retracting 4=Fault
	fbStartEdge : R_TRIG; //Detects the moment the Start button is pressed
	fbResetEdge : R_TRIG; //Detects the moment the Reset button is pressed
	fbBoxEdge	:R_TRIG;	//Detects the moment the box arrives at the pusher
	fbPusher	: FB_Pusher;	//Instance of FB_Pusher
	fbConveyor	: FB_Conveyor; //Instance of FB_Conveyor
	
END_VAR






//====1.Edge Detection ====//
fbStartEdge(CLK := GVL_IO.xStartPB);
fbResetEdge(CLK := GVL_IO.xResetPB);
fbBoxEdge(CLK := GVL_IO.xBoxAtPusher);

//==== 2. E-Stop always forces a fault ====//
IF GVL_IO.xEStop THEN
	iStep := 4;
END_IF

//==== 3. Run latch (it cannot run whilst faulted) ====//
xRunning := (fbStartEdge.Q OR xRunning) AND NOT GVL_IO.xStopPB AND NOT GVL_IO.xEStop AND iStep <> 4;

//==== 4. If stopped mid-push, go back to step 1 ====//
IF NOT xRunning AND (iStep = 2 OR iStep = 3) THEN
	iStep := 1;
END_IF

//==== 5a. Pusher ====//
fbPusher(xPush := xRunning AND iStep = 2, 
		xExtended := GVL_IO.xPusherExtended,
		xRetracted := GVL_IO.xPusherRetracted);

//==== 5b. Motor ====//
fbConveyor(xRun := xRunning AND iStep = 1,
			xRunningFb := GVL_IO.xMotorRunning,
			tFeedbackTimeout := T#100MS);
IF fbConveyor.xFaultNoFeedback THEN
	iStep := 4;
END_IF

//==== 6. The Sequence ====//
CASE iStep OF
	1: //Conveying
		IF xRunning AND fbBoxEdge.Q AND GVL_IO.xBigBoxSensor AND GVL_IO.xPusherRetracted THEN
			iStep := 2;
		END_IF
	
	2: //Pushing
		IF GVL_IO.xPusherExtended THEN
			iStep := 3;
		ELSIF fbPusher.xFaultExtend THEN
			iStep := 4;
		END_IF
	
	3: //Retracting
		IF GVL_IO.xPusherRetracted THEN
			iStep := 1;
		ELSIF fbPusher.xFaultRetract THEN
			iStep := 4;
		END_IF
	
	4: //Fault
		IF fbResetEdge.Q AND NOT GVL_IO.xEStop THEN
			iStep := 1;
		END_IF
		
END_CASE

//Outputs
GVL_IO.xConveyorMotor 	:= fbConveyor.xMotor;
GVL_IO.xRunLight		:= xRunning;
GVL_IO.xPusherValve		:= fbPusher.xValve;
GVL_IO.xFaultLight	:= iStep = 4;