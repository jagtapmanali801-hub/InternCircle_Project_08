# InternCircle Project 08 — Expense Tracker

A Flutter expense tracker built for the Project 08 learner-guide requirements.

## Features
- Add expense title, amount, category and date.
- Validation for blank titles and amounts that are not greater than zero.
- Newest-first expense list.
- Delete an expense by swiping it left.
- Running total and totals grouped by category.
- Container-based proportional category bars.
- Category filter chips.
- INR formatting with two decimal places.

## Run in DartPad (quick live demo)
1. Open https://dartpad.dev/?
2. Choose **Flutter** (not Dart).
3. Open `main.dart` in this folder, copy all its code and paste it into DartPad.
4. Press **Run**. The app preview appears on the right.
5. Use DartPad's **Share** option to create a shareable demo link. Test the link in an incognito/private window before submitting it.

The code imports `package:intl/intl.dart`. If DartPad asks to add a package, add `intl` in the Packages panel. If the package is already available, no action is needed.

## Run locally
Create a Flutter project, replace `lib/main.dart` with this file, add `intl` to dependencies in `pubspec.yaml`, then run:

```bash
flutter pub get
flutter run -d chrome
```

## Sample hand calculation
The five starter entries are:
- Food: Rs. 850.00 + Rs. 420.00 = Rs. 1,270.00
- Travel: Rs. 500.00
- Bills: Rs. 1,200.00
- Shopping: Rs. 180.00
- Overall: Rs. 1,270.00 + Rs. 500.00 + Rs. 1,200.00 + Rs. 180.00 = Rs. 3,150.00

Check: Food + Travel + Bills + Shopping = Rs. 3,150.00.

## GitHub
Upload `main.dart` and this README to a public GitHub repository. The repository is the code submission link; it is not itself a running Flutter demo. Use the DartPad Share URL for the live demo link. GitHub Pages does not directly run Dart/Flutter source code.
