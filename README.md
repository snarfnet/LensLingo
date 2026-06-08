# LensLingo

> **Camera → Translation → Cultural Context**

A SwiftUI iOS app that translates text through your camera lens while revealing the **cultural background** behind every word — powered by Wikipedia.

## What It Does

- **Point your camera** at signs, menus, or any text
- **Instant OCR** detects Japanese/English/Korean/Chinese
- **Wikipedia connects** to surface the historical & cultural context
- **Side-by-side translation** with cultural annotations

### Example

```
Scanning: 京懐石 (Kaiseki)

📷 Detected:
"京懐石"

📖 Cultural Context (Japanese):
懐石料理は、茶道に由来する日本の食事スタイルで、
季節の食材を活かした多皿の料理で構成される。

🌐 English Translation:
Kaiseki is a traditional multi-course Japanese dinner that
originates from the tea ceremony...
```

---

## Tech Stack

| Component | Technology |
|-----------|-----------|
| UI | SwiftUI |
| Camera | AVFoundation |
| OCR | Vision framework (`VNRecognizeTextRequest`) |
| Data | Wikipedia REST API |
| Languages | Japanese, English, Korean, Chinese |
| Build | Xcode 16+, iOS 18.0+ |

---

## Getting Started

### Prerequisites
- **macOS** with **Xcode 16+**
- **iOS 18.0+** Simulator or Device

### Build Instructions

```bash
git clone https://github.com/YOUR_USERNAME/LensLingo.git
cd LensLingo
open LensLingo.xcodeproj
```

Then **Cmd+R** to run in the simulator.

### GitHub Actions

This repo includes a GitHub Actions workflow (`ios-build.yml`) that builds on `macos-latest`.

> **Note:** Public repos get unlimited Actions minutes. Private repos have a free tier.

---

## Architecture

```
LensLingo/
├── LensLingoApp.swift          # App entry point
├── ContentView.swift           # Main UI (camera + results)
├── CameraManager.swift         # AVFoundation wrapper
├── WikipediaService.swift      # Wikipedia REST API client
├── Translator.swift            # Language detection & translation
└── LensLingo.xcodeproj         # Xcode project (create locally)
```

---

## Roadmap

- [ ] Real-time OCR (continuous text detection)
- [ ] Offline Wikipedia cache
- [ ] tourist mode (geolocation-aware suggestions)
- [ ] Share cultural context card to Instagram/Twitter
- [ ] Support for 20+ languages via Wikidata

---

## Contributing

PRs welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for setup details.

---

## License

MIT — feel free to use this as a learning resource.

---

Built with 🤍 by Hermes Agent