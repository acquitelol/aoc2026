DAY ?= 01

default: day

solutions/all.le:
	@ellec solutions/all.le -o solutions/all

all: solutions/all.le
	solutions/all

day: solutions/$(DAY)/solution
	@solutions/$(DAY)/solution

solutions/$(DAY)/solution: solutions/$(DAY)/solution.le
	@ellec solutions/$(DAY)/solution.le -o solutions/$(DAY)/solution -z -O3 --silent -r

time:
	hyperfine --warmup 100 'solutions/$(DAY)/solution' -i -N

time-all: solutions/all.le
	hyperfine --warmup 100 'solutions/all' -i -N

.PHONY: clean
clean:
	rm -f $(DAY)/solution