(* 
FB_Pusher
Controls a  spring loaded pneumatic pusher that uses an air valve to push.
Extends whilst xPush is TRUE, and retracts whilst xPush is FALSE
Enters Step 4 (Fault) when it doesn't reach the desired position before timeout timer
Author: Muzi Mpofu		Created: Dec 2026
*)

FUNCTION_BLOCK FB_Pusher
VAR_INPUT
    xPush       : BOOL;          // command: if TRUE then extend, if FALSE then retract
    xExtended   : BOOL;          // takes input from sensor: pusher fully extended
    xRetracted  : BOOL;          // takes input from sensor: pusher fully retracted
    tTimeout    : TIME := T#2S;  // the max time the pusher is allowed to move
END_VAR
VAR_OUTPUT
    xValve        : BOOL;        // drives the air valve
    xFaultExtend  : BOOL;        // fault: pusher didn't extend in time
    xFaultRetract : BOOL;        // fault: pusher didn't retract in time
END_VAR
VAR
    fbExtendTimer  : TON;
    fbRetractTimer : TON;
END_VAR






// The valve turns on if push command is TRUE
xValve := xPush;

// Time how long the pusher is trying to move without reaching the end
fbExtendTimer(IN := xPush AND NOT xExtended, PT := tTimeout);
fbRetractTimer(IN := NOT xPush AND NOT xRetracted, PT := tTimeout);

// Too long = stuck
xFaultExtend  := fbExtendTimer.Q;
xFaultRetract := fbRetractTimer.Q;