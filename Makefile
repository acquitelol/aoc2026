DAY ?= 01
DAYS ?=
REBUILD ?=

default: day

run: solutions/run.le
	@ellec solutions/run.le -o solutions/run -z -O3 --silent -r

all: run
	solutions/run

day: run
	solutions/run $(DAY)

.PHONY: clean
clean:
	rm -f solutions/run