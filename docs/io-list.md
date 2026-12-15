# I/O List: Secure Sorting Cell

## Inputs (to the PLC)

| Tag | Description | Type | Source | Modbus address | TRUE means | Verified |
|---|---|---|---|---|---|---|
| GVL_IO.xStartPB | Start push button | BOOL | HMI | – | Pressed | ✅ |
| GVL_IO.xStopPB | Stop push button | BOOL | HMI | – | Pressed | ✅ |
| GVL_IO.xEStop | E-Stop maintained button | BOOL | HMI | – | Pressed | ✅ |
| GVL_IO.xResetPB | Reset push button | BOOL | HMI | – | Pressed | ✅ |
| GVL_IO.xAckPB | Acknowledge push button | BOOL | HMI | – | Pressed | ✅ |
| GVL_IO.xManualSS | Manual Mode selector switch | BOOL | HMI | – | TRUE = Manual mode | ✅ |
| GVL_IO.xPusherJogPB | Pusher jog push button | BOOL | HMI | – | Pressed | ✅ |
| GVL_IO.xBeltJogPB | Belt jog push button | BOOL | HMI | – | Pressed | ✅ |
| GVL_IO.xBigBoxSensor | Big box sensor (height photo-eye) | BOOL | Machine | Holding reg 0, bit 0 | Big box at pusher | ✅ |
| GVL_IO.xBoxAtPusher | Box at pusher sensor | BOOL | Machine | Holding reg 0, bit 1 | There is a box in front of the pusher | ✅ |
| GVL_IO.xPusherExtended | Pusher is in fully extended position sensor | BOOL | Machine | Holding reg 0, bit 2 | The pusher is fully extended | ✅ |
| GVL_IO.xPusherRetracted | Pusher is in fully retracted position sensor | BOOL | Machine | Holding reg 0, bit 3 | When pusher is fully retracted | ✅ |
| GVL_IO.xMotorRunning | Motor is running feedback sensor | BOOL | Machine | Holding reg 0, bit 4 | The motor is running | ✅ |
| GVL_IO.wHeartbeat | System heartbeat counter | WORD | Machine | Holding reg 1 | Counts up every 50ms whilst comms are alive | ✅ |


## Outputs (from the PLC)

| Tag | Description | Type | Destination | Modbus address | TRUE means | Verified |
|---|---|---|---|---|---|---|
| GVL_IO.xConveyorMotor | Turn on the conveyor motor | BOOL | Machine | Input reg 0, bit 0 | machine turns on motor | ✅ |
| GVL_IO.xPusherValve | Turn on pusher valve  | BOOL | Machine | Input reg 0, bit 1 | the pusher extends | ✅ |
| GVL_IO.xRunLight | Turn on the run light to show machine is running in auto | BOOL | Machine | Input reg 0, bit 2 | machine is running in auto | ✅ |
| GVL_IO.xFaultLight | Turn on the fault light when there is a fault | BOOL | Machine | Input reg 0, bit 3 | machine is in fault | ✅ |