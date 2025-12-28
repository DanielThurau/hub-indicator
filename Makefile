# Hub Indicator - ESP32 Health LED Project
# Requires: arduino-cli (brew install arduino-cli)

# Default Configuration
SKETCH_NAME = main
SKETCH_PATH = src/$(SKETCH_NAME)
BUILD_DIR = build

# ESP32 Configuration (default board)
BOARD_FQBN = esp32:esp32:esp32

# Load local board configuration if it exists
-include board.config

# Auto-detect port if not set in board.config
# ESP32 typically shows up as /dev/cu.usbserial-* or /dev/tty.usbserial-* or /dev/cu.SLAB*
PORT ?= $(shell arduino-cli board list | grep -E '(cu|tty)\.(usb|SLAB)' | awk '{print $$1}' | head -n 1)

# Arduino CLI
ARDUINO_CLI = arduino-cli

# ESP32 requires additional URL for board manager
ESP32_URL = https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json

.PHONY: all compile upload monitor clean init install-boards install-libs list-boards help

# Default target
all: upload

# Compile the sketch
compile:
	@echo "Compiling $(SKETCH_NAME) for ESP32..."
	@mkdir -p $(BUILD_DIR)
	$(ARDUINO_CLI) compile --fqbn $(BOARD_FQBN) $(SKETCH_PATH) --build-path $(BUILD_DIR)

# Upload to board (depends on compile to ensure binary exists)
upload: compile
	@if [ -z "$(PORT)" ]; then \
		echo "Error: No ESP32 board detected. Connect your board and try again."; \
		echo "Run 'make list-boards' to see connected boards."; \
		exit 1; \
	fi
	@echo "Uploading to ESP32 on $(PORT)..."
	$(ARDUINO_CLI) upload -p $(PORT) --fqbn $(BOARD_FQBN) --input-dir $(BUILD_DIR) $(SKETCH_PATH)

# Compile and upload (alias for upload)
flash: upload

# Open serial monitor (115200 baud for ESP32)
monitor:
	@if [ -z "$(PORT)" ]; then \
		echo "Error: No board detected."; \
		exit 1; \
	fi
	@echo "Opening serial monitor on $(PORT) at 115200 baud..."
	@echo "Press Ctrl+C to exit"
	$(ARDUINO_CLI) monitor -p $(PORT) -c baudrate=115200

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	@rm -rf $(BUILD_DIR)

# Initialize Arduino CLI (first time setup)
init:
	@echo "Initializing Arduino CLI..."
	$(ARDUINO_CLI) config init --overwrite
	@echo "Adding ESP32 board URL..."
	$(ARDUINO_CLI) config add board_manager.additional_urls $(ESP32_URL)
	@echo "Updating core index..."
	$(ARDUINO_CLI) core update-index

# Install ESP32 board support
install-boards:
	@echo "Installing ESP32 board support..."
	$(ARDUINO_CLI) core install esp32:esp32
	@echo ""
	@echo "ESP32 boards installed!"

# Install required libraries
install-libs:
	@echo "Installing required libraries..."
	$(ARDUINO_CLI) lib install "ArduinoJson"
	$(ARDUINO_CLI) lib install "WiFi"
	@echo ""
	@echo "Libraries installed!"

# Full setup (init + boards + libs)
setup: init install-boards install-libs
	@echo ""
	@echo "Setup complete! Run 'make list-boards' to verify your ESP32 is detected."

# List connected boards
list-boards:
	@echo "Connected boards:"
	$(ARDUINO_CLI) board list

# Install a library
install-lib:
	@if [ -z "$(LIB)" ]; then \
		echo "Usage: make install-lib LIB=<library-name>"; \
		exit 1; \
	fi
	$(ARDUINO_CLI) lib install "$(LIB)"

# Search for libraries
search-lib:
	@if [ -z "$(QUERY)" ]; then \
		echo "Usage: make search-lib QUERY=<search-term>"; \
		exit 1; \
	fi
	$(ARDUINO_CLI) lib search "$(QUERY)"

# Create secrets file from template
secrets:
	@if [ -f "src/main/secrets.h" ]; then \
		echo "secrets.h already exists. Remove it first if you want to recreate."; \
	else \
		cp src/main/secrets.h.example src/main/secrets.h; \
		echo "Created src/main/secrets.h - edit it with your WiFi credentials and Hub URL"; \
	fi

# Help
help:
	@echo "Hub Indicator - ESP32 Health LED Project"
	@echo ""
	@echo "Setup Commands:"
	@echo "  make setup          - Full setup (init + boards + libs)"
	@echo "  make init           - Initialize Arduino CLI"
	@echo "  make install-boards - Install ESP32 board support"
	@echo "  make install-libs   - Install required libraries"
	@echo "  make secrets        - Create secrets.h from template"
	@echo ""
	@echo "Build Commands:"
	@echo "  make compile        - Compile the sketch"
	@echo "  make upload         - Upload to board"
	@echo "  make flash          - Compile and upload"
	@echo "  make clean          - Clean build artifacts"
	@echo ""
	@echo "Utility Commands:"
	@echo "  make list-boards    - List connected boards"
	@echo "  make monitor        - Open serial monitor (115200 baud)"
	@echo "  make install-lib LIB=<name> - Install a library"
	@echo ""
	@echo "Configuration:"
	@echo "  SKETCH_NAME  = $(SKETCH_NAME)"
	@echo "  BOARD_FQBN   = $(BOARD_FQBN)"
	@echo "  PORT         = $(PORT)"

