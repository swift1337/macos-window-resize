# MacOS Window Resize Tool

A lightweight Swift command-line tool to resize the frontmost window using macOS Accessibility APIs. Perfect for complementing Raycast's window management with precise horizontal and vertical resizing.

## Features

- Resize window width or height by relative pixel amounts
- Works with the currently frontmost/active window
- Maintains window position (adjusts coordinates to keep window centered)
- Supports both positive (increase) and negative (decrease) values

## Building

```bash
make build
```

The binary will be created in the `bin/` directory.

## Usage

```bash
./bin/resize [-v|--verbose] [w|width|h|height] [pixels]
```

### Examples

```bash
# Decrease width by 20px
./bin/resize w -20

# Increase width by 50px
./bin/resize width 50

# Decrease height by 30px
./bin/resize h -30

# Increase height by 100px
./bin/resize height 100

# Verbose mode (shows debugging info)
./bin/resize -v w 30
```

## Use Cases

### With Raycast

Raycast provides excellent window positioning (left half, right half, maximize, etc.) but lacks granular resizing. This tool fills that gap:

1. Use Raycast to position a window (e.g., left half of screen)
2. Use this tool to fine-tune the width: `resize w -50`
3. Perfect window size for your workflow

### Keyboard Shortcuts

Create shell scripts or Raycast script commands for quick access:

```bash
# ~/.local/bin/shrink-width
#!/bin/bash
resize w -20

# ~/.local/bin/grow-height
#!/bin/bash
resize h 40
```

Then bind these to keyboard shortcuts in your terminal or automation tool.

## Permissions

On first run, macOS will prompt you to grant Accessibility permissions to your terminal application (Terminal.app, iTerm2, Ghostty, etc.).

You can also manually grant permissions:

**System Settings > Privacy & Security > Accessibility**

Add and enable your terminal application in the list.
