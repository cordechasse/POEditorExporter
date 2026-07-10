.PHONY : release

VERSION_FILE := Sources/POEditor/Version.swift
VERSION := $(shell git describe --tags --always --dirty)

#release the app
release:
	@echo 'let poeditorVersion = "$(VERSION)"' > $(VERSION_FILE)
	@trap 'git checkout -- $(VERSION_FILE)' EXIT; \
		swift build --configuration release && \
		mkdir -p /usr/local/bin && \
		rm -f /usr/local/bin/poeditor && \
		cp .build/release/poeditor /usr/local/bin/poeditor
