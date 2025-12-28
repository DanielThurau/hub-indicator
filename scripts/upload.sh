#!/bin/bash
# Upload script for ESP32 Hub Indicator

set -e

# Configuration
SKETCH_NAME="main"
SKETCH_PATH="src/${SKETCH_NAME}"
BOARD_FQBN="esp32:esp32:esp32"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Find port automatically
find_port() {
    local port=$(arduino-cli board list | grep -E '(cu|tty)\.(usb|SLAB)' | awk '{print $1}' | head -n 1)
    if [ -z "$port" ]; then
        echo -e "${RED}Error: No ESP32 board detected${NC}"
        echo "Please connect your ESP32 and try again"
        echo ""
        echo "Available ports:"
        arduino-cli board list
        exit 1
    fi
    echo "$port"
}

# Parse command line arguments
PORT=""
COMPILE_ONLY=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -p|--port)
            PORT="$2"
            shift 2
            ;;
        -b|--board)
            BOARD_FQBN="$2"
            shift 2
            ;;
        -s|--sketch)
            SKETCH_NAME="$2"
            SKETCH_PATH="src/${SKETCH_NAME}"
            shift 2
            ;;
        -c|--compile-only)
            COMPILE_ONLY=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  -p, --port PORT        Specify port (auto-detect if not provided)"
            echo "  -b, --board FQBN       Board FQBN (default: esp32:esp32:esp32)"
            echo "  -s, --sketch NAME      Sketch name (default: main)"
            echo "  -c, --compile-only     Only compile, don't upload"
            echo "  -h, --help             Show this help message"
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            exit 1
            ;;
    esac
done

# Auto-detect port if not specified
if [ -z "$PORT" ] && [ "$COMPILE_ONLY" = false ]; then
    echo -e "${YELLOW}Detecting ESP32 board...${NC}"
    PORT=$(find_port)
    echo -e "${GREEN}Found board on port: ${PORT}${NC}"
fi

# Compile
echo -e "${YELLOW}Compiling sketch: ${SKETCH_NAME}${NC}"
arduino-cli compile --fqbn "${BOARD_FQBN}" "${SKETCH_PATH}"

if [ $? -ne 0 ]; then
    echo -e "${RED}Compilation failed${NC}"
    exit 1
fi

echo -e "${GREEN}Compilation successful${NC}"

# Upload if not compile-only
if [ "$COMPILE_ONLY" = false ]; then
    echo -e "${YELLOW}Uploading to ESP32 on ${PORT}...${NC}"
    arduino-cli upload -p "${PORT}" --fqbn "${BOARD_FQBN}" "${SKETCH_PATH}"
    
    if [ $? -ne 0 ]; then
        echo -e "${RED}Upload failed${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}Upload successful!${NC}"
fi

