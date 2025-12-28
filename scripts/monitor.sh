#!/bin/bash
# Serial monitor script for ESP32 Hub Indicator

set -e

# Configuration (ESP32 typically uses 115200)
DEFAULT_BAUD=115200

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
        exit 1
    fi
    echo "$port"
}

# Parse command line arguments
PORT=""
BAUD="${DEFAULT_BAUD}"

while [[ $# -gt 0 ]]; do
    case $1 in
        -p|--port)
            PORT="$2"
            shift 2
            ;;
        -b|--baud)
            BAUD="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  -p, --port PORT        Specify port (auto-detect if not provided)"
            echo "  -b, --baud RATE        Baud rate (default: 115200)"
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
if [ -z "$PORT" ]; then
    echo -e "${YELLOW}Detecting ESP32 board...${NC}"
    PORT=$(find_port)
    echo -e "${GREEN}Found board on port: ${PORT}${NC}"
fi

echo -e "${GREEN}Opening serial monitor on ${PORT} at ${BAUD} baud${NC}"
echo -e "${YELLOW}Press Ctrl+C to exit${NC}"
echo ""

arduino-cli monitor -p "${PORT}" -c baudrate="${BAUD}"

