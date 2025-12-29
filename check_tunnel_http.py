import urllib.request
import urllib.error

url = "http://localhost:8081/api/v1/supervisor/status"
print(f"Checking {url}...")

try:
    with urllib.request.urlopen(url, timeout=5) as response:
        print(f"Status: {response.status}")
        print(response.read().decode('utf-8'))
except urllib.error.URLError as e:
    print(f"Error accessing {url}: {e}")
except Exception as e:
    print(f"Unexpected error: {e}")
