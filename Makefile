ODIN ?= odin

.PHONY: all next list test review stats doctor labs projects clean

all:
	./koans

test: all

next:
	./koans next

list:
	./koans list

review:
	./koans review

stats:
	./koans stats

doctor:
	./koans doctor

labs:
	./koans labs

projects:
	./koans projects

clean:
	rm -rf .koans-build
	rm -rf labs/*/build
	rm -f labs/05_foreign/adder.o
	rm -f labs/06_stb_image/stb_demo.png
	rm -f labs/07_miniaudio/koans_tone.wav
