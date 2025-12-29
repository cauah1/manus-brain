import socket
try:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.settimeout(2)
        result = s.connect_ex(('127.0.0.1', 8081))
        if result == 0:
            print("Port 8081 is open (Tunnel is UP)")
        else:
            print(f"Port 8081 is closed (Tunnel is DOWN) - Error: {result}")
except Exception as e:
    print(f"Error checking port: {e}")
