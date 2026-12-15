(* 
FB_Conveyor
Controls a fixed speed, one way conveyor belt.
Moves belt whilst xRun is True
Enters Step 4 (Fault) when motor isn't running within the timeout timer.
Author: Muzi Mpofu		Created: Dec 2026
*)

FUNCTION_BLOCK FB_Conveyor
VAR_INPUT
    xRun             : BOOL;          // command: if TRUE then run the belt
    xRunningFb       : BOOL;          // feedback: motor confirms it's running
    tFeedbackTimeout : TIME := T#2S;  // the max time to wait for feedback
END_VAR
VAR_OUTPUT
    xMotor           : BOOL;          // drives the motor contactor
    xFaultNoFeedback : BOOL;          // fault: told to run, but no feedback in time
END_VAR
VAR
    fbFeedbackTimer  : TON;
END_VAR




// The motor follows the run command
xMotor := xRun;

// Told to run, but not confirming it's running → start counting
fbFeedbackTimer(IN := xRun AND NOT xRunningfb, PT := tFeedbackTimeout);

// Too long = motor fault
xFaultNoFeedback := fbFeedbackTimer.Q;

