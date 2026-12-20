.PHONY: app universal run install icon previews clean

app:
	@scripts/build-app.sh

universal:
	@UNIVERSAL=1 scripts/build-app.sh

run: app
	open build/NoTouchy.app

install: app
	rm -rf /Applications/NoTouchy.app
	cp -R build/NoTouchy.app /Applications/
	@echo "✓ installed to /Applications/NoTouchy.app"

icon:
	@scripts/make-icon.sh

previews: app
	build/NoTouchy.app/Contents/MacOS/NoTouchy --render-previews docs -lockMode keyboard -lifetimeAbsorbed 12480 -sounds YES

clean:
	rm -rf .build build
