build:
	mkdir -p bin
	swiftc -o bin/resize main.swift

clean:
	rm -rf bin/*

.PHONY: build clean

