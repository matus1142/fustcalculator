// main.dart - Flutter Calculator App using Rust FFI
import 'dart:ffi' as ffi;
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;

void main() {
  runApp(const CalculatorApp());
}

// Define the function signatures from Rust
typedef AddNative = ffi.Double Function(ffi.Double a, ffi.Double b);
typedef SubtractNative = ffi.Double Function(ffi.Double a, ffi.Double b);
typedef MultiplyNative = ffi.Double Function(ffi.Double a, ffi.Double b);
typedef DivideNative = ffi.Double Function(ffi.Double a, ffi.Double b);

// Define the Dart function signatures
typedef AddDart = double Function(double a, double b);
typedef SubtractDart = double Function(double a, double b);
typedef MultiplyDart = double Function(double a, double b);
typedef DivideDart = double Function(double a, double b);

class CalculatorFFI {
  late final AddDart add;
  late final SubtractDart subtract;
  late final MultiplyDart multiply;
  late final DivideDart divide;

  CalculatorFFI() {
    // Load the library based on platform
    final ffi.DynamicLibrary lib = _loadLibrary();

    // Look up the functions
    add = lib.lookupFunction<AddNative, AddDart>('add');
    subtract = lib.lookupFunction<SubtractNative, SubtractDart>('subtract');
    multiply = lib.lookupFunction<MultiplyNative, MultiplyDart>('multiply');
    divide = lib.lookupFunction<DivideNative, DivideDart>('divide');
  }

  ffi.DynamicLibrary _loadLibrary() {
    if (Platform.isAndroid) {
      return ffi.DynamicLibrary.open('libcalculator.so');
    } else if (Platform.isLinux) {
      return ffi.DynamicLibrary.open('libcalculator.so');
    } else if (Platform.isWindows) {
      return ffi.DynamicLibrary.open('calculator.dll');
    } else if (Platform.isMacOS) {
      return ffi.DynamicLibrary.open('libcalculator.dylib');
    } else {
      throw UnsupportedError('Platform not supported');
    }
  }
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rust FFI Calculator',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorFFI calculator = CalculatorFFI();
  final TextEditingController _num1Controller = TextEditingController();
  final TextEditingController _num2Controller = TextEditingController();
  String _result = '';

  void _calculate(String operation) {
    final double num1 = double.tryParse(_num1Controller.text) ?? 0;
    final double num2 = double.tryParse(_num2Controller.text) ?? 0;
    double result;

    switch (operation) {
      case 'add':
        result = calculator.add(num1, num2);
        break;
      case 'subtract':
        result = calculator.subtract(num1, num2);
        break;
      case 'multiply':
        result = calculator.multiply(num1, num2);
        break;
      case 'divide':
        result = calculator.divide(num1, num2);
        break;
      default:
        result = 0;
    }

    setState(() {
      _result = result.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rust FFI Calculator'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _num1Controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'First Number',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _num2Controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Second Number',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => _calculate('add'),
                  child: const Text('+'),
                ),
                ElevatedButton(
                  onPressed: () => _calculate('subtract'),
                  child: const Text('-'),
                ),
                ElevatedButton(
                  onPressed: () => _calculate('multiply'),
                  child: const Text('×'),
                ),
                ElevatedButton(
                  onPressed: () => _calculate('divide'),
                  child: const Text('÷'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Result: $_result',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _num1Controller.dispose();
    _num2Controller.dispose();
    super.dispose();
  }
}
