.PHONY: build run check verify widget
build:
	@echo 'no build needed'
run:
	python3 src/main.py
check: build verify widget
verify:
	python3 scripts/verify_text.py
widget:
	python3 scripts/widget_assert.py || (code=$$?; if [ $$code -eq 77 ]; then echo 'widget tests skipped (no DISPLAY)'; exit 0; else exit $$code; fi)
