from pymodbus.client import ModbusTcpClient
import time
import random

PLC_IP = "192.168.0.24"

# ===== Machine settings =====
BELT_END = 100          # belt runs from 0 to 100
PUSHER_ZONE = (60, 70)  # a box in this range is "at the pusher"
BELT_SPEED = 15         # how far boxes move per second
PUSH_TIME = 0.8         # seconds for the pusher to go fully out (or back)
SPAWN_EVERY = 3.0       # seconds between new boxes
MOTOR_SPINUP = 0.3      # seconds before the motor confirms it's running

# ===== Simulator state (what the machine looks like right now) =====
boxes = []              # each box is {"pos": number, "big": True/False}
pusher_pos = 0.0        # 0 = fully back, 1 = fully out
motor_on_time = 0.0     # how long the motor has been told to run
spawn_timer = 0.0
sorted_big = 0          # big boxes pushed into the bin (correct)
passed_small = 0        # small boxes that reached the end (correct)
wrong = 0               # mistakes: big box missed, or small box pushed
heartbeat = 0           # counts up every loop so the PLC knows we're alive

# ===== Connect to the PLC =====
client = ModbusTcpClient(PLC_IP, port=502)
if not client.connect():
    print("Could not connect to the PLC. Is it running?")
    raise SystemExit

print("Simulator running. Press START on the HMI. (Ctrl + C to stop)")

dt = 0.05               # one time slice = 0.05 s (20 times a second)
last_print = 0

while True:
    # ---------- 1. READ: what is the PLC telling the machine to do? ----------
    result = client.read_input_registers(address=0, count=1)
    if result.isError():
        print("Read error:", result)
        time.sleep(1)
        continue
    outputs = result.registers[0]
    motor_cmd = bool(outputs & 1)     # bit 0: ConveyorMotor
    pusher_cmd = bool(outputs & 2)    # bit 1: Pusher

    # ---------- 2. SIMULATE one time slice ----------
    # Motor: only confirms "running" after a short spin-up
    if motor_cmd:
        motor_on_time += dt
    else:
        motor_on_time = 0.0
    motor_running = motor_on_time >= MOTOR_SPINUP

    # Belt: boxes only move if the motor is actually running
    if motor_running:
        for box in boxes:
            box["pos"] += BELT_SPEED * dt
        spawn_timer += dt
        if spawn_timer >= SPAWN_EVERY:
            spawn_timer = 0.0
            boxes.append({"pos": 0.0, "big": random.random() < 0.5})

    # Boxes that reach the end of the belt fall off
    for box in boxes[:]:
        if box["pos"] >= BELT_END:
            boxes.remove(box)
            if box["big"]:
                wrong += 1            # a big box should have been pushed
            else:
                passed_small += 1

    # Pusher: slides out while told to, springs back when not
    if pusher_cmd:
        pusher_pos = min(1.0, pusher_pos + dt / PUSH_TIME)
    else:
        pusher_pos = max(0.0, pusher_pos - dt / PUSH_TIME)

    # Which box (if any) is in front of the pusher?
    box_at_pusher = None
    for box in boxes:
        if PUSHER_ZONE[0] <= box["pos"] <= PUSHER_ZONE[1]:
            box_at_pusher = box

    # Once the pusher is halfway out, it knocks the box into the bin
    if box_at_pusher is not None and pusher_pos >= 0.5:
        boxes.remove(box_at_pusher)
        if box_at_pusher["big"]:
            sorted_big += 1
        else:
            wrong += 1                # pushed a small box by mistake
        box_at_pusher = None

    # ---------- 3. SENSORS: what would the real sensors see? ----------
    box_sensor = box_at_pusher is not None
    big_box_sensor = box_sensor and box_at_pusher["big"]
    pusher_extended = pusher_pos >= 1.0
    pusher_retracted = pusher_pos <= 0.0

    # ---------- 4. WRITE: send the sensors to the PLC ----------
    value = (big_box_sensor * 1 + box_sensor * 2 + pusher_extended * 4
             + pusher_retracted * 8 + motor_running * 16)
    client.write_register(address=0, value=value)
    heartbeat = (heartbeat + 1) % 65536          # count up, wrap back to 0 at 65536
    client.write_register(address=1, value=heartbeat)   # holding register 1

    # ---------- Status line (every 0.5 s) ----------
    now = time.time()
    if now - last_print > 0.5:
        last_print = now
        belt = "RUN " if motor_running else "STOP"
        print(f"Belt:{belt} Pusher:{pusher_pos:4.0%} Boxes:{len(boxes)} | "
              f"Big sorted:{sorted_big}  Small passed:{passed_small}  Wrong:{wrong}")

    time.sleep(dt)