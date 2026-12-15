# Test Plan and Results: Secure Sorting Cell

These tests were done using the Python simulator, which acts as the machine and talks to the PLC over Modbus TCP. All tests were run in CODESYS Control Win V3 in December 2026.

| ID | Test | What I did | What should happen | Result |
|---|---|---|---|---|
| T01 | Start/stop latch | Pressed and let go of Start, then pressed Stop | The machine keeps running after Start is let go, and stops when Stop is pressed | ✅ Pass |
| T02 | Held Start can't restart | Held Start down whilst pressing and letting go of Stop | The machine stays stopped until Start is let go and pressed again | ✅ Pass |
| T03 | Normal sorting | Ran the machine in Auto with the simulator for a few minutes | Big boxes get pushed off and small boxes go to the end, with the simulator's "Wrong" count staying at 0 | ✅ Pass |
| T04 | Production counters | Ran it for 3 minutes and compared the PLC's counts to the simulator's | Both big and small box counts match | ✅ Pass |
| T05 | E-stop | Pressed E-stop whilst running, tried Reset whilst it was still pressed, then released it, pressed Acknowledge, Reset and Start | The machine faults straight away, Reset doesn't work whilst E-stop is pressed, and it runs again after it's released, reset and started | ✅ Pass |
| T06 | Pusher fails to extend | Set the pusher timeout to 300 ms so it's shorter than the time the pusher takes to come out | The 'Pusher failed to extend' alarm comes up and the system goes to Step 4 | ✅ Pass |
| T07 | Pusher fails to retract | Made the simulator's pusher come back really slowly so it takes longer than 2 seconds | The 'Pusher failed to retract' alarm comes up and the system goes to Step 4 | ☐ Not tested yet |
| T08 | Motor feedback failure | Set the motor feedback timeout to 100 ms so it's shorter than the time the motor takes to start | The 'Conveyor motor not running' alarm comes up when Start is pressed and the system goes to Step 4 | ✅ Pass |
| T09 | Box not cleared | Changed the simulator so pushed boxes don't actually come off the belt | The 'Box not cleared from pusher' alarm comes up about 2 seconds after the pusher is back home, and the system goes to Step 4 | ✅ Pass |
| T10 | Comms watchdog | Stopped the simulator whilst the machine was running, tried Reset, then restarted the simulator and pressed Acknowledge, Reset and Start | 'Comms lost with machine' comes up within about 1 second, Reset doesn't work until the simulator is back, and then it runs normally again | ☐ Confirm |
| T11 | Alarm display | Caused an alarm, pressed Acknowledge, fixed the cause, then pressed Reset | The alarm message flashes until it's acknowledged, then stays on steady, and disappears once it's reset | ✅ Pass |
| T12 | Switching to Manual | Turned the selector to Manual whilst the machine was running in Auto | Auto stops straight away and the pusher goes back home | ✅ Pass |
| T13 | Jog belt | Held the Jog Belt button, then let go | The belt only moves whilst the button is held | ✅ Pass |
| T14 | Jog pusher | Held the Jog Pusher button, then let go | The pusher comes out whilst the button is held and goes back when it's let go | ✅ Pass |
| T15 | Manual interlock | Pressed both jog buttons at the same time (using the Watch window) | Nothing moves | ✅ Pass |
| T16 | Start in Manual | Pressed Start with the selector on Manual | Nothing happens | ✅ Pass |
| T17 | Ready to start lamp | Checked the lamp in Auto idle, whilst running, in Manual, with E-stop pressed, and after a reset | The lamp is only on when pressing Start would actually start the machine | ✅ Pass |