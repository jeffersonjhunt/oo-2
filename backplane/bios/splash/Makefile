# The boot splash's image (README.md). splash.bin is committed, so the BIOS builds with cc65 alone; run `make` here
# after changing the logo, the stamp or the motion, then `make` in .. for the BIOS. Needs python3 with numpy and
# Pillow, and the stamp's font in fonts/ (README.md). `make preview` also needs ffmpeg.

splash.bin: splashgen.py stamp.py OOE_Logo_WHT_1920-1080.png $(wildcard fonts/*.TTF)
	python3 splashgen.py OOE_Logo_WHT_1920-1080.png

# preview/splash.mp4: the image drawn by the reference model (splashgen.Rom), silent. Not committed.
preview: splash.bin
	python3 render.py splash.bin preview

.PHONY: preview
