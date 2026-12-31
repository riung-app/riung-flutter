# Maintainer tasks.
#
#   make check     format check, analyzer and tests
#   make latest    the last released version
#   make dry-run   validate the package for pub.dev; uploads nothing
#   make release   check, dry-run, push main, tag the version of pubspec.yaml, push the tag
#   make publish   upload the released version to pub.dev (asks for confirmation)
#
# To release: raise `version:` in pubspec.yaml, add a `## <version>` entry to
# CHANGELOG.md, commit, then run `make release` and `make publish`.
#
# Both steps are permanent. Never move or delete a tag, and a version on
# pub.dev cannot be deleted or uploaded twice; fix a bad release with the next
# version.

VERSION := $(shell awk '/^version:/ {print $$2}' pubspec.yaml)
TAG := v$(VERSION)

.PHONY: check latest dry-run release publish

check:
	dart format --output=none --set-exit-if-changed lib test example/lib
	flutter analyze
	flutter test

latest:
	@git describe --tags --abbrev=0

dry-run:
	dart pub publish --dry-run

release:
	@test "$$(git branch --show-current)" = main || { echo "release from main only"; exit 1; }
	@test -z "$$(git status --porcelain)" || { echo "commit your changes first"; exit 1; }
	@! git rev-parse -q --verify "refs/tags/$(TAG)" >/dev/null || { echo "$(TAG) already exists: raise version in pubspec.yaml"; exit 1; }
	@grep -q "^## $(VERSION)$$" CHANGELOG.md || { echo "add a '## $(VERSION)' entry to CHANGELOG.md"; exit 1; }
	@$(MAKE) check dry-run
	git push origin main
	git tag $(TAG)
	git push origin $(TAG)

publish:
	@test -z "$$(git status --porcelain)" || { echo "commit your changes first"; exit 1; }
	@test "$$(git rev-parse -q --verify 'refs/tags/$(TAG)^{commit}')" = "$$(git rev-parse HEAD)" || { echo "HEAD is not $(TAG): run 'make release' first"; exit 1; }
	dart pub publish
