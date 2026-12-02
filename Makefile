# Shortcuts for the course.  Run `make` to list them.

SWIPL ?= swipl
SOLUTIONS := $(sort $(wildcard lessons/*/solutions.pl))
SQL_FILES := $(sort $(wildcard lessons/*/queries.sql))

.PHONY: help test check sql book

help:
	@echo "make test              check every lesson's reference solutions"
	@echo "make check L=03-joins  check your own exercises for one lesson"
	@echo "make sql               run every queries.sql against a fresh SQLite village"
	@echo "make book              preview the course website at http://127.0.0.1:8000"

test:
	@failed=0; \
	for f in $(SOLUTIONS); do \
	    printf '%-40s ' "$$f"; \
	    if $(SWIPL) -g run_tests -t halt "$$f" </dev/null >/dev/null 2>&1; \
	    then echo ok; else echo FAILED; failed=1; fi; \
	done; \
	exit $$failed

check:
	@test -n "$(L)" || { echo "usage: make check L=01-facts"; exit 2; }
	@$(SWIPL) -g run_tests -t halt lessons/$(L)/exercises.pl </dev/null

# Each lesson gets a fresh database, so lessons cannot affect each other.
sql:
	@tmp=$$(mktemp -d); failed=0; \
	for f in $(SQL_FILES); do \
	    printf '%-40s ' "$$f"; \
	    rm -f "$$tmp/village.db"; \
	    if sqlite3 -bail "$$tmp/village.db" ".read village/village.sql" ".read $$f" >/dev/null; \
	    then echo ok; else echo FAILED; failed=1; fi; \
	done; \
	rm -rf "$$tmp"; \
	exit $$failed

# The same build as .github/workflows/book.yml, served locally with live reload.
book:
	@command -v mkdocs >/dev/null || { echo "first: pip install -r book/requirements.txt"; exit 2; }
	@NO_MKDOCS_2_WARNING=1 mkdocs serve
