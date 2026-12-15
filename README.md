# Secure Sorting Cell

This is a PLC-Controlled conveyor belt build in CODESYS with an HMI, as well as Python simulation code. This is to be then used as the basis of a larger OT security project.

The machine is to sort boxes by size: small boxes move along the conveyor belt, whilst big boxes are pushed into a side bin by a pusher. The system is controlled by a soft PLC made in CODESYS, operated by an HMI and driven by a Python plant simulator program over a Modbus TCP.

The intention behind this project is to build an realistic industrial control system using industry ready computer softwares, and securing it.

## System Overview

### PLC
The PLC is essentially the brain of the conveyor belt which takes in inputs and decides what to do with them, and what outputs are best for the scenario. The decision is made through PLC's code. 

### HMI
The 'HMI' stands for Human Machine Interface, which is a visual interface that easily and clearly shows to the observer what is occuring in the system through a series of lamps and buttons, aswell as allowing the user to deliver fundamental instructions, such as 'Start', 'Stop', 'Reset', and 'E-Stop'. The HMI also allows for the operator to switch into Manual mode, where they can hold down jog buttons to make move the belt or pusher. There are also alarms shown on the HMI for whenever the system goes into a fault, with labels telling the operator what is causing the alarms.

### SIMULATOR
The simulator is a python program that simulates a conveyor belt that has small and large boxes passed through it. This is used through the testing phase, where engineers can see the outcome of their code and PLC setup, without the need for a physical demo. 

## Code Structure

There are function blocks that the PLC code is split into, with each function block for a piece of equipment.

### FB_Conveyor

This function block runs the conveyor motor, and is what raises a fault if there is no confirming feedback received from the motor within 2 seconds

### FB_Pusher

This function block extends and retracts the pusher, through the use of the valve. It raises a fault if the pusher has not extended or retracted within 2 seconds.

### FB_Alarm

This function block handles an alarm, and what causes it to be raised, the acknowledge and the reset. Each alarm has one instance.

### PLC_PRG

This is the main body for the PLC logic, where function blocks are referenced to run control, the Auto/Manual mode and the 4 step sequence. This is the code that tells the conveyor and pusher what to do.

All of the variables follow a naming convention (`x` = BOOL, `i` = INT, `w` = WORD, `fb` = function block instance, `FB_` = function block type, `GVL_` = global variable list).

## Control Logic

The logic behind the PLC works in 4 steps:

### STEP 1: CONVEYING
The first step is the conveying step, where the conveyor is on and running, before any big boxes have been detected, and any pushing is needed. The boxes move along the conveyor. The small boxes continue to the end of the conveyor, whilst the big boxes are detected by their height sensor and if detected and in front of pusher the system enters step 2. If there is an issue with the motor, the 'Conveyor motor not running' alarm is raised and the system enters step 4.

### STEP 2: PUSHING
If a big box is detected, and the box is at the pusher, then step 2 is initiated. This is where the conveyor motor then stops in order for the pusher to then come out and towards its extended position. In this stage however, if the pusher is found to not have reached its extended point within 2 seconds, then the system enters step 4 and the 'Pusher failed to extend' alarm is raised.

### STEP 3: RETRACTING
This is where the pusher makes its way back to the retracted position, whilst the conveyor remains stationary. The box sensor is then checked to see if a big box was cleared. The big box counter goes up by 1 and the system returns to step 1. Once again, if the pusher does not retract within 2 seconds, the system enters step 4 and the 'Pusher failed to retract' alarm is raised.

### STEP 4: FAULT
Step 4 is entered when any alarm is active. E-stop pressed, pusher failed to extend, pusher failed to retract, conveyor motor not running, box not cleared from pusher, or comms lost with the machine. This means that the fault light is turned on, whilst the conveyor motor stops and the pusher valve turns off so the pusher goes back into its retracted position. To enter another step, the operator must press Acknowledge, fix the issue and then reset. This is when the system can enter step 1 again, and allow the operator to press start if everything is resolved.

## Safety and Fault Handling

### STOP & START BUTTONS
The Start and Stop button have rising edge detection, so that a stuck Start button can't start the system after an Emergency Stop. The Stop and E-Stop buttons, however, always override the Start.

### Alarms

There are six alarms in the event of a fault: 'E-Stop Pressed', 'Pusher Failed To Extend', 'Pusher Failed To Retract', 'Conveyor Motor Not Running', 'Box Not Cleared From Pusher' and 'Comms Lost'

### PUSHER TIMEOUTS
Timers have been fitted in both the extension and retraction of the pusher, that way if there is an issue, such as a jam or loss of air for the pusher, the fault is triggered.

### MOTOR FEEDBACK CHECK
If the motor is requested to turn on, however it doesn't respond for whatever reason, whether the machine powering the motor has malfunctioned, or the PLC had an issue communicating to said machine, the system faults.

### RESET AND START
The Reset and Start buttons are seperate, and that way the system cannot be started without the 'all clear' confirmation from someone manually pressing reset. Start is also only accepted when the machine is home (pusher retracted and the motor not running). This is shown by a READY TO START lamp.

### FAULT
In the event of a fault, all of the outputs are turned off, and the spring-return pusher goes back to its home position (pusher retracted).

### COMMS WATCHDOG
The machine sends a heartbeat counter to the PLC in order for the PLC to know when connection has been severed from the machine. If the heartbeat in the holding register stays the same for 1 second, the PLC raises an alarm.

## Modbus TCP Map

The signals are packed as bits into single registers. This is because they are binary signals, meaning they only need one bit to represent the full range of their value. As there are 16 bits per register, we can put the input and output signals in one register each respectively.

**Holding register 0** (simulator to PLC, sensors)

| Bit | Value | Signal |
|---|---|---|
| 0 | 1 | BigBoxSensor |
| 1 | 2 | BoxAtPusher |
| 2 | 4 | PusherExtended |
| 3 | 8 | PusherRetracted |
| 4 | 16 | MotorRunning |

**Holding register 1** (machine to PLC): heartbeat counter, increases every ~50 ms while comms are alive

**Input register 0** (PLC to simulator, outputs)

| Bit | Value | Signal |
|---|---|---|
| 0 | 1 | ConveyorMotor |
| 1 | 2 | Pusher |
| 2 | 4 | RunLight |
| 3 | 8 | FaultLight |

> The Modbus TCP has no authentication or encryption. This means that any device that can reach port 502 can read and write into these registers. This is the main weakness that the security phases of this project plan to address.



## Running The System

**Requirements:** CODESYS V3.5 with CODESYS Control Win, Python 3.13, `pip install pymodbus`

1. Open `PLC/SortingCell.project` in CODESYS, set the Ethernet adapter to your network interface, and download to CODESYS Control Win
2. In `simulator/simulator.py`, set `PLC_IP` to the PLC's IP address
3. Run `py -3.13 simulator/simulator.py`
4. On the HMI: **Reset → Start**

## Documentation

- [I/O list](docs/io-list.md): This contains every input and output, along with its Modbus address
- [Functional description](docs/functional-description.md): This describes how the machine behaves, step by step
- [Test plan and results](docs/test-plan.md): This is 17 tests along with their results



## REPO Structure
```
PLC/          CODESYS project + readable Structured Text copies
simulator/    Python plant simulator and Modbus test scripts
docs/         I/O list, functional description, test plan
captures/     Wireshark capture of normal Modbus traffic
screenshots/  Development and testing screenshots
```


*Built by Muzi Mpofu – Mechatronics Engineering student, Curtin University