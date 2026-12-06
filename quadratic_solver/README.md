# Quadratic Equation Solver

A Flutter application built for Matric and FSc (Classes 9-12) students to solve quadratic equations of the form `ax² + bx + c = 0` with step-by-step solutions and exact radical form for complex roots.

## Features

- **Coefficient Inputs (`a`, `b`, `c`):** Numeric input fields supporting positive, negative, and decimal values.
- **Live Equation Preview:** Displays the formatted equation (such as `1x² - 5x + 6 = 0`) in real time as you type.
- **Discriminant Calculation:** Computes `D = b² - 4ac` and displays it in a dedicated result box.
- **Real, Repeated, and Imaginary Roots:** Handles `D > 0` (two distinct real roots), `D = 0` (equal real roots), and `D < 0` (imaginary/complex roots).
- **Radical (Surd) Form for Complex Roots:** When `a`, `b`, and `c` are integers and `D < 0`, simplifies `√(-D)` into `k√m`, reduces fractions using GCD, and displays roots in exact radical form (such as `(-1 ± i√3) / 2`). Falls back to 4-decimal-place rounding for decimal inputs.
- **Input Validation:** Displays inline red error messages and red borders for empty or non-numeric inputs, and prevents division by zero when `a = 0`.
- **Color-Coded Nature Badge:** Highlights root types with green (`Real aur alag roots`), orange (`Real aur barabar roots`), and purple (`Imaginary roots`) badges.
- **Step-by-Step Solution:** Expandable `Hal ka tareeqa` section showing the quadratic formula with substituted values and intermediate steps.
- **Copy Result:** Copies the equation, discriminant, root nature, and roots to the clipboard.
- **Clear Button:** Resets all input fields, validation errors, and displayed results.
- **Modern UI & Dark Mode:** Material 3 design with a gradient header, light/dark mode toggle (`0xFF121212` background and `0xFF1E1E2C` cards in dark mode), slide/fade result animations, and a centered layout (`maxWidth: 500`) for mobile and web.

## Formula Used

```text
Standard Form:
  ax² + bx + c = 0   (where a != 0)

Discriminant:
  D = b² - 4ac

Roots:
  If D > 0 (Real and distinct):
    x₁ = (-b + √D) / (2a)
    x₂ = (-b - √D) / (2a)

  If D = 0 (Real and equal):
    x₁ = x₂ = -b / (2a)

  If D < 0 (Imaginary / complex):
    x = (-b ± i√(-D)) / (2a)
```

## Examples

| a | b | c | Discriminant (D) | Result |
|---|---|---|------------------|------------------------------------------------------------------|
| 1 | -5 | 6 | 1 | Real aur alag roots: `x₁ = 3`, `x₂ = 2` |
| 1 | -2 | 1 | 0 | Real aur barabar roots: `x₁ = 1`, `x₂ = 1` |
| 1 | 2 | 5 | -16 | Imaginary roots: `x₁ = -1 + 2i`, `x₂ = -1 - 2i` |
| 1 | 1 | 1 | -3 | Imaginary roots: `x = (-1 ± i√3) / 2` |
| 0 | 3 | 1 | N/A | Error: `a zero nahi ho sakta, ye quadratic equation nahi hai` |

## Flutter Concepts Used

- `Material 3` (`ThemeData` with `useMaterial3: true`, `ColorScheme.fromSeed`, and `ThemeMode` switching)
- `StatefulWidget` and `setState` for managing inputs, validation errors, results, and light/dark theme state
- `TextEditingController` for reading and clearing coefficient inputs
- `double.tryParse` for safe numeric parsing and input validation
- `dart:math` (`sqrt`) for square root calculations
- `AnimatedSwitcher` (`FadeTransition` and `SlideTransition`) for result card animations
- `ExpansionTile` for the collapsible step-by-step solution section
- `SingleChildScrollView` and `ConstrainedBox` for keyboard-safe scrolling and responsive web/desktop centering
- `Clipboard.setData` (`package:flutter/services.dart`) and `SnackBar` for copying results

## Getting Started

### Prerequisites

- Flutter SDK installed and added to your PATH
- Dart SDK `^3.13.5` (included with Flutter)
- Chrome (for web) or an Android/iOS emulator or device

### Installation and Run

```bash
git clone https://github.com/uroojhusyn/quadratic-equation-solver.git
cd quadratic-equation-solver/quadratic_solver
flutter pub get
```

Run on a connected device or emulator:

```bash
flutter run
```

Run in Chrome:

```bash
flutter run -d chrome
```

## Project Structure

```text
quadratic equation solver/
├── quadratic_solver/
│   ├── android/
│   ├── ios/
│   ├── lib/
│   │   └── main.dart
│   ├── linux/
│   ├── macos/
│   ├── test/
│   ├── web/
│   ├── windows/
│   ├── analysis_options.yaml
│   └── pubspec.yaml
└── README.md
```

## Screenshots

Place your app screenshots inside a `screenshots/` folder at the repository root:

```markdown
![Light Mode](screenshots/light_mode.png)
![Dark Mode](screenshots/dark_mode.png)
![Imaginary Radical Result](screenshots/radical_result.png)
```

## Future Improvements

- Plot the parabola `y = ax² + bx + c` to visually show x-intercepts and vertex.
- Save a history of solved equations locally for quick review.
- Add an English / Urdu language toggle for labels and step-by-step explanations.
- Add unit and widget tests in `test/` covering discriminant cases and radical simplification.

## Author

**urooj hussain**
GitHub: [uroojhusyn](https://github.com/uroojhusyn)

## License

This project is open source and available under the [MIT License](LICENSE).
