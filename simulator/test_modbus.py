from pymodbus.client import ModbusTcpClient
import time

PLC_IP = "192.168.0.24"   # <-- your Wi-Fi IP from the Ethernet step

client = ModbusTcpClient(PLC_IP, port=502)
print("Connected:", client.connect())

while True:
    result = client.read_input_registers(address=0, count=1)
    if result.isError():
        print("Error:", result)
    else:
        value = result.registers[0]
        motor = bool(value & 1)    # bit 0
        pusher = bool(value & 2)   # bit 1
        run = bool(value & 4)      # bit 2
        fault = bool(value & 8)    # bit 3
        print(f"Register = {value:3}  | Motor:{motor}  Pusher:{pusher}  Run:{run}  Fault:{fault}")
    time.sleep(0.5)