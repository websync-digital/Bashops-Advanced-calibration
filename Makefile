.PHONY: test lint syntax run diagnostics

syntax:
	bash -n bin/*.sh lib/*.sh tests/*.sh

test: syntax
	bash tests/test_monitor.sh

lint:
	shellcheck bin/*.sh lib/*.sh tests/*.sh

run:
	./bin/monitor.sh --once

diagnostics:
	./bin/diagnostics.sh
