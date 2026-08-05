PYTHON ?= python3
TARGET ?= all
.PHONY: generate check test clean

generate:
	$(PYTHON) tools/generate.py
check:
	$(PYTHON) tools/check_data.py

test: check generate
	$(PYTHON) run.py $(TARGET)
clean:
	rm -rf build rtl/generated sim/generated
