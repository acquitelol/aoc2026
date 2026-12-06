DAY ?= 01

default: day

solutions/run: solutions/run.le
	@ellec solutions/run.le -o solutions/run -z -O3 -Wall -r

time: solutions/run
	solutions/run $(DAY)

time-all: solutions/run
	solutions/run all

day: solutions/run
	solutions/run $(DAY) 1

all: solutions/run
	solutions/run all 1
	
.PHONY: clean
clean:
	rm -f solutions/run