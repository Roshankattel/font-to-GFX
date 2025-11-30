all: fontconvert

CC     = gcc
CFLAGS = -Wall -I/opt/homebrew/opt/freetype/include/freetype2 -I/usr/local/include/freetype2 -I/usr/include/freetype2 -I/usr/include
LIBS   = -L/opt/homebrew/opt/freetype/lib -lfreetype

fontconvert: fontconvert.c
	$(CC) $(CFLAGS) $< $(LIBS) -o $@
	strip $@

clean:
	rm -f fontconvert
