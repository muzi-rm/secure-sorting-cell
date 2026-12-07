from pymodbus.client import ModbusTcpClient

PLC_IP = "192.168.0.24"

client = ModbusTcpClient(PLC_IP, port=502)
client.connect()

# Bits: 0=BigBox(1) 1=BoxAtPusher(2) 2=PusherExtended(4) 3=PusherRetracted(8) 4=MotorRunning(16)
value = 8 + 16        # pusher is home + motor is running
client.write_register(address=0, value=value)
print("Wrote", value, "to holding register 0")

client.close()