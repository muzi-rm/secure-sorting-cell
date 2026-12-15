(*
  FB_Alarm
  Handles one alarm. Latches on when its condition occurs.
  Acknowledge: operator has seen it (stops flashing).
  Reset: clears it, but only once the condition has gone.
*)
FUNCTION_BLOCK FB_Alarm
VAR_INPUT
    xCondition : BOOL;   // the problem is happening right now
    xAck       : BOOL;   // operator pressed Acknowledge (one-scan pulse)
    xReset     : BOOL;   // operator pressed Reset (one-scan pulse)
END_VAR
VAR_OUTPUT
    xActive    : BOOL;   // alarm is latched on (needs a reset)
    xUnacked   : BOOL;   // new alarm, not acknowledged yet
END_VAR
VAR
    fbNewEdge  : R_TRIG; // detects the moment the problem starts
END_VAR



// A new problem starts → alarm on, and not yet acknowledged
fbNewEdge(CLK := xCondition);
IF fbNewEdge.Q THEN
    xActive  := TRUE;
    xUnacked := TRUE;
END_IF

// Operator has seen it
IF xAck THEN
    xUnacked := FALSE;
END_IF

// Operator clears it, but only if the problem has actually gone
IF xReset AND NOT xCondition THEN
    xActive  := FALSE;
    xUnacked := FALSE;
END_IF