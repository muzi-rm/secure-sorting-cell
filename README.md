# Secure Sorting Cell

This is a PLC-Controlled coneyor belt build in CODESYS with an HUI, as well as Python simulation code. This is to be then used as the basis of a larger OT security project.

The machine is to sort boxes by size: small boxes move along the conveyor belt, whilst big boxes are pushed into a side bin by a pusher. The system is controlled by a soft PLC made in CODESYS, operated by an HMI and driven by a Python plant simulator program over a Modbus TCP.

The intention behind this project is to build an realistic industrial control system using industry ready computer softwares, and securing it.

## System Overview

### PLC
The PLC is essentially the brain of the conveyor belt which takes in inputs and decides what to do with them, and what outputs are best for the scenario. The decision is made through PLC's code. 

### HMI
The 'HMI' stands for Human Machine Interface, which is a visual interface that easily and clearly shows to the observer what is occuring in the system through a series of lamps and buttons, aswell as allowing the user to deliver fundamental instructions, such as 'Start', 'Stop', 'Reset', and 'E-Stop'.

### SIMULATOR
The simulator is a python program that simulates a conveyor belt that has small and large boxes passed through it. This is used through the testing phase, where engineers can see the outcome of their code and PLC setup, without the need for a physical demo. 

## Control Logic

The logic behind the PLC works in 4 steps:

### STEP 1: CONVEYING
The first step is the conveying step, where the conveyor is on and running, before any big boxes have been detected, and any pushing is needed. This step occurs when the PLC outputs 2 signals, and that is that the motor is running, and the pusher is in the retracted position.

### STEP 2: PUSHING
If a big box is detected, and the box is at the pusher, then step 2 is initiated. This is where the conveyor motor then stops in order for the pusher to then come out and towards its extended position. In this stage however, if the pusher is found to not have reached its extended point within 2 seconds, then the system enters step 4.

### STEP 3: RETRACTING
If the pusher reaches its extended position, and the box at pusher and big box sensors relay a message signifying the box has been successfully pushed, then the system enters step 3. This is where the pusher makes its way back to the retracted position, whilst the conveyor remains stationary. Once again, if the pusher does not retract within 2 seconds, the system enters step 4.

### STEP 4: FAULT
This stage is only entered if there is something that has gone wrong in the process of this system. When the system enters step 4, this means that the fault light is turned on, whilst the conveyor motor stops and the pusher goes back into its retracted position. This is the only stage that requires user intervention to enter another step, where the user must reset the system manually and start it again, presumably after the issue has been reso;ved.

## Safety and Fault Handling

### STOP & START BUTTONS
The Start and Stop button have rising edge detection, so that a stuck Start button can't start the system after an Emergency Stop. The Stop and E-Stop buttons, however, always override the Start.

### PUSHER TIMEOUTS
Timers have been fitted in both the extension and retraction of the pusher, that way if there is an issue, such as a jam or loss of air for the pusher, the fault is triggered

### MOTOR FEEDBACK CHECK
If the motor is requested to turn on, however it doesn't respond for whatever reason, whether the machine powering the motor has malfunctioned, or the PLC had an issue communicating to said machine, the system faults.

### RESET AND START
The Reset and Start buttons are seperate, and that way the system cannot be started without the 'all clear' confirmation from someone manually pressing reset

## Modbus TCP Map

The signals are packed as bits into single registers. This is because they are binary signals, meaning they only need one bit to represent the full range of their value. As there are 16 bits per register, we can put the input and output signals in one register each respectively.

**Holding register 0** (simulator → PLC, sensors)

| Bit | Value | Signal |
|---|---|---|
| 0 | 1 | BigBoxSensor |
| 1 | 2 | BoxAtPusher |
| 2 | 4 | PusherExtended |
| 3 | 8 | PusherRetracted |
| 4 | 16 | MotorRunning |

**Input register 0** (PLC → simulator, outputs)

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

![Simulator running](screenshots/16-simulator-running.png)



## REPO Structure
```
PLC/          CODESYS project + readable Structured Text copies
simulator/    Python plant simulator and Modbus test scripts
screenshots/  Development and testing screenshots
```


*Built by Muzi Mpofu – Mechatronics Engineering student, Curtin University