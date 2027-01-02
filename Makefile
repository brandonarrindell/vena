BLOOD ?= $(or $(wildcard $(HOME)/.blood/toolchains/v0.0.30/blood),blood)
SIGN ?= -
APP := dist/Vena.app
ICON := dist/Vena.iconset
SOURCES := $(filter-out %_tests.blood,$(wildcard src/*.blood))

.PHONY: app verify test preview
app: vena macos/Info.plist
	mkdir -p $(APP)/Contents/MacOS $(APP)/Contents/Resources
	cp macos/Info.plist $(APP)/Contents/
ifneq ($(shell xcrun --find ictool 2>/dev/null),)
	xcrun actool macos/Vena.icon --platform macosx --target-device mac \
	  --minimum-deployment-target 15.0 --app-icon Vena \
	  --output-partial-info-plist dist/icon.plist --compile $(APP)/Contents/Resources
	plutil -insert CFBundleIconName -string Vena $(APP)/Contents/Info.plist
else
	$(MAKE) dist/Vena.icns
	rm -f $(APP)/Contents/Resources/Assets.car
	cp dist/Vena.icns $(APP)/Contents/Resources/
endif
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
