# Functional Description: Secure Sorting Cell

## Overview:

This machine is a fixed speed, unidirectional belt conveyor that is driven by a DOL-started motor with run feedback to the PLC. This conveyor belt carries boxes of large and small sizes and sorts them using sensors within the machine. The big boxes are pushed by a single acting, spring pneumatic cylinder into a sorting box whilst the small boxes are taken to the end of the belt where they fall into their own bin.

## Equipment:

Conveyor: Uni-directional belt conveyor
Motor: DOL started motor via contactor (xConveyerMotor), with run feedback (xMotorRunning)
Pusher: Spring-return pneumatic cylinder, solenoid valve (xPusherValve); end of stroke sensors (xPusherExtended, xPusherRetracted).
Sensors: Two position sensors: box at pusher (xBoxAtPusher). big box height sensor (xBigBoxSensor).

## Modes:

Auto mode: This is where conveyor and pushers move using the PLC logic and information from the sensors.
Manual mode: This is where the technician can press jog buttons on the HMI to control the belt and the pusher.

### How it switches:

Turn the Manual/Auto selector switch.

Turning to Manual will stop Auto mode immediately, and cause the system to return to home where the manual controls will be available to use (pusher retracted, motor stopped).

When turning to auto it disables the job buttons, and Start becomes available once home with no alarms active.

## Auto Sequence

### STEP 1: CONVEYING
The first step is the conveying step, where the conveyor is on and running, before any big boxes have been detected, and any pushing is needed. The boxes move along the conveyor. The small boxes continue to the end of the conveyor, whilst the big boxes are detected by their height sensor and if detected and in front of pusher the system enters step 2. If there is an issue with the motor, the 'Conveyor motor not running' alarm is raised and the system enters step 4.

### STEP 2: PUSHING
If a big box is detected, and the box is at the pusher, then step 2 is initiated. This is where the conveyor motor then stops in order for the pusher to then come out and towards its extended position. In this stage however, if the pusher is found to not have reached its extended point within 2 seconds, then the system enters step 4 and the 'Pusher failed to extend' alarm is raised.

### STEP 3: RETRACTING
This is where the pusher makes its way back to the retracted position, whilst the conveyor remains stationary. The box sensor is then checked to see if a big box was cleared. The big box counter goes up by 1 and the system returns to step 1. Once again, if the pusher does not retract within 2 seconds, the system enters step 4 and the 'Pusher failed to retract' alarm is raised.

### STEP 4: FAULT
Step 4 is entered when any alarm is active. E-stop pressed, pusher failed to extend, pusher failed to retract, conveyor motor not running, box not cleared from pusher, or comms lost with the machine. This means that the fault light is turned on, whilst the conveyor motor stops and the pusher valve turns off so the pusher goes back into its retracted position. To enter another step, the operator must press Acknowledge, fix the issue and then reset. This is when the system can enter step 1 again, and allow the operator to press start if everything is resolved.

## Manual Mode

Manual mode allows the technician to move the belt and the pusher indivisually, using jog buttons to move each component. The main purpose is for testing, maintenance or potential jams.

- The Manual/Auto selector switch allows the operator to switch between the two modes. 
- The Manual controls can only become available once the machine is in the home position, which due to the pusher spring allows the pusher to home itself.
- Jog Belt: The conveyor runs when the button is held down
- Jog Pusher: The pusher is extended when the button is held down, and retracts when released
- If the buttons are held at the same time, nothing moves
- The alarms still work in the Manual mode. and when active the Manual mode is disabled

## Alarms

| Alarm | Cause | Delay | Can be reset when |
|---|---|---|---|
| E-stop pressed | E-stop button pressed in | Immediate | E-stop released |
| Pusher failed to extend | Pusher commanded out but not fully extended | 2 s | Pusher no longer stuck (command removed) |
| Pusher failed to retract | Pusher commanded back but not fully retracted | 2 s | Pusher reaches retracted position |
| Conveyor motor not running | Motor commanded on but no run feedback | 2 s | Motor command removed / feedback restored |
| Box not cleared from pusher | Box still at pusher after pusher has retracted (Step 3) | 2 s | Box removed from in front of the pusher |
| Comms lost with machine | Heartbeat counter from the machine has stopped changing | 1 s | Heartbeat changing again |

## Comms watchdog

The comms watchdog is implemented to detect when the connection has been lost between the machine and the PLC. If connections are severed, the current PLC keeps the most recent value in the holding registers, so without the watchdog, there'd be no way for the machine to tell that the data stopped updating. 

This is why we have the heartbeat, where a constant counter is being sent to the PLC in holding register 1. The PLC constantly checks if it has changed, and if it stays the same for 1 second, it signifies there is a connection severed and the 'Comms lost with machine' alarm is raised.