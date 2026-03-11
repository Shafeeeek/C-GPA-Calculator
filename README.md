# 🎓 CGPA Calculator

<div align="center">

![Platform](https://img.shields.io/badge/Platform-iOS%2016%2B-blue?style=for-the-badge&logo=apple)
![Swift](https://img.shields.io/badge/Swift-5.9-orange?style=for-the-badge&logo=swift)
![SwiftUI](https://img.shields.io/badge/SwiftUI-✓-brightgreen?style=for-the-badge)
![Xcode](https://img.shields.io/badge/Xcode-15%2B-1575F9?style=for-the-badge&logo=xcode)
![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)

**A beautifully designed iOS app to track your academic GPA with a built-in standard calculator.**  
Built entirely with SwiftUI — no UIKit, no dependencies.

</div>

---

## 📸 Screenshots

<div align="center">
<img width="300" height="350" alt="Simulator Screenshot - iPhone 17 Pro - 2026-03-11 at 02 21 25" src="https://github.com/user-attachments/assets/299f81b5-552e-4199-b780-1d37abbf117f" />
<img width="300" height="350" alt="Simulator Screenshot - iPhone 17 Pro - 2026-03-11 at 02 21 40" src="https://github.com/user-attachments/assets/56ac626b-8429-48a3-88f4-27a13b537b5b" />
<img width="300" height="350" alt="Simulator Screenshot - iPhone 17 Pro - 2026-03-11 at 02 22 57" src="https://github.com/user-attachments/assets/bd3c5842-e309-4e8e-bf12-45407ef6add6" />
<img width="300" height="350" alt="Simulator Screenshot - iPhone 17 Pro - 2026-03-11 at 02 23 03" src="https://github.com/user-attachments/assets/0323b69b-b611-4ebb-a463-bb6676bd89c0" />
<img width="300" height="350" alt="Simulator Screenshot - iPhone 17 Pro - 2026-03-11 at 02 23 19" src="https://github.com/user-attachments/assets/b46bbdbe-f90b-4fae-a4ac-3daaa7b24972" />
<img width="300" height="350" alt="Simulator Screenshot - iPhone 17 Pro - 2026-03-11 at 02 32 29" src="https://github.com/user-attachments/assets/c60f1e6f-0189-4eed-886b-c65aabd36035" />
<img width="300" height="350" alt="Simulator Screenshot - iPhone 17 Pro - 2026-03-11 at 03 05 53" src="https://github.com/user-attachments/assets/15de331c-1af5-4f12-968e-0fc22e08c93e" />


</div>

---

## ✨ Features

### 🎓 CGPA Calculator
- **Multi-semester support** — add and remove semesters independently with an animated tab switcher
- **Course management** — add courses with name, credit hours, and letter grade per semester
- **All standard grades** — A+, A, A−, B+, B, B−, C+, C, C−, D+, D, F with correct GPA points
- **Live result card** — shows CGPA, letter grade description, total semesters, courses, and credit hours
- **Pulsing glow animation** on the result card
- **Delete individual courses** with a tap

### 🔢 Standard Calculator
- Full arithmetic: `+`, `−`, `×`, `÷`
- Utility functions: `AC` (clear), `±` (negate), `%` (percent)
- **Expression history line** shows the running calculation above the main display
- **Dynamic font sizing** — display number shrinks as digits increase
- **Spring press animation** on every button tap
- **Result flash** — display pulses cyan-to-gold on `=`
- **Shake animation** on divide-by-zero error
- **Active operator highlight** — current operator glows gold

### 🎨 Design
- **Dark space theme** with a cyan (`#73D1FF`) and gold (`#FFD766`) accent system
- **Welcome screen** with animated star field, orbiting rings, and staggered entrance animations
- **Custom tab bar** — selected tab expands with label, unselected shrinks to icon only
- Rounded monospaced typography throughout
- Glassmorphism cards with gradient borders and depth shadows
- All animations built with SwiftUI — zero third-party dependencies

---

## 🛠 Requirements

| Requirement | Version |
|-------------|---------|
| iOS | 16.0+ |
| Xcode | 15.0+ |
| Swift | 5.9+ |
| Device | iPhone (all sizes) |

---

## 🚀 Installation

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/cgpa-calculator.git
cd cgpa-calculator
```

### 2. Open in Xcode

```bash
open c-gpa\ calculator.xcodeproj
```

### 3. Configure the target

- Select your project in the left sidebar
- Under **General → Deployment Info**, set **iOS 16.0** minimum
- Select your simulator or connected iPhone

### 4. Build & Run

Press `⌘R` or click the **Run** button.

> ⚠️ **Important:** Make sure the app target is set to **iOS**, not macOS or multiplatform. This project uses pure SwiftUI and does **not** import UIKit.

---

## 📁 Project Structure

```
c-gpa calculator/
├── ContentView.swift          # All views in one file
│   ├── ContentView            # Root — Welcome → MainTabView
│   ├── WelcomeView            # Animated splash / onboarding
│   ├── MainTabView            # Tab container (CGPA + Calculator)
│   ├── CGPAView               # CGPA calculator screen
│   ├── CourseRow              # Reusable course input card
│   ├── StandardCalculatorView # Standard calculator screen
│   └── Supporting types       # Course, SemesterData, CalcButton, etc.
└── c_gpa_calculatorApp.swift  # @main App entry point
```

---

## 🧮 GPA Scale

The app uses the standard **4.0 GPA scale**:

| Grade | Points | Grade | Points | Grade | Points |
|-------|--------|-------|--------|-------|--------|
| A+    | 4.0    | B+    | 3.3    | C+    | 2.3    |
| A     | 4.0    | B     | 3.0    | C     | 2.0    |
| A−    | 3.7    | B−    | 2.7    | C−    | 1.7    |
|       |        | D+    | 1.3    | D     | 1.0    |
|       |        |       |        | F     | 0.0    |

**CGPA Formula:**

```
CGPA = Σ (Grade Points × Credit Hours) / Σ Credit Hours
```

---

## 🧱 Architecture

- **Pure SwiftUI** — no UIKit, no storyboards, no external packages
- Single-file design (`ContentView.swift`) for maximum portability — just drop it in any project
- State managed entirely with `@State` and `@Binding`
- `GeometryReader` used in the calculator to compute dynamic button heights that perfectly fill the screen on any iPhone size
- Custom `Color` extensions for a consistent design token system

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

1. Fork the repository
2. Create your feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Shafeek**  
Built with ❤️ using SwiftUI on 11/03/2026

---

<div align="center">

⭐ If you found this useful, please **star the repo** — it really helps!

</div>
