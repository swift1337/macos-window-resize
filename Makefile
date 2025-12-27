help: ## List of commands
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

build: ## Build the binary
	@mkdir -p bin
	swiftc -o bin/window-resize main.swift

clean: ## Clean build path
	rm -rf bin/*

install: build ## Install the binary to the system
	@mkdir -p ${HOME}/.local/bin
	@cp ./bin/window-resize ${HOME}/.local/bin/window-resize
	@echo "Binary installed to ${HOME}/.local/bin/window-resize"

.PHONY: help build clean install

