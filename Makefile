BLOOD ?= $(or $(wildcard $(HOME)/.blood/toolchains/v0.0.23/blood),blood)
SIGN ?= -
APP := dist/Vena.app
ICON := dist/Vena.iconset
SOURCES := $(filter-out %_tests.blood,$(wildcard src/*.blood))

.PHONY: app verify test preview
app: vena dist/Vena.icns macos/Info.plist
	mkdir -p $(APP)/Contents/MacOS $(APP)/Contents/Resources
	cp macos/Info.plist $(APP)/Contents/
	cp dist/Vena.icns $(APP)/Contents/Resources/
	cp vena $(APP)/Contents/MacOS/Vena
	codesign --force --timestamp=none --sign "$(SIGN)" $(APP)
	$(MAKE) verify

vena: package.blood $(SOURCES)
	$(BLOOD) build --release -o $@

dist/Vena.icns: macos/Vena.svg
	mkdir -p $(ICON)
	sips -s format png $< --out dist/Vena.png >/dev/null
	for n in 16 32 128 256 512; do \
	  sips -z $$n $$n dist/Vena.png --out $(ICON)/icon_$${n}x$$n.png >/dev/null && \
	  sips -z $$((2*n)) $$((2*n)) dist/Vena.png --out $(ICON)/icon_$${n}x$$n@2x.png >/dev/null || exit 1; \
	done
	iconutil -c icns $(ICON) -o $@

verify:
	plutil -lint $(APP)/Contents/Info.plist
	codesign --verify --strict --verbose=2 $(APP)

test:
	$(BLOOD) test
	$(BLOOD) check
	$(BLOOD) lint

preview: vena
	./vena --preview
