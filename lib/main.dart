import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CalcLite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF0D9488), // Clinical Teal
        scaffoldBackgroundColor: const Color(0xFF0F172A), // Slate 900
        fontFamily: 'Inter',
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String input = '';
  String result = '0';

  void onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        input = '';
        result = '0';
      } else if (value == '=') {
        try {
          if (input.isEmpty) return;

          String finalInput = input.replaceAll('×', '*').replaceAll('÷', '/');

          GrammarParser p = GrammarParser();
          Expression exp = p.parse(finalInput);
          ContextModel cm = ContextModel();
          double eval = exp.evaluate(EvaluationType.REAL, cm);

          // Format result
          if (eval == eval.toInt()) {
            result = eval.toInt().toString();
          } else {
            result = eval.toStringAsFixed(4).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
          }
        } catch (e) {
          result = 'Error';
        }
      } else {
        // Prevent multiple operators in a row
        if (input.isNotEmpty && _isOperator(value) && _isOperator(input[input.length - 1])) {
          input = input.substring(0, input.length - 1) + value;
        } else {
          input += value;
        }
      }
    });
  }

  bool _isOperator(String char) {
    return ['+', '-', '×', '÷'].contains(char);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E293B),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  'CALCLITE',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 4,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
              ),

              // Display Section with Glassmorphism
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              reverse: true,
                              child: Text(
                                input,
                                style: TextStyle(
                                  fontSize: 28,
                                  color: Colors.white.withValues(alpha: 0.6),
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              reverse: true,
                              child: Text(
                                result,
                                style: const TextStyle(
                                  fontSize: 64,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Buttons Section
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    children: [
                      _buildButtonRow(['C', '÷', '×', '-']),
                      _buildButtonRow(['7', '8', '9', '+']),
                      _buildButtonRow(['4', '5', '6', '.']),
                      _buildButtonRow(['1', '2', '3', '=']),
                      _buildButtonRow(['0']),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButtonRow(List<String> buttons) {
    return Expanded(
      child: Row(
        children: buttons.map((e) => _buildButton(e)).toList(),
      ),
    );
  }

  Widget _buildButton(String text) {
    bool isOperator = _isOperator(text) || text == 'C' || text == '=';
    bool isSpecial = text == '=' || text == 'C';
    
    Color btnColor;
    if (text == '=') {
      btnColor = const Color(0xFF0D9488); // Clinical Teal
    } else if (text == 'C') {
      btnColor = Colors.redAccent.withValues(alpha: 0.8);
    } else if (isOperator) {
      btnColor = Colors.white.withValues(alpha: 0.1);
    } else {
      btnColor = Colors.white.withValues(alpha: 0.05);
    }

    return Expanded(
      flex: text == '0' ? 1 : 1, // Simple layout for now
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onButtonPressed(text),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: btnColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.05),
                  width: 1,
                ),
                boxShadow: text == '=' 
                  ? [
                      BoxShadow(
                        color: const Color(0xFF0D9488).withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      )
                    ]
                  : null,
              ),
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: isSpecial ? FontWeight.bold : FontWeight.w500,
                  color: isSpecial || isOperator ? Colors.white : Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
