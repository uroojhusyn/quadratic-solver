import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// App yahan se start hoti hai
void main() {
  runApp(const QuadraticSolverApp());
}

// Ye main app widget hai jo light aur dark theme manage karta hai
class QuadraticSolverApp extends StatefulWidget {
  const QuadraticSolverApp({super.key});

  @override
  State<QuadraticSolverApp> createState() => _QuadraticSolverAppState();
}

class _QuadraticSolverAppState extends State<QuadraticSolverApp> {
  // Light aur Dark mode switch karne ke liye variable
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quadratic Solver',
      // Upar right corner se DEBUG banner hatane ke liye
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      // Light theme: Material 3, indigo/purple seed aur halka lavender background
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B4BDB),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F3FF),
      ),
      // Dark theme: background 0xFF121212
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B4BDB),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: QuadraticSolverScreen(
        isDarkMode: _isDarkMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

// Ye hamari main screen hai
class QuadraticSolverScreen extends StatefulWidget {
  const QuadraticSolverScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<QuadraticSolverScreen> createState() => _QuadraticSolverScreenState();
}

class _QuadraticSolverScreenState extends State<QuadraticSolverScreen> {
  // Imaginary roots ke liye ek hi jagah rang define kiye hain (aage aasani se badalne ke liye)
  static const Color imaginaryColor = Color(0xFF7E57C2);
  static const Color imaginaryBgColor = Color(0xFFEDE7F6);

  // Teeno input fields (a, b, c) ka text read karne ke liye controllers
  final TextEditingController _aController = TextEditingController();
  final TextEditingController _bController = TextEditingController();
  final TextEditingController _cController = TextEditingController();

  // Har field ke neeche error message dikhane ke liye variables
  String? _aError;
  String? _bError;
  String? _cError;

  // Result card me dikhane ke liye variables (null matlab abhi koi result nahi)
  String? _discriminantText;
  String? _natureText;
  Color? _natureColor;
  bool _isImaginary = false;
  String? _combinedComplexText;
  String? _x1Text;
  String? _x2Text;
  // Step-by-step hal dikhane ke liye list
  List<String> _steps = [];

  @override
  void dispose() {
    // Screen band hone par memory bachane ke liye controllers dispose karte hain
    _aController.dispose();
    _bController.dispose();
    _cController.dispose();
    super.dispose();
  }

  // User ke likhne par equation ka live preview (maslan: 1x² - 5x + 6 = 0) banata hai
  String _buildLiveEquationPreview() {
    final String aRaw = _aController.text.trim();
    final String bRaw = _bController.text.trim();
    final String cRaw = _cController.text.trim();

    final String aPart = aRaw.isEmpty ? 'ax²' : '${aRaw}x²';

    String bPart;
    if (bRaw.isEmpty) {
      bPart = '+ bx';
    } else if (bRaw.startsWith('-')) {
      final String val = bRaw.substring(1).trim();
      bPart = '- ${val.isEmpty ? 'b' : val}x';
    } else if (bRaw.startsWith('+')) {
      final String val = bRaw.substring(1).trim();
      bPart = '+ ${val.isEmpty ? 'b' : val}x';
    } else {
      bPart = '+ ${bRaw}x';
    }

    String cPart;
    if (cRaw.isEmpty) {
      cPart = '+ c';
    } else if (cRaw.startsWith('-')) {
      final String val = cRaw.substring(1).trim();
      cPart = '- ${val.isEmpty ? 'c' : val}';
    } else if (cRaw.startsWith('+')) {
      final String val = cRaw.substring(1).trim();
      cPart = '+ ${val.isEmpty ? 'c' : val}';
    } else {
      cPart = '+ $cRaw';
    }

    return '$aPart $bPart $cPart = 0';
  }

  // Solve button dabane par keyboard band karna aur input validation check karna
  void _onSolvePressed() {
    // Solve dabane par keyboard band karne ke liye
    FocusScope.of(context).unfocus();

    // Text ko trim karke double.tryParse se number me convert karte hain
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

    // Screen par error messages update karte hain
    setState(() {
      _aError = aError;
      _bError = bError;
      _cError = cError;
      if (aError != null || bError != null || cError != null) {
        _discriminantText = null;
        _natureText = null;
        _natureColor = null;
        _isImaginary = false;
        _combinedComplexText = null;
        _x1Text = null;
        _x2Text = null;
        _steps = [];
      }
    });

    // Agar kisi field me error ho to calculation nahi chalegi
    if (aError != null || bError != null || cError != null) {
      return;
    }

    // Sab inputs sahi hain, ab calculation function call karte hain
    _solveQuadratic(a!, b!, c!);
  }

  // Number ko 4 decimal places tak round karne aur extra zeros hatane wala function
  String _formatNumber(double value) {
    String formatted = value.toStringAsFixed(4);
    formatted = formatted.replaceFirst(RegExp(r'\.?0+$'), '');
    if (formatted == '-0') {
      formatted = '0';
    }
    return formatted;
  }

  // Check karta hai ke number poora (integer) hai ya decimal
  bool _isInteger(double value) => value == value.roundToDouble();

  // Do numbers ka Greatest Common Divisor (GCD) nikalta hai
  int _gcd(int x, int y) {
    int a = x.abs();
    int b = y.abs();
    while (b != 0) {
      final int temp = b;
      b = a % b;
      a = temp;
    }
    return a == 0 ? 1 : a;
  }

  // Fraction ko reduce karke string banata hai (denominator 1 ho to '/ 1' nahi likhta)
  String _formatFraction(int num, int den) {
    final int g = _gcd(num, den);
    final int rn = num ~/ g;
    final int rd = den ~/ g;
    if (rd == 1) return '$rn';
    return '$rn/$rd';
  }

  // Jab D < 0 aur a, b, c integers hon to imaginary roots ko radical (surd) form me banata hai
  Map<String, String> _formatImaginaryRadical(int a, int b, int c) {
    // 1. n = -D nikalo (kyunke D < 0 hai to n hamesha positive hoga)
    final int n = -(b * b - 4 * a * c);

    // 2. √n ko simplify karo: sab se bara perfect square k² dhoondo jo n ko divide kare
    int k = 1;
    int m = n;
    for (int i = 2; i * i <= m; i++) {
      while (m % (i * i) == 0) {
        k *= i;
        m ~/= (i * i);
      }
    }

    // 3. Formula: x = (-b ± k·i·√m) / (2a)
    int numReal = -b;
    final int numImag = k;
    int den = 2 * a;

    // Agar 2a negative ho to sign numerator me le jao taake denominator positive rahe
    if (den < 0) {
      numReal = -numReal;
      den = -den;
    }

    // 4. -b, k aur 2a ka GCD nikal kar fraction reduce karo
    final int g = _gcd(_gcd(numReal, numImag), den);
    final int p = numReal ~/ g;
    final int q = numImag ~/ g;
    final int d = den ~/ g;

    // 5. Display rules ke mutabiq x, x1, x2 tayyar karo
    if (m == 1) {
      // m == 1 matlab √n poora number hai
      final int gImag = _gcd(q, d);
      final int qn = q ~/ gImag;
      final int qd = d ~/ gImag;
      final String imagStr =
          qd == 1 ? (qn == 1 ? 'i' : '${qn}i') : '$qn/$qd i';

      if (p == 0) {
        return {
          'combined': '',
          'x1': imagStr,
          'x2': '-$imagStr',
          'simplifyNote': '√$n = $k (poora number)',
        };
      } else {
        final String realStr = _formatFraction(p, d);
        return {
          'combined': '',
          'x1': '$realStr + $imagStr',
          'x2': '$realStr - $imagStr',
          'simplifyNote': '√$n = $k (poora number)',
        };
      }
    } else {
      // m > 1: radical (surd) form
      final String imagRadical = q == 1 ? 'i√$m' : '${q}i√$m';
      final String simplifyStr = k == 1 ? '√$n' : '$k√$m';

      if (p == 0) {
        final String combined =
            d == 1 ? 'x = ±$imagRadical' : 'x = ±$imagRadical / $d';
        final String x1 = d == 1 ? imagRadical : '$imagRadical / $d';
        final String x2 = d == 1 ? '-$imagRadical' : '-$imagRadical / $d';
        return {
          'combined': combined,
          'x1': x1,
          'x2': x2,
          'simplifyNote': '√$n = $simplifyStr',
        };
      } else {
        final String combined =
            d == 1 ? 'x = $p ± $imagRadical' : 'x = ($p ± $imagRadical) / $d';
        final String x1 =
            d == 1 ? '$p + $imagRadical' : '($p + $imagRadical) / $d';
        final String x2 =
            d == 1 ? '$p - $imagRadical' : '($p - $imagRadical) / $d';
        return {
          'combined': combined,
          'x1': x1,
          'x2': x2,
          'simplifyNote': '√$n = $simplifyStr',
        };
      }
    }
  }

  // Quadratic equation solve karne ka alag function (D aur x1, x2 nikalta hai)
  void _solveQuadratic(double a, double b, double c) {
    // 1. Discriminant D = b^2 - 4ac
    final double discriminant = (b * b) - (4 * a * c);
    final String dFormatted = _formatNumber(discriminant);

    final double bSquared = b * b;
    final double fourAC = 4 * a * c;
    final double twoA = 2 * a;
    final double negB = -b;

    final String aStr = _formatNumber(a);
    final String bStr = _formatNumber(b);
    final String cStr = _formatNumber(c);
    final String bSqStr = _formatNumber(bSquared);
    final String fourAcStr = _formatNumber(fourAC);
    final String twoAStr = _formatNumber(twoA);
    final String negBStr = _formatNumber(negB);

    String nature;
    Color natureColor;
    bool isImaginary = false;
    String? combinedComplex = null;
    String x1Value;
    String x2Value;

    // Step-by-step solution ke liye steps tayyar karte hain
    final List<String> steps = [
      'Di gayi values: a = $aStr,  b = $bStr,  c = $cStr\nQuadratic Formula: x = (-b ± √(b² - 4ac)) / (2a)',
      'Discriminant (D) nikalna:\nD = b² - 4ac\nD = ($bStr)² - 4($aStr)($cStr)\nD = $bSqStr - ($fourAcStr) = $dFormatted',
    ];

    if (discriminant > 0) {
      // 2. Agar D > 0: do alag real roots
      final double rootD = sqrt(discriminant);
      final double x1 = (-b + rootD) / (2 * a);
      final double x2 = (-b - rootD) / (2 * a);

      nature = 'Real aur alag roots';
      natureColor = const Color(0xFF16A34A); // Green
      x1Value = _formatNumber(x1);
      x2Value = _formatNumber(x2);

      final String sqrtDStr = _formatNumber(rootD);
      steps.add(
        'Kyunke D > 0 hai, do alag real roots honge:\n'
        'x = (-($bStr) ± √$dFormatted) / (2 × $aStr)\n'
        'x = ($negBStr ± $sqrtDStr) / $twoAStr',
      );
      steps.add(
        'x₁ = ($negBStr + $sqrtDStr) / $twoAStr = $x1Value\n'
        'x₂ = ($negBStr - $sqrtDStr) / $twoAStr = $x2Value',
      );
    } else if (discriminant == 0) {
      // 3. Agar D == 0: ek hi (repeated) real root
      final double x = -b / (2 * a);
      final String formattedX = _formatNumber(x);

      nature = 'Real aur barabar roots';
      natureColor = const Color(0xFFEA580C); // Orange
      x1Value = formattedX;
      x2Value = formattedX;

      steps.add(
        'Kyunke D = 0 hai, dono roots barabar (real) honge:\n'
        'x = -b / (2a) = -($bStr) / (2 × $aStr)\n'
        'x₁ = x₂ = $negBStr / $twoAStr = $formattedX',
      );
    } else {
      // 4. Agar D < 0: roots imaginary (complex) honge, rang purple (imaginaryColor) hoga
      nature = 'Imaginary roots';
      natureColor = imaginaryColor;
      isImaginary = true;

      // Agar a, b, c teeno poore numbers (integers) hain to radical form use karo
      if (_isInteger(a) && _isInteger(b) && _isInteger(c)) {
        final Map<String, String> radical = _formatImaginaryRadical(
          a.round(),
          b.round(),
          c.round(),
        );
        final String combined = radical['combined'] ?? '';
        combinedComplex = combined.isEmpty ? null : combined;
        x1Value = radical['x1']!;
        x2Value = radical['x2']!;

        final String nStr = _formatNumber(-discriminant);
        steps.add(
          'Kyunke D < 0 hai, roots imaginary honge:\n'
          'x = (-($bStr) ± i√$nStr) / (2 × $aStr)\n'
          '${radical['simplifyNote']}',
        );
        steps.add(
          combinedComplex != null
              ? '$combinedComplex\nx₁ = $x1Value\nx₂ = $x2Value'
              : 'x₁ = $x1Value\nx₂ = $x2Value',
        );
      } else {
        // Agar kisi me decimal ho to purane decimal format par hi wapas chalo
        final double realPart = -b / (2 * a);
        final double imaginaryPart = (sqrt(-discriminant) / (2 * a)).abs();

        final String p = _formatNumber(realPart);
        final String q = _formatNumber(imaginaryPart);
        final String sqrtNegDStr = _formatNumber(sqrt(-discriminant));

        x1Value = '$p + ${q}i';
        x2Value = '$p - ${q}i';

        steps.add(
          'Kyunke D < 0 hai, roots imaginary (complex) honge:\n'
          'x = (-($bStr) ± √($dFormatted)) / (2 × $aStr)\n'
          'x = ($negBStr ± ${sqrtNegDStr}i) / $twoAStr',
        );
        steps.add(
          'x₁ = $p + ${q}i\n'
          'x₂ = $p - ${q}i',
        );
      }
    }

    setState(() {
      _discriminantText = dFormatted;
      _natureText = nature;
      _natureColor = natureColor;
      _isImaginary = isImaginary;
      _combinedComplexText = combinedComplex;
      _x1Text = x1Value;
      _x2Text = x2Value;
      _steps = steps;
    });
  }

  // Clear button dabane par fields, errors aur result saaf karne wala function
  void _onClearPressed() {
    FocusScope.of(context).unfocus();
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
      _isImaginary = false;
      _combinedComplexText = null;
      _x1Text = null;
      _x2Text = null;
      _steps = [];
    });
  }

  // Result ko clipboard par copy karne wala function
  void _copyResult() {
    if (_discriminantText == null) return;
    final String combinedLine =
        _combinedComplexText != null ? '$_combinedComplexText\n' : '';
    final String textToCopy =
        'Equation: ${_buildLiveEquationPreview()}\n'
        'Discriminant (D): $_discriminantText\n'
        'Nature: $_natureText\n'
        '$combinedLine'
        'x₁ = $_x1Text\n'
        'x₂ = $_x2Text';
    Clipboard.setData(ClipboardData(text: textToCopy));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Result clipboard par copy ho gaya!'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Modern filled style TextField helper (light aur dark mode dono ke mutabiq)
  Widget _buildCoefficientField({
    required TextEditingController controller,
    required String prefixSymbol,
    required String hint,
    String? errorText,
  }) {
    final bool isDark = widget.isDarkMode;
    final Color accentColor =
        isDark ? const Color(0xFFA5B4FC) : const Color(0xFF5B4BDB);
    final Color fieldFill =
        isDark ? const Color(0xFF2A2A3D) : const Color(0xFFF5F3FF);

    return TextField(
      controller: controller,
      // Live equation preview update karne ke liye
      onChanged: (_) => setState(() {}),
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
          fontWeight: FontWeight.normal,
        ),
        errorText: errorText,
        // Bara aur bold prefix label (a, b, c)
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 16, right: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                prefixSymbol,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 20,
                width: 1.2,
                color: isDark ? Colors.white24 : Colors.indigo.shade100,
              ),
            ],
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        filled: true,
        fillColor: fieldFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        // Bina kali border ke rounded corners
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        // Focus par indigo border
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: accentColor,
            width: 1.8,
          ),
        ),
        // Galat input par laal border
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFFDC2626),
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFFDC2626),
            width: 1.8,
          ),
        ),
      ),
    );
  }

  // x1 aur x2 ke liye alag-alag modern root tile widget
  Widget _buildRootTile({required String label, required String value}) {
    final bool isDark = widget.isDarkMode;
    // Imaginary roots hone par purple rang aur border use karte hain
    final Color tileBorderColor = _isImaginary
        ? imaginaryColor.withValues(alpha: 0.45)
        : (isDark ? const Color(0xFFA5B4FC) : const Color(0xFF5B4BDB))
            .withValues(alpha: 0.2);
    final Color valueColor = _isImaginary
        ? imaginaryColor
        : (isDark ? Colors.white : const Color(0xFF1E1B4B));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A3D) : const Color(0xFFF5F3FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: tileBorderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tile ke upar chhota label (x₁ ya x₂)
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 6),
          // Root ki value bade bold font me
          SelectableText(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = widget.isDarkMode;
    // Dark mode me cards 0xFF1E1E2C aur light mode me white
    final Color cardColor = isDark ? const Color(0xFF1E1E2C) : Colors.white;
    final Color innerBoxColor =
        isDark ? const Color(0xFF2A2A3D) : const Color(0xFFF5F3FF);
    final Color accentColor =
        isDark ? const Color(0xFFA5B4FC) : const Color(0xFF5B4BDB);
    final Color titleTextColor =
        isDark ? Colors.white : const Color(0xFF1E1B4B);
    final Color mutedTextColor =
        isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      // SingleChildScrollView taake keyboard khulne par overflow na ho
      body: SingleChildScrollView(
        child: Center(
          // Web aur bari screens par content beech me (max width 500) rakhne ke liye
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. HEADER: Gradient header (indigo se purple), neeche gol kone
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 52, 24, 28),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF5B4BDB), // Indigo
                        Color(0xFF8B5CF6), // Purple
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: Row(
                    children: [
                      // White circle me chhota math icon
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.functions_rounded,
                          color: Color(0xFF5B4BDB),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Bara title
                            Text(
                              'Quadratic Solver',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            // Superscript ² ke saath standard equation
                            Text(
                              'ax² + bx + c = 0',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 15,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Light / Dark mode toggle button
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          onPressed: widget.onToggleTheme,
                          tooltip: isDark ? 'Light mode' : 'Dark mode',
                          icon: Icon(
                            isDark
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 2. INPUT CARD: White/Dark card, bara rounded corner, halka shadow
                      Container(
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: isDark
                                  ? Colors.black38
                                  : const Color(0xFF5B4BDB)
                                      .withValues(alpha: 0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Card ke upar equation ka live preview
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: innerBoxColor,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Equation Preview',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: mutedTextColor,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _buildLiveEquationPreview(),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: accentColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),

                            // 'a' ki value ke liye TextField
                            _buildCoefficientField(
                              controller: _aController,
                              prefixSymbol: 'a',
                              hint: 'a ki value',
                              errorText: _aError,
                            ),
                            const SizedBox(height: 14),

                            // 'b' ki value ke liye TextField
                            _buildCoefficientField(
                              controller: _bController,
                              prefixSymbol: 'b',
                              hint: 'b ki value',
                              errorText: _bError,
                            ),
                            const SizedBox(height: 14),

                            // 'c' ki value ke liye TextField
                            _buildCoefficientField(
                              controller: _cController,
                              prefixSymbol: 'c',
                              hint: 'c ki value',
                              errorText: _cError,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 3. BUTTONS: Bara gradient Solve button (height 54) aur Clear button
                      Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        child: Ink(
                          height: 54,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF5B4BDB),
                                Color(0xFF7C3AED),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF5B4BDB)
                                    .withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: InkWell(
                            onTap: _onSolvePressed,
                            borderRadius: BorderRadius.circular(16),
                            // Dabane par halka ripple/press effect
                            splashColor: Colors.white24,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.calculate_rounded,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'Solve',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Clear outlined button
                      OutlinedButton.icon(
                        onPressed: _onClearPressed,
                        icon: const Icon(Icons.refresh_rounded, size: 20),
                        label: const Text('Clear'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: accentColor,
                          side: BorderSide(
                            color: accentColor.withValues(alpha: 0.4),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      // 4. RESULT CARD: Neeche se slide aur fade animation ke saath
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        transitionBuilder: (child, animation) {
                          final slideAnimation = Tween<Offset>(
                            begin: const Offset(0, 0.12),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ));
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: slideAnimation,
                              child: child,
                            ),
                          );
                        },
                        child: _discriminantText == null
                            ? const SizedBox.shrink(key: ValueKey('empty'))
                            : Padding(
                                key: ValueKey(
                                  '$_discriminantText-$_x1Text-$_x2Text',
                                ),
                                padding: const EdgeInsets.only(top: 22),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: cardColor,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isDark
                                            ? Colors.black38
                                            : const Color(0xFF5B4BDB)
                                                .withValues(alpha: 0.08),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // Result heading aur copy icon button
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Result',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: titleTextColor,
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: _copyResult,
                                            tooltip: 'Result copy karein',
                                            icon: Icon(
                                              Icons.copy_rounded,
                                              size: 20,
                                              color: accentColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),

                                      // Discriminant ek alag rounded box me
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: innerBoxColor,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Discriminant (b² - 4ac)',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                                color: mutedTextColor,
                                              ),
                                            ),
                                            Text(
                                              _discriminantText!,
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: accentColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 14),

                                      // Rangeen nature badge (imaginary hone par halka purple background aur gehra purple text/border)
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _isImaginary
                                                ? (isDark
                                                    ? imaginaryColor
                                                        .withValues(alpha: 0.18)
                                                    : imaginaryBgColor)
                                                : _natureColor!
                                                    .withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: Border.all(
                                              color: _isImaginary
                                                  ? imaginaryColor
                                                  : _natureColor!
                                                      .withValues(alpha: 0.4),
                                            ),
                                          ),
                                          child: Text(
                                            _natureText!,
                                            style: TextStyle(
                                              color: _natureColor,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),

                                      // Agar radical form me combined line ho (m > 1) to ek line me dikhao
                                      if (_combinedComplexText != null) ...[
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 12,
                                          ),
                                          decoration: BoxDecoration(
                                            color: innerBoxColor,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: SelectableText(
                                            _combinedComplexText!,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: _isImaginary
                                                  ? imaginaryColor
                                                  : accentColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                      ],

                                      // x1 aur x2 do alag tiles me
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildRootTile(
                                              label: 'x₁',
                                              value: _x1Text!,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: _buildRootTile(
                                              label: 'x₂',
                                              value: _x2Text!,
                                            ),
                                          ),
                                        ],
                                      ),

                                      // 5. Expandable "Hal ka tareeqa" section
                                      if (_steps.isNotEmpty) ...[
                                        const SizedBox(height: 16),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: innerBoxColor,
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                          child: Theme(
                                            // ExpansionTile ki default lines hatane ke liye
                                            data: Theme.of(context).copyWith(
                                              dividerColor: Colors.transparent,
                                            ),
                                            child: ExpansionTile(
                                              tilePadding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 2,
                                              ),
                                              childrenPadding:
                                                  const EdgeInsets.fromLTRB(
                                                14,
                                                0,
                                                14,
                                                14,
                                              ),
                                              leading: Icon(
                                                Icons.menu_book_rounded,
                                                color: accentColor,
                                                size: 20,
                                              ),
                                              title: Text(
                                                'Hal ka tareeqa',
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                  color: titleTextColor,
                                                ),
                                              ),
                                              iconColor: accentColor,
                                              collapsedIconColor: accentColor,
                                              children: [
                                                for (int i = 0;
                                                    i < _steps.length;
                                                    i++)
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                      top: 10,
                                                    ),
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        // Step number badge
                                                        Container(
                                                          width: 24,
                                                          height: 24,
                                                          alignment:
                                                              Alignment.center,
                                                          decoration:
                                                              BoxDecoration(
                                                            color: accentColor
                                                                .withValues(
                                                              alpha: 0.16,
                                                            ),
                                                            shape:
                                                                BoxShape.circle,
                                                          ),
                                                          child: Text(
                                                            '${i + 1}',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  accentColor,
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 10,
                                                        ),
                                                        // Step ki tafseel
                                                        Expanded(
                                                          child: Text(
                                                            _steps[i],
                                                            style: TextStyle(
                                                              fontSize: 13.5,
                                                              height: 1.5,
                                                              color: isDark
                                                                  ? Colors.grey
                                                                      .shade200
                                                                  : Colors
                                                                      .black87,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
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
        ),
      ),
    );
  }
}
