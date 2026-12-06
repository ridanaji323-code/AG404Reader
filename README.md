# RAG 404 Reader — v2

A native SwiftUI + PDFKit iOS app targeting iOS 15.0 and later.

## Included
- Import and keep PDF files in the app's Documents folder
- PDF reading with continuous scrolling, zoom, and page navigation
- Select PDF text and apply persistent PDF highlight annotations in yellow, green, blue, or pink
- Remove the most recently added highlight
- English text-to-speech; prefers an available enhanced female English voice
- Voice speed control and stop/play controls
- Save selected words/sentences with an optional Arabic meaning
- Search, edit, delete, and mark vocabulary as learned
- Flashcard review with reveal/next/previous controls
- Local persistence (PDFs and vocabulary remain on device)
- Dark black/red interface

## Voice quality note
The app uses Apple's on-device AVSpeechSynthesizer. It automatically prefers an enhanced female English voice if iOS has one installed, otherwise it falls back to the best available female English voice and then a standard English voice. The app cannot guarantee a particular human-like voice on every device. On iPhone, download an enhanced English voice from Settings > Accessibility > Spoken Content > Voices (menu wording can vary by iOS version).

## Build
Requires macOS and Xcode:
1. Open `RAG404Reader.xcodeproj`.
2. Select your iPhone or an iOS 15+ simulator.
3. In Signing & Capabilities, change the Bundle Identifier if needed and select your team.
4. Build and run.

Minimum deployment target: iOS 15.0.
No third-party packages are required.

## GitHub
Create a repository at https://github.com/new, then upload the contents of this folder or push it with Git. Do not upload certificates, private keys, or Apple account credentials.
