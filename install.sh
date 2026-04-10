#!/bin/bash
# Desktop Companion Widget - Automated Installation Script
# For Arch Linux with EWW

set -e

echo "╔══════════════════════════════════════════════════════╗"
echo "║   DESKTOP COMPANION WIDGET INSTALLER                 ║"
echo "║   Always-on AI companion for your desktop            ║"
echo "╚══════════════════════════════════════════════════════╝"
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Installation directory
INSTALL_DIR="$HOME/.config/eww/companion"
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo -e "${BLUE}[INFO]${NC} Installation directory: $INSTALL_DIR"
echo -e "${BLUE}[INFO]${NC} Source directory: $SOURCE_DIR"
echo ""

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
echo -e "${YELLOW}[1/6]${NC} Checking prerequisites..."

if ! command_exists eww; then
    echo -e "${RED}[ERROR]${NC} EWW is not installed!"
    echo "Install EWW first:"
    echo "  yay -S eww"
    echo "  # or"
    echo "  paru -S eww"
    exit 1
else
    echo -e "${GREEN}[OK]${NC} EWW is installed"
fi

if ! command_exists python3; then
    echo -e "${RED}[ERROR]${NC} Python 3 is not installed!"
    echo "Install Python:"
    echo "  sudo pacman -S python"
    exit 1
else
    echo -e "${GREEN}[OK]${NC} Python 3 is installed"
fi

if ! command_exists notify-send; then
    echo -e "${YELLOW}[WARN]${NC} notify-send not found. Installing dunst..."
    sudo pacman -S --noconfirm dunst
else
    echo -e "${GREEN}[OK]${NC} Notification system is available"
fi

echo ""

# Create directory structure
echo -e "${YELLOW}[2/6]${NC} Creating directory structure..."
mkdir -p "$INSTALL_DIR"/{characters,state}
echo -e "${GREEN}[OK]${NC} Directories created"
echo ""

# Copy main files
echo -e "${YELLOW}[3/6]${NC} Installing main files..."

# Check if we're in the source directory
if [ -f "$SOURCE_DIR/eww.yuck" ]; then
    cp "$SOURCE_DIR/eww.yuck" "$INSTALL_DIR/"
    cp "$SOURCE_DIR/eww.scss" "$INSTALL_DIR/"
    cp "$SOURCE_DIR/companion.sh" "$INSTALL_DIR/"
    cp "$SOURCE_DIR/emotions.py" "$INSTALL_DIR/"
    
    echo -e "${GREEN}[OK]${NC} Main files installed"
else
    echo -e "${RED}[ERROR]${NC} Source files not found in $SOURCE_DIR"
    echo "Make sure you're running this script from the companion_widget directory"
    exit 1
fi
echo ""

# Copy character configs
echo -e "${YELLOW}[4/6]${NC} Installing character configurations..."
if [ -d "$SOURCE_DIR/characters" ]; then
    cp "$SOURCE_DIR/characters"/*.conf "$INSTALL_DIR/characters/"
    echo -e "${GREEN}[OK]${NC} Character configs installed"
else
    echo -e "${RED}[ERROR]${NC} Characters directory not found"
    exit 1
fi
echo ""

# Set permissions
echo -e "${YELLOW}[5/6]${NC} Setting permissions..."
chmod +x "$INSTALL_DIR/companion.sh"
chmod +x "$INSTALL_DIR/emotions.py"
chmod +x "$INSTALL_DIR/characters"/*.conf
echo -e "${GREEN}[OK]${NC} Permissions set"
echo ""

# Test installation
echo -e "${YELLOW}[6/6]${NC} Testing installation..."

# Test Python script
if python3 "$INSTALL_DIR/emotions.py" get sera love > /dev/null 2>&1; then
    echo -e "${GREEN}[OK]${NC} Emotion engine working"
else
    echo -e "${RED}[ERROR]${NC} Emotion engine test failed"
    exit 1
fi

# Test bash script
if bash "$INSTALL_DIR/companion.sh" get current_char > /dev/null 2>&1; then
    echo -e "${GREEN}[OK]${NC} Controller script working"
else
    echo -e "${RED}[ERROR]${NC} Controller script test failed"
    exit 1
fi
echo ""

# Installation complete
echo "╔══════════════════════════════════════════════════════╗"
echo "║   INSTALLATION COMPLETE!                             ║"
echo "╚══════════════════════════════════════════════════════╝"
echo ""
echo -e "${GREEN}[SUCCESS]${NC} Desktop Companion Widget installed successfully!"
echo ""
echo "NEXT STEPS:"
echo ""
echo "1. Start the widget manually:"
echo "   ${BLUE}eww open companion${NC}"
echo ""
echo "2. Or start EWW daemon first:"
echo "   ${BLUE}eww daemon${NC}"
echo "   ${BLUE}eww open companion${NC}"
echo ""
echo "Enjoy your new desktop companion!"
