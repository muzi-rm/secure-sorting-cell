//====1.Edge Detection ====//
fbStartEdge(CLK := GVL_IO.xStartPB);
fbResetEdge(CLK := GVL_IO.xResetPB);
fbBoxEdge(CLK := GVL_IO.xBoxAtPusher);
fbAckEdge(CLK := GVL_IO.xAckPB);


//==== 2. Run latch ====//
xRunning := (fbStartEdge.Q AND xHome OR xRunning) AND NOT GVL_IO.xStopPB AND NOT GVL_IO.xEStop AND NOT GVL_IO.xManualSS AND iStep <> 4;

xHome	:= GVL_IO.xPusherRetracted AND NOT GVL_IO.xMotorRunning;

xReadyToStart := xHome AND NOT GVL_IO.xManualSS AND NOT xRunning AND NOT xAnyAlarm;

xManualReady := (xHome OR xManualReady) AND GVL_IO.xManualSS;

xManualMode := GVL_IO.xManualSS AND xManualReady AND NOT xAnyAlarm AND NOT xRunning;

xManualBelt	:= xManualMode AND GVL_IO.xBeltJogPB AND NOT GVL_IO.xPusherJogPB;

xManualPusher	:= xManualMode AND GVL_IO.xPusherJogPB AND NOT GVL_IO.xBeltJogPB;

//==== 3. If stopped mid-push, go back to step 1 ====//
IF NOT xRunning AND (iStep = 2 OR iStep = 3) THEN
	iStep := 1;
END_IF

//==== 4. ====//


//==== 4a. Pusher ====//
fbPusher(xPush := (xRunning AND iStep = 2) OR xManualPusher, 
		xExtended := GVL_IO.xPusherExtended,
		xRetracted := GVL_IO.xPusherRetracted);

//==== 4b. Motor ====//
fbConveyor(xRun := (xRunning AND iStep = 1) OR xManualBelt,
			xRunningFb := GVL_IO.xMotorRunning,
			tFeedbackTimeout := T#2S);
			
//==== 4c. Timer ====//
fbBoxTimer(IN:= iStep = 3 AND GVL_IO.xPusherRetracted AND GVL_IO.xBoxAtPusher, PT := T#2S);


//==== 4d. Comms watchdog ====//
fbCommsTimer(IN := GVL_IO.wHeartbeat = wLastHeartbeat, PT := T#1S); 
wLastHeartbeat := GVL_IO.wHeartbeat;                                           
			
//==== 5. Alarm ====//

fbAlarmPusherExtend(xCondition := fbPusher.xFaultExtend,
		xAck		:= fbAckEdge.Q,
		xReset		:= fbResetEdge.Q);
		
fbAlarmEStop(xCondition := GVL_IO.xEStop,
		xAck		:= fbAckEdge.Q,
		xReset		:= fbResetEdge.Q);
		
fbAlarmPusherRetract(xCondition := fbPusher.xFaultRetract,
		xAck		:= fbAckEdge.Q,
		xReset		:= fbResetEdge.Q);
		
fbAlarmMotor(xCondition := fbConveyor.xFaultNoFeedback,
		xAck		:= fbAckEdge.Q,
		xReset		:= fbResetEdge.Q);
		
fbAlarmBox(xCondition := fbBoxTimer.Q,
			xAck	:= fbAckEdge.Q,
			xReset	:= fbResetEdge.Q);
			
fbAlarmComms(xCondition := fbCommsTimer.Q,
			xAck := fbAckEdge.Q,
			xReset := fbResetEdge.Q);
		
xAnyAlarm := fbAlarmMotor.xActive OR fbAlarmPusherRetract.xActive OR fbAlarmEStop.xActive OR fbAlarmPusherExtend.xActive OR fbAlarmBox.xActive OR fbAlarmComms.xActive;
			
IF xAnyAlarm THEN
	iStep := 4;
END_IF

//==== 6. The Sequence ====//
CASE iStep OF
	1: //Conveying
		IF xRunning AND fbBoxEdge.Q AND GVL_IO.xBigBoxSensor AND GVL_IO.xPusherRetracted THEN
			iStep := 2;
		ELSIF xRunning AND fbBoxEdge.Q AND NOT GVL_IO.xBigBoxSensor AND GVL_IO.xPusherRetracted THEN
			iSmallBoxCount := iSmallBoxCount + 1; 
			
		END_IF
	
	2: //Pushing
		IF GVL_IO.xPusherExtended THEN
			iStep := 3;
		END_IF
	
	3: //Retracting
		IF GVL_IO.xPusherRetracted AND NOT GVL_IO.xBoxAtPusher THEN
			iStep := 1;
			iBigBoxCount := iBigBoxCount + 1;
		END_IF
	
	4: //Fault
		IF NOT xAnyAlarm THEN
			iStep := 1;
		END_IF
		
END_CASE

//==== 7. Flash signal ====//
fbFlashTimer(IN := NOT fbFlashTimer.Q, PT := T#500MS);
IF fbFlashTimer.Q THEN
	xFlash := NOT xFlash;
END_IF

//Outputs
GVL_IO.xConveyorMotor 	:= fbConveyor.xMotor;
GVL_IO.xRunLight		:= xRunning;
GVL_IO.xPusherValve		:= fbPusher.xValve;
GVL_IO.xFaultLight	:= iStep = 4;