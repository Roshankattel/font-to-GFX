#!/bin/bash

# ============================================================================
# Font Converter Script for Adafruit GFX Library
# ============================================================================
# This script converts TrueType fonts (.ttf) to Adafruit GFX format
# 
# EDIT THE VARIABLES BELOW TO CUSTOMIZE:
# ============================================================================

# Path to the fontconvert executable (relative to this script's location)
FONTCONVERT="./fontconvert"

# Path to your font file (edit this to point to your .ttf file)
# Examples:
#   FONT_FILE="~/Library/Fonts/Arial.ttf"
#   FONT_FILE="~/Downloads/myfont.ttf"
#   FONT_FILE="/System/Library/Fonts/Helvetica.ttc"
FONT_FILE="HelveticaNeueLight.otf"

# Font sizes to generate (you can add or remove sizes)
# Examples: (9 12 18 24) or (10 14 16 20 24) or (12)
FONT_SIZES=(12 18 24 )

# Output directory (where the .h files will be saved)
OUTPUT_DIR="./Fonts"

# First ASCII character to include (default: 32 = space)
FIRST_CHAR=48

# Last ASCII character to include (default: 126 = ~)
LAST_CHAR=255

# ============================================================================
# ADVANCED OPTIONS (usually don't need to change these)
# ============================================================================

# Custom output filename (leave empty to auto-generate from font filename)
# If empty, filename will be generated from the font file name
CUSTOM_OUTPUT_NAME="HelveticaNeueLight"

# ============================================================================
# SCRIPT CODE (you probably don't need to edit below this line)
# ============================================================================

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored messages
print_error() {
    echo -e "${RED}ERROR:${NC} $1"
}

print_success() {
    echo -e "${GREEN}SUCCESS:${NC} $1"
}

print_info() {
    echo -e "${YELLOW}INFO:${NC} $1"
}

# Check if fontconvert exists
if [ ! -f "$FONTCONVERT" ]; then
    print_error "fontconvert executable not found at: $FONTCONVERT"
    print_info "Make sure you're running this script from the fontconvert directory"
    print_info "Or run 'make' to build the font converter first"
    exit 1
fi

# Check if font file is specified
if [ -z "$FONT_FILE" ]; then
    print_error "FONT_FILE is not set!"
    print_info "Please edit this script and set FONT_FILE to point to your .ttf font file"
    exit 1
fi

# Expand ~ in path
FONT_FILE="${FONT_FILE/#\~/$HOME}"

# Check if font file exists
if [ ! -f "$FONT_FILE" ]; then
    print_error "Font file not found: $FONT_FILE"
    exit 1
fi

# Create output directory if it doesn't exist
mkdir -p "$OUTPUT_DIR"

# Generate output filename if not custom
if [ -z "$CUSTOM_OUTPUT_NAME" ]; then
    # Extract filename without path and extension
    FONT_BASENAME=$(basename "$FONT_FILE" .ttf)
    FONT_BASENAME=$(basename "$FONT_BASENAME" .TTF)
    # Replace spaces and special chars with underscores
    FONT_BASENAME=$(echo "$FONT_BASENAME" | sed 's/[^a-zA-Z0-9]/_/g')
else
    FONT_BASENAME="$CUSTOM_OUTPUT_NAME"
fi

print_info "Converting font: $(basename "$FONT_FILE")"
print_info "Output directory: $OUTPUT_DIR"
echo ""

# Convert font for each size
for SIZE in "${FONT_SIZES[@]}"; do
    OUTPUT_FILE="$OUTPUT_DIR/${FONT_BASENAME}${SIZE}pt7b.h"
    
    print_info "Generating ${SIZE}pt font..."
    
    # Build the command
    if [ "$FIRST_CHAR" != "32" ] || [ "$LAST_CHAR" != "126" ]; then
        # Custom character range
        "$FONTCONVERT" "$FONT_FILE" "$SIZE" "$FIRST_CHAR" "$LAST_CHAR" > "$OUTPUT_FILE"
    else
        # Default character range
        "$FONTCONVERT" "$FONT_FILE" "$SIZE" > "$OUTPUT_FILE"
    fi
    
    if [ $? -eq 0 ]; then
        print_success "Created: $OUTPUT_FILE"
    else
        print_error "Failed to create: $OUTPUT_FILE"
    fi
    echo ""
done

print_success "Font conversion complete!"
print_info "Generated files are in: $OUTPUT_DIR"

