DAY ?= 01
DAYS ?=
REBUILD ?=

default: day

run: run.le
	@ellec run.le -o run -z -O3 --silent -r

all: run
	./run

day: run
	./run $(DAY)
    
.PHONY: clean
clean:
	rm -f $(DAY)/solution