# Vyron compiler Makefile
CC ?= cc
CFLAGS ?= -O2 -std=c11 -Wall -Wextra -Wno-unused-parameter
SRC := $(wildcard compiler/src/*.c)
HDR := $(wildcard compiler/src/*.h runtime/*.h)

all: compiler/src/runtime_embed.h vyron

vyron: $(SRC) $(HDR)
	$(CC) $(CFLAGS) $(SRC) -o $@ -lm

compiler/src/runtime_embed.h: runtime/vyron_rt.h tools/embed_runtime.py
	python3 tools/embed_runtime.py

test: vyron
	sh tests/run_tests.sh

clean:
	rm -f vyron compiler/src/runtime_embed.h

.PHONY: all test clean
