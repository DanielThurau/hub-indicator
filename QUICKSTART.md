# Quick Start Guide

## One-Time Setup

1. **Install Arduino CLI** (if not already installed):
   ```bash
   brew install arduino-cli
   ```

2. **Run full setup**:
   ```bash
   make setup
   ```
   This initializes Arduino CLI, installs ESP32 board support, and required libraries.

3. **Create your secrets file**:
   ```bash
   make secrets
   ```
   Then edit `src/main/secrets.h` with your WiFi credentials and Hub URL.

4. **Verify your ESP32 is detected**:
   ```bash
   make list-boards
   ```

## Daily Workflow

1. **Connect your ESP32 via USB**

2. **Compile and upload**:
   ```bash
   make upload
   ```

3. **View serial output**:
   ```bash
   make monitor
   ```
   Press `Ctrl+C` to exit.

## Common Tasks

### Change LED pins

Edit `src/main/main.ino`:
```cpp
#define PIN_RED 25
#define PIN_GREEN 26
#define PIN_BLUE 27
```

### Change poll interval

Edit `src/main/main.ino`:
```cpp
#define POLL_INTERVAL_MS 10000  // Poll every 10 seconds
```

### Use a different ESP32 board

Create `board.config`:
```makefile
BOARD_FQBN=esp32:esp32:esp32doit-devkit-v1
```

See `boards.config.example` for common board FQBNs.

## Need Help?

Run `make help` to see all available commands.

Check `make monitor` for debug output from your ESP32.

