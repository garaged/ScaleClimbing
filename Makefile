SHELL := /bin/bash

.PHONY: help check ci test smoke specs docs architecture security clean manual-m0 manual-m1 manual-m2 manual-m3 manual-m4 manual-m5 manual-m6 manual-m7 manual-m8 manual-m9 manual-m10 manual-m11 manual-m12 manual-m13 manual-m14 manual-m15 manual-m16 manual-m17 manual-m18 manual-m19 manual-m20 manual-m21 manual-m22 manual-m23 manual-m24 manual-guitar-foundation ios-build ios-ui-test ios-release-build
help:
	@echo "ScaleClimbing: make check | make ios-build | make ios-release-build | make ios-ui-test | make manual-m23"

check: specs docs architecture security test smoke
ci: check
test:
	swift test
smoke:
	swift run scaleclimbing-smoke
specs:
	./scripts/check-openspec.sh
docs:
	./scripts/check-docs.sh
architecture:
	./scripts/check-architecture.sh
security:
	./scripts/check-security-baseline.sh

ios-build:
	xcodebuild -project Apps/iOS/ScaleClimbing.xcodeproj -scheme ScaleClimbing -configuration Debug -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
ios-ui-test:
	bash scripts/run-ios-ui-tests.sh

# Compiles the shipping configuration without signing or contacting Apple services.
ios-release-build:
	xcodebuild -project Apps/iOS/ScaleClimbing.xcodeproj -scheme ScaleClimbing -configuration Release -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build

manual-m4:
	@cat docs/engineering/manual-testing-m4.md
manual-m5:
	@cat docs/engineering/manual-testing-m5.md
manual-m6:
	@cat docs/engineering/manual-testing-m6.md
manual-m7:
	@cat docs/engineering/manual-testing-m7.md
manual-m8:
	@cat docs/engineering/manual-testing-m8.md
manual-m9:
	@cat docs/engineering/manual-testing-m9.md
manual-m10:
	@cat docs/engineering/manual-testing-m10.md
manual-m11:
	@cat docs/engineering/manual-testing-m11.md
manual-m12:
	@cat docs/engineering/manual-testing-m12.md
manual-m13:
	@cat docs/engineering/manual-testing-m13.md
manual-m14:
	@cat docs/engineering/manual-testing-m14.md
manual-m15:
	@cat docs/engineering/manual-testing-m15.md
manual-m16:
	@cat docs/engineering/manual-testing-m16.md
manual-m17:
	@cat docs/engineering/manual-testing-m17.md
manual-m18:
	@cat docs/engineering/manual-testing-m18.md
manual-m19:
	@cat docs/engineering/manual-testing-m19.md
manual-m20:
	@cat docs/engineering/manual-testing-m20.md
manual-m21:
	@cat docs/engineering/manual-testing-m21.md
manual-m22:
	@cat docs/engineering/manual-testing-m22.md
manual-guitar-foundation: manual-m18 manual-m19 manual-m20 manual-m21 manual-m22
manual-m23:
	@cat docs/engineering/manual-testing-m23.md
manual-m24:
	@cat docs/engineering/manual-testing-m24.md

manual-m0:
	@cat docs/engineering/manual-testing.md
manual-m1:
	@cat docs/engineering/manual-testing-m1.md
manual-m2:
	@cat docs/engineering/manual-testing-m2.md
manual-m3:
	@cat docs/engineering/manual-testing-m3.md
clean:
	rm -rf .build
