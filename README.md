# wsclient

![Platform](https://img.shields.io/badge/platform-macOS-blue?style=for-the-badge)
![UI](https://img.shields.io/badge/UI-SwiftUI-orange?style=for-the-badge)
![License](https://img.shields.io/badge/license-MIT-green?style=for-the-badge)
![Roadmap](https://img.shields.io/badge/roadmap-Windows%20%26%20Linux%20planned-lightgrey?style=for-the-badge)

A lightweight desktop WebSocket client built with SwiftUI.

## Current Status

- Platform: macOS
- UI framework: SwiftUI
- Transport: `URLSessionWebSocketTask`

## Features

- Connect to `ws://` and `wss://` endpoints
- Optional bearer token authentication
- Send text messages
- View incoming text and binary payloads
- Connection status and inline error reporting

## Requirements

- macOS 13 or newer
- Xcode 15 or newer

## Run Locally

1. Open `mac/wsclient.xcodeproj` in Xcode.
2. Select the `wsclient` scheme.
3. Run the app (`⌘R`).

## Usage

1. Enter a WebSocket URL.
2. Optionally provide a token.
3. Click **Connect**.
4. Send messages from the input field.
5. Click **Disconnect** when finished.

## Roadmap

- Add a Windows version
- Add a Linux version
- Improve protocol tooling and message inspection
