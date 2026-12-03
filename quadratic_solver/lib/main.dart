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

  @override
  void dispose() {
    // Jab screen band ho to memory bachane ke liye controllers dispose karte hain
    _aController.dispose();
    _bController.dispose();
    _cController.dispose();
    super.dispose();
  }

  // Ek helper method jo a, b, c ke liye ek jaisa TextField banata hai
  Widget _buildCoefficientField({
    required TextEditingController controller,
    required String label,
    required String hint,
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
                          ),
                          const SizedBox(height: 14),

                          // 'b' ki value ke liye TextField
                          _buildCoefficientField(
                            controller: _bController,
                            label: 'Value of b (x)',
                            hint: 'Maslan: -5, 4, 0',
                          ),
                          const SizedBox(height: 14),

                          // 'c' ki value ke liye TextField
                          _buildCoefficientField(
                            controller: _cController,
                            label: 'Value of c (constant)',
                            hint: 'Maslan: 6, -3, 2.5',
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
                          // Abhi button kuch nahi karega (sirf UI hai)
                          onPressed: () {},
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
                          // Abhi button kuch nahi karega (sirf UI hai)
                          onPressed: () {},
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
