DAY ?= 01
DAYS ?=

default: day

solutions/run: solutions/run.le
	@ellec solutions/run.le -o solutions/run -z -O3 --silent -r

all: solutions/run
	solutions/run

day: solutions/run
	solutions/run $(DAY)

.PHONY: clean
clean:
	rm -f solutions/run