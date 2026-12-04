import 'dart:math';

import 'package:flutter/material.dart';

// App yahan se start hoti hai
void main() {
  runApp(const QuadraticSolverApp());
}

// Ye main app widget hai jo theme aur home screen set karta hai
class QuadraticSolverApp extends StatelessWidget {
  const QuadraticSolverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quadratic Solver',
      // Upar right corner se DEBUG banner hatane ke liye
      debugShowCheckedModeBanner: false,
      // Material 3 aur purple/indigo theme set karne ke liye
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
      ),
      home: const QuadraticSolverScreen(),
    );
  }
}

// Ye hamari main screen hai (StatefulWidget is liye ke aage result update karna hoga)
class QuadraticSolverScreen extends StatefulWidget {
  const QuadraticSolverScreen({super.key});

  @override
  State<QuadraticSolverScreen> createState() => _QuadraticSolverScreenState();
}

class _QuadraticSolverScreenState extends State<QuadraticSolverScreen> {
  // Teeno input fields (a, b, c) ka text read karne ke liye controllers
  final TextEditingController _aController = TextEditingController();
  final TextEditingController _bController = TextEditingController();
  final TextEditingController _cController = TextEditingController();

  // Har field ke neeche error message dikhane ke liye variables (null matlab koi error nahi)
  String? _aError;
  String? _bError;
  String? _cError;

  // Result card me dikhane ke liye variables (null matlab abhi koi result nahi)
  String? _discriminantText;
  String? _natureText;
  Color? _natureColor;
  String? _rootsText;

  @override
  void dispose() {
    // Jab screen band ho to memory bachane ke liye controllers dispose karte hain
    _aController.dispose();
    _bController.dispose();
    _cController.dispose();
    super.dispose();
  }

  // Solve button dabane par input validation check karne wala function
  void _onSolvePressed() {
    // Solve dabane par mobile/web keyboard band karne ke liye
    FocusScope.of(context).unfocus();

    // Text ko trim karke double.tryParse se number me convert karte hain
    // Agar text khali ho ya ghalat ho (jaise "abc"), to tryParse null deta hai
    final double? a = double.tryParse(_aController.text.trim());
    final double? b = double.tryParse(_bController.text.trim());
    final double? c = double.tryParse(_cController.text.trim());

    String? aError;
    String? bError;
    String? cError;

    // 'a' ki validation: khali/ghalat number na ho aur zero bhi na ho
    if (a == null) {
      aError = 'Sahi number likhen';
    } else if (a == 0) {
      aError = 'a zero nahi ho sakta, ye quadratic equation nahi hai';
    }

    // 'b' ki validation: khali ya ghalat number na ho
    if (b == null) {
      bError = 'Sahi number likhen';
    }

    // 'c' ki validation: khali ya ghalat number na ho
    if (c == null) {
      cError = 'Sahi number likhen';
    }

    // Screen par error messages update karne ke liye setState call karte hain
    setState(() {
      _aError = aError;
      _bError = bError;
      _cError = cError;
      // Agar validation fail ho to purana result hata dein
      if (aError != null || bError != null || cError != null) {
        _discriminantText = null;
        _natureText = null;
        _natureColor = null;
        _rootsText = null;
      }
    });

    // Agar kisi bhi field me error ho to calculation aage nahi chalegi
    if (aError != null || bError != null || cError != null) {
      return;
    }

    // Sab inputs sahi hain, ab alag calculation function call karte hain
    _solveQuadratic(a!, b!, c!);
  }

  // Number ko 4 decimal places tak round karne aur extra zeros hatane wala function
  String _formatNumber(double value) {
    // 4 decimal places tak round karte hain
    String formatted = value.toStringAsFixed(4);
    // Aakhir ke extra zeros aur agar zaroorat na ho to decimal point bhi hata dete hain
    formatted = formatted.replaceFirst(RegExp(r'\.?0+$'), '');
    // Agar -0 ban jaye to usay sirf 0 dikhate hain
    if (formatted == '-0') {
      formatted = '0';
    }
    return formatted;
  }

  // Quadratic equation solve karne ka alag function (a, b, c se D aur roots nikalta hai)
  void _solveQuadratic(double a, double b, double c) {
    // 1. Discriminant D = b^2 - 4ac nikalte hain
    final double discriminant = (b * b) - (4 * a * c);
    final String dFormatted = _formatNumber(discriminant);

    String nature;
    Color natureColor;
    String roots;

    if (discriminant > 0) {
      // 2. Agar D > 0: do alag real roots honge
      final double rootD = sqrt(discriminant);
      final double x1 = (-b + rootD) / (2 * a);
      final double x2 = (-b - rootD) / (2 * a);

      nature = 'Real aur alag roots';
      natureColor = Colors.green.shade700;
      roots = 'x₁ = ${_formatNumber(x1)}\nx₂ = ${_formatNumber(x2)}';
    } else if (discriminant == 0) {
      // 3. Agar D == 0: ek hi repeated real root hoga
      final double x = -b / (2 * a);

      nature = 'Real aur barabar roots';
      natureColor = Colors.orange.shade800;
      roots = 'x = ${_formatNumber(x)}';
    } else {
      // 4. Agar D < 0: roots imaginary (complex) honge: p + qi aur p - qi
      final double realPart = -b / (2 * a);
      final double imaginaryPart = (sqrt(-discriminant) / (2 * a)).abs();

      final String p = _formatNumber(realPart);
      final String q = _formatNumber(imaginaryPart);

      nature = 'Imaginary roots';
      natureColor = Colors.red.shade700;
      roots = 'x₁ = $p + ${q}i\nx₂ = $p - ${q}i';
    }

    // Screen par naya result dikhane ke liye state update karte hain
    setState(() {
      _discriminantText = dFormatted;
      _natureText = nature;
      _natureColor = natureColor;
      _rootsText = roots;
    });
  }

