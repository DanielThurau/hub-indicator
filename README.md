# Hub Health Indicator

ESP32-based LED indicator that displays the health status of your Hub infrastructure.

## Features

- Polls Hub's `/api/health` endpoint
- Displays infrastructure health using RGB LED
- Supports solid and blinking LED states
- Auto-reconnects on WiFi disconnect

## LED States

| LED State | Color | Blinking | Meaning |
|-----------|-------|----------|---------|
| `GREEN_CONST` | Green | No | All infrastructure online |
| `GREEN_BLINKING` | Green | Yes | Recently recovered |
| `YELLOW_CONST` | Yellow | No | Some infrastructure offline (< 50%) |
| `YELLOW_BLINKING` | Yellow | Yes | Most infrastructure offline (≥ 50%) |
| `RED_CONST` | Red | No | All infrastructure offline |
| `RED_BLINKING` | Red | Yes | Hub unreachable / error |
| `BLUE_CONST` | Blue | No | Waiting for health checks |
| `BLUE_BLINKING` | Blue | Yes | Initializing / checking |
| `OFF` | Off | No | No infrastructure configured |

## Hardware

### Required Components

- ESP32 development board (ESP32-WROOM-32, DevKit, etc.)
- RGB LED (common cathode) OR WS2812B/NeoPixel
- 3x 220Ω resistors (for common cathode RGB LED)
- Breadboard and jumper wires

### Wiring (Common Cathode RGB LED)

| ESP32 Pin | LED Pin | Resistor |
|-----------|---------|----------|
| GPIO 25   | Red     | 220Ω     |
| GPIO 26   | Green   | 220Ω     |
| GPIO 27   | Blue    | 220Ω     |
| GND       | Cathode | -        |

## Prerequisites

Install Arduino CLI:
```bash
brew install arduino-cli
```

## Quick Start

1. **Run full setup:**
   ```bash
   make setup
   ```

2. **Create your secrets file:**
   ```bash
   make secrets
   # Edit src/main/secrets.h with your WiFi and Hub URL
   ```

3. **Connect your ESP32 and upload:**
   ```bash
   make upload
   ```

4. **Monitor serial output:**
   ```bash
   make monitor
   ```

## Configuration

### secrets.h

Copy `secrets.h.example` to `secrets.h` and configure:

```cpp
#define WIFI_SSID "YOUR_WIFI_SSID"
#define WIFI_PASSWORD "YOUR_WIFI_PASSWORD"
#define HUB_URL "http://192.168.1.40:3777/api/health"
```

### board.config (optional)

Create `board.config` to override the default board:

```makefile
BOARD_FQBN=esp32:esp32:esp32doit-devkit-v1
PORT=/dev/tty.SLAB_USBtoUART
```

## Commands

| Command | Description |
|---------|-------------|
| `make setup` | Full setup (init + boards + libs) |
| `make compile` | Compile the sketch |
| `make upload` | Compile and upload |
| `make monitor` | Open serial monitor |
| `make clean` | Clean build artifacts |
| `make list-boards` | List connected boards |
| `make help` | Show all commands |

## Project Structure

```
hub-indicator/
├── Makefile              # Build automation
├── board.config          # Local board config (gitignored)
├── boards.config.example # Board config examples
├── scripts/
│   ├── upload.sh         # Upload helper script
│   └── monitor.sh        # Serial monitor script
└── src/
    └── main/
        ├── main.ino      # Main sketch
        ├── secrets.h     # Your credentials (gitignored)
        └── secrets.h.example
```

## Troubleshooting

### ESP32 not detected
- Check USB cable (some are charge-only)
- Install CP2102 or CH340 USB driver
- Run `make list-boards` to see available ports

### Upload fails
- Hold BOOT button during upload on some ESP32 boards
- Check that the correct port is detected

### LED stays red blinking
- Verify Hub is reachable: `curl http://<HUB_IP>:3777/api/health`
- Check WiFi credentials in `secrets.h`
- Check serial monitor for error messages

## License

MIT

