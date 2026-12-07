PROGRAM PLC_PRG
VAR
	Running	: BOOL;		//PLC's memory
	Step	: INT := 1;	//1=Conveying 2=Pushing 3=Retracting 4=Fault
	StartEdge : R_TRIG; //Detects the moment the Start button is pressed
	ResetEdge : R_TRIG; //Detects the moment the Reset button is pressed
	BoxEdge	:R_TRIG;	//Detects the moment the box arrives at the pusher
	PushTimer : TON;	//Timeout for pushing
	RetractTimer : TON;	//Timeout for retracting
	MotorTimer	: TON;	//Timeout for Motor
	
END_VAR






//====1.Edge Detection ====//
StartEdge(CLK := IO.StartPB);
ResetEdge(CLK := IO.ResetPB);
BoxEdge(CLK := IO.BoxAtPusher);

//==== 2. E-Stop always forces a fault ====//
IF IO.EStop THEN
	Step := 4;
END_IF

//==== 3. Run latch (it cannot run whilst faulted) ====//
Running := (StartEdge.Q OR Running) AND NOT IO.StopPB AND NOT IO.EStop AND Step <> 4;

//==== 4. If stopped mid-push, go back to step 1 ====//
IF NOT Running AND (Step = 2 OR Step = 3) THEN
	Step := 1;
END_IF

//==== 5. Timeouts ====//
PushTimer(IN := (Step = 2), PT := T#2S);
RetractTimer(IN := (Step = 3), PT := T#2S);

//==== 5b. Motor ====//
MotorTimer(IN := IO.ConveyorMotor AND NOT IO.MotorRunning, PT := T#2S);
	IF MotorTimer.Q THEN
		Step := 4;
	END_IF

//==== 6. The Sequence ====//
CASE Step OF
	1: //Conveying
		IF Running AND BoxEdge.Q AND IO.BigBoxSensor AND IO.PusherRetracted THEN
			Step := 2;
		END_IF
	
	2: //Pushing
		IF IO.PusherExtended THEN
			Step := 3;
		ELSIF PushTimer.Q THEN
			Step := 4;
		END_IF
	
	3: //Retracting
		IF IO.PusherRetracted THEN
			Step := 1;
		ELSIF RetractTimer.Q THEN
			Step := 4;
		END_IF
	
	4: //Fault
		IF ResetEdge.Q AND NOT IO.EStop THEN
			Step := 1;
		END_IF
		
END_CASE

//Outputs
IO.ConveyorMotor 	:= Running AND Step = 1;
IO.RunLight		:= Running;
IO.Pusher		:= Running AND Step = 2;
IO.FaultLight	:= Step = 4;