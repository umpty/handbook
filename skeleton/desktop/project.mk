app := Example
binary := example

.PHONY: bundle

bundle:
	if [ "$$(uname)" = Darwin ]; then $(MAKE) bundle-macos; fi

.PHONY: bundle-macos

bundle-macos: contents := target/bundle/$(app).app/Contents
bundle-macos: notices
	for target in aarch64-apple-darwin x86_64-apple-darwin; do rustup target add $$target && cargo build --release --locked --target $$target || exit 1; done
	rm -rf target/bundle
	mkdir -p "$(contents)/MacOS" "$(contents)/Resources" dist
	lipo -create -output "$(contents)/MacOS/$(binary)" target/aarch64-apple-darwin/release/$(binary) target/x86_64-apple-darwin/release/$(binary)
	cp packaging/Info.plist "$(contents)/Info.plist"
	cp packaging/icon.icns "$(contents)/Resources/icon.icns"
	cp LICENSE NOTICES "$(contents)/Resources/"
	plutil -replace CFBundleShortVersionString -string "$(VERSION)" "$(contents)/Info.plist"
	plutil -replace CFBundleVersion -string "$(VERSION)" "$(contents)/Info.plist"
	plutil -lint "$(contents)/Info.plist"
	codesign --force --options runtime --sign - "target/bundle/$(app).app"
	codesign --verify --strict "target/bundle/$(app).app"
	ln -s /Applications target/bundle/Applications
	hdiutil create -quiet -ov -volname "$(app)" -srcfolder target/bundle -format ULFO "dist/$(binary)-v$(VERSION)-macos.dmg"
