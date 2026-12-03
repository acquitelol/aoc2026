DAY ?= 01
DAYS ?=

default: day

solutions/all: solutions/all.le
	@ellec solutions/all.le -o solutions/all

all: solutions/all
	solutions/all $(DAYS)

day: solutions/$(DAY)/solution
	@solutions/$(DAY)/solution

solutions/$(DAY)/solution: solutions/$(DAY)/solution.le
	@ellec solutions/$(DAY)/solution.le -o solutions/$(DAY)/solution -z -O3 --silent -r

time:
	hyperfine --warmup 100 'solutions/$(DAY)/solution' -i -N

time-all: solutions/all.le
	hyperfine --warmup 100 'solutions/all $(DAYS)' -i -N

.PHONY: clean
clean:
	rm -f $(DAY)/solution