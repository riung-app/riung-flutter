# Maintainer tasks.
#
#   make check     format check, analyzer and tests
#   make latest    the last released version
#   make release   check, push main, tag the version of pubspec.yaml, push the tag
#
# To release: raise `version:` in pubspec.yaml, add a `## <version>` entry to
# CHANGELOG.md, commit, then run `make release`. Partners pin the tag as a git
# `ref:`, so never move or delete a tag; fix a bad release with the next version.

VERSION := $(shell awk '/^version:/ {print $$2}' pubspec.yaml)
TAG := v$(VERSION)

.PHONY: check latest release

check:
	dart format --output=none --set-exit-if-changed lib test example/lib
	flutter analyze
	flutter test

latest:
	@git describe --tags --abbrev=0

release:
	@test "$$(git branch --show-current)" = main || { echo "release from main only"; exit 1; }
	@test -z "$$(git status --porcelain)" || { echo "commit your changes first"; exit 1; }
	@! git rev-parse -q --verify "refs/tags/$(TAG)" >/dev/null || { echo "$(TAG) already exists: raise version in pubspec.yaml"; exit 1; }
	@grep -q "^## $(VERSION)$$" CHANGELOG.md || { echo "add a '## $(VERSION)' entry to CHANGELOG.md"; exit 1; }
	@$(MAKE) check
	git push origin main
	git tag $(TAG)
	git push origin $(TAG)
