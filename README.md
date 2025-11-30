# Font Converter for Adafruit GFX Library

This tool converts TrueType (.ttf) and OpenType (.otf) fonts into header files compatible with the [Adafruit GFX Library](https://github.com/adafruit/Adafruit-GFX-Library).

## About Adafruit GFX Library

The [Adafruit GFX Library](https://github.com/adafruit/Adafruit-GFX-Library) is a graphics library for Arduino-compatible microcontrollers that provides a common set of graphics primitives (points, lines, circles, etc.) for displays. This font converter tool allows you to create custom fonts for use with the library.

**Official Adafruit Resources:**
- [Adafruit GFX Library GitHub](https://github.com/adafruit/Adafruit-GFX-Library)
- [Using Fonts Tutorial](https://learn.adafruit.com/adafruit-gfx-graphics-library/using-fonts)
- [Adafruit Learning System](https://learn.adafruit.com/)

## Prerequisites

### macOS

1. **Install FreeType** (required for font rendering):
   ```bash
   brew install freetype
   ```

2. **Install Xcode Command Line Tools** (if not already installed):
   ```bash
   xcode-select --install
   ```

### Linux

```bash
sudo apt-get install libfreetype6-dev  # Debian/Ubuntu
# or
sudo yum install freetype-devel        # CentOS/RHEL
```

### Windows

For Windows setup, you'll need to install MinGW and FreeType. The process is similar to macOS/Linux but requires MinGW-specific paths. Refer to the Adafruit GFX Library repository for Windows-specific instructions.

## Building the Font Converter

```bash
make clean
make
```

This will create the `fontconvert` executable in the current directory.

## Usage

### Method 1: Direct Command Line

```bash
./fontconvert /path/to/font.ttf 12 > ./Fonts/YourFont12pt7b.h
```

**Parameters:**
- `fontfile`: Path to your TrueType/OpenType font file
- `size`: Font size in points (e.g., 9, 12, 18, 24, 60)
- `[first]` (optional): First ASCII character code (default: 32 = space)
- `[last]` (optional): Last ASCII character code (default: 126 = ~)

**Examples:**
```bash
# Convert Arial at 18pt (standard ASCII: 32-126)
./fontconvert ~/Library/Fonts/Arial.ttf 18 > ./Fonts/Arial18pt7b.h

# Convert with extended ASCII (32-255)
./fontconvert ~/Library/Fonts/Arial.ttf 12 32 255 > ./Fonts/Arial12pt8b.h

# Convert only numbers (48-57)
./fontconvert ~/Library/Fonts/Arial.ttf 24 48 57 > ./Fonts/Arial24pt7b.h
```

### Method 2: Using the Shell Script (Recommended)

Edit `convert_font.sh` and customize the variables:

```bash
# Edit these variables in convert_font.sh
FONT_FILE="~/Library/Fonts/YourFont.ttf"
FONT_SIZES=(12 18 24)
FIRST_CHAR=32
LAST_CHAR=126
OUTPUT_DIR="./Fonts"
```

Then run:
```bash
./convert_font.sh
```

## Using Fonts in Your Arduino Code

### 1. Include the Font Header

```cpp
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>  // or your display library
#include "Fonts/YourFont12pt7b.h"  // Include your converted font
```

### 2. Set the Font

```cpp
Adafruit_SSD1306 display(128, 64, &Wire);

void setup() {
  display.begin(SSD1306_SWITCHCAPVCC, 0x3C);
  display.setFont(&YourFont12pt7b);  // Use your font
  display.setTextColor(SSD1306_WHITE);
}
```

### 3. Print Text

```cpp
void loop() {
  display.clearDisplay();
  display.setCursor(0, 20);
  display.print("Hello World!");
  display.display();
  delay(1000);
}
```

## Special Characters (Extended ASCII)

When using extended ASCII fonts (characters 128-255), you must use byte values directly instead of UTF-8 characters.

### Degree Symbol Example

```cpp
// ❌ WRONG - Will print "Å°" (UTF-8 encoding issue)
display.print("25°C");

// ✅ CORRECT - Use byte value directly
display.print("25\xB0C");  // \xB0 = 176 = degree symbol
// or
display.print("25");
display.print((char)176);  // 176 = 0xB0
display.print("C");
```

### Common Special Characters

| Character | Code | Hex | Usage |
|-----------|------|-----|-------|
| ° (degree) | 176 | 0xB0 | `"\xB0"` or `(char)176` |
| ± (plus-minus) | 177 | 0xB1 | `"\xB1"` or `(char)177` |
| ² (superscript 2) | 178 | 0xB2 | `"\xB2"` or `(char)178` |
| ³ (superscript 3) | 179 | 0xB3 | `"\xB3"` or `(char)179` |
| µ (micro) | 181 | 0xB5 | `"\xB5"` or `(char)181` |
| ½ (one half) | 189 | 0xBD | `"\xBD"` or `(char)189` |

### Helper Functions

```cpp
// Define constants for special characters
#define DEGREE "\xB0"
#define PLUS_MINUS "\xB1"
#define MICRO "\xB5"

// Usage
display.print("Temperature: 25" DEGREE "C");
display.print("20" PLUS_MINUS "2" DEGREE "C");
```

## Complete Example

```cpp
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>
#include "Fonts/Arial12pt7b.h"

#define DEGREE "\xB0"

Adafruit_SSD1306 display(128, 64, &Wire);

void setup() {
  Serial.begin(9600);
  
  if(!display.begin(SSD1306_SWITCHCAPVCC, 0x3C)) {
    Serial.println(F("SSD1306 allocation failed"));
    for(;;);
  }
  
  display.clearDisplay();
  display.setFont(&Arial12pt7b);
  display.setTextColor(SSD1306_WHITE);
  display.setTextSize(1);
}

void loop() {
  display.clearDisplay();
  
  // Title
  display.setCursor(0, 20);
  display.print("Weather");
  
  // Temperature with degree symbol
  display.setCursor(0, 45);
  display.print("25" DEGREE "C");
  
  // Humidity
  display.setCursor(0, 60);
  display.print("Humidity: 65%");
  
  display.display();
  delay(2000);
}
```

## Font Naming Convention

The converter automatically names fonts based on:
- Font filename
- Point size
- Character range (7b = 7-bit ASCII 32-126, 8b = 8-bit extended ASCII 32-255)

Example: `Arial12pt7b.h` contains:
- Font name: `Arial`
- Size: `12pt`
- Range: `7b` (7-bit ASCII)

## Finding Fonts

### macOS
- System fonts: `/Library/Fonts/` or `/System/Library/Fonts/`
- User fonts: `~/Library/Fonts/`

### Linux
- System fonts: `/usr/share/fonts/`
- User fonts: `~/.fonts/`

### Windows
- System fonts: `C:\Windows\Fonts\`

## Alternative: BDF Font Converter

If you have BDF (Bitmap Distribution Format) font files, use the Python script:

```bash
python3 bdf2adafruit.py yourfont.bdf > ./Fonts/output.h
```

## Troubleshooting

### "FreeType not found" error
- **macOS**: `brew install freetype`
- **Linux**: Install `libfreetype6-dev` or `freetype-devel`
- **Windows**: See Windows setup instructions

### "ft2build.h not found" error
Update the Makefile with the correct FreeType include path for your system.

### Font displays incorrectly
- Ensure you're using the correct font name (check the generated `.h` file)
- Verify the font range matches your character usage (7b vs 8b)
- For special characters, use byte values instead of UTF-8 characters

### Build fails
- Ensure Xcode Command Line Tools are installed (macOS)
- Verify FreeType is properly installed
- Check that `gfxfont.h` exists in the same directory as `fontconvert.c`

## References

- [Adafruit GFX Library](https://github.com/adafruit/Adafruit-GFX-Library) - Main graphics library
- [Using Fonts Tutorial](https://learn.adafruit.com/adafruit-gfx-graphics-library/using-fonts) - Official Adafruit tutorial
- [Adafruit Learning System](https://learn.adafruit.com/) - More tutorials and guides
- [FreeType Project](https://www.freetype.org/) - Font rendering library

## License

This font converter tool is part of the Adafruit GFX Library project. Please refer to the main repository for license information.