  // Clear button dabane par teeno fields, errors aur result saaf karne wala function
  void _onClearPressed() {
    _aController.clear();
    _bController.clear();
    _cController.clear();

    setState(() {
      _aError = null;
      _bError = null;
      _cError = null;
      _discriminantText = null;
      _natureText = null;
      _natureColor = null;
      _rootsText = null;
    });
  }

  // Ek helper method jo a, b, c ke liye ek jaisa TextField banata hai
  Widget _buildCoefficientField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? errorText,
  }) {
    return TextField(
      controller: controller,
      // Number keyboard jisme decimal (.) aur minus (-) dono allow hon
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        // Agar errorText null na ho to field ke neeche laal error dikhta hai
        errorText: errorText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: const Color(0xFFF9F9FC),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // SingleChildScrollView taake keyboard khulne par screen overflow na ho
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Upar wala gradient header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 56, 24, 32),
              decoration: const BoxDecoration(
                // Indigo se purple ki taraf gradient
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF3F51B5), // Indigo
                    Color(0xFF7E57C2), // Purple
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                // Neeche wale konay gol (rounded) karne ke liye
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header ka main title
                  Text(
                    'Quadratic Solver',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  // Title ke neeche equation dikhane wala chhota text
                  Text(
                    'ax² + bx + c = 0',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),

            // 2. Beech wala hissa: White Card aur Buttons
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // White Card jisme rounded corners aur halka shadow hai
                  Card(
                    color: Colors.white,
                    elevation: 4,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Card ke andar chhota sa heading
                          const Text(
                            'Coefficients Enter Karein',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.indigo,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // 'a' ki value ke liye TextField
                          _buildCoefficientField(
                            controller: _aController,
                            label: 'Value of a (x²)',
                            hint: 'Maslan: 1, -2, 3.5',
                            errorText: _aError,
                          ),
                          const SizedBox(height: 14),

                          // 'b' ki value ke liye TextField
                          _buildCoefficientField(
                            controller: _bController,
                            label: 'Value of b (x)',
                            hint: 'Maslan: -5, 4, 0',
                            errorText: _bError,
                          ),
                          const SizedBox(height: 14),

                          // 'c' ki value ke liye TextField
                          _buildCoefficientField(
                            controller: _cController,
                            label: 'Value of c (constant)',
                            hint: 'Maslan: 6, -3, 2.5',
                            errorText: _cError,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 3. Card ke neeche Solve aur Clear buttons
                  Row(
                    children: [
                      // Bara "Solve" button (zyada jagah lega)
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          // Button dabane par validation function chalega
                          onPressed: _onSolvePressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: const Text('Solve'),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // "Clear" button
                      Expanded(
                        flex: 1,
                        child: OutlinedButton(
                          // Button dabane par fields aur errors saaf honge
                          onPressed: _onClearPressed,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.indigo,
                            side: const BorderSide(color: Colors.indigo),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('Clear'),
                        ),
                      ),
                    ],
                  ),

                  // 4. Result Card (AnimatedSwitcher ke saath halka animation, sirf Solve par dikhega)
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.95, end: 1.0)
                              .animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: _discriminantText == null
                        ? const SizedBox.shrink(key: ValueKey('empty'))
                        : Padding(
                            key: ValueKey('$_discriminantText-$_rootsText'),
                            padding: const EdgeInsets.only(top: 20),
                            child: Card(
                              color: Colors.white,
                              elevation: 4,
                              shadowColor: Colors.black26,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Result',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.indigo,
                                      ),
                                    ),
                                    const Divider(height: 20),

                                    // Discriminant ki value ek alag line me
                                    Text(
                                      'Discriminant (b² - 4ac) = $_discriminantText',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 12),

                                    // Rangeen chip/badge: green, orange, ya red
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _natureColor!
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: _natureColor!
                                              .withValues(alpha: 0.45),
                                        ),
                                      ),
                                      child: Text(
                                        _natureText!,
                                        style: TextStyle(
                                          color: _natureColor,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // Neeche x1 aur x2 bade font me
                                    Text(
                                      _rootsText!,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
