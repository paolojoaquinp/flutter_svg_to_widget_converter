import 'dart:io';
import 'package:flutter/material.dart';
import 'widgets/converter_header.dart';
import 'widgets/input_output_panels.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();

  Future<void> _loadExample() async {
    try {
      final file = File('Escudo_de_Bolivia.svg');
      if (await file.exists()) {
        final content = await file.readAsString();
        _inputController.text = content;
      } else {
        _inputController.text =
            '<svg width="100" height="100"><circle cx="50" cy="50" r="40" fill="red" /></svg>';
      }
    } catch (e) {
      _inputController.text = 'Error loading example: $e';
    }
  }

  void _convertCode() {
    if (_inputController.text.isEmpty) return;

    final svgCode = _inputController.text;
    final dartCode =
        """
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MySvgWidget extends StatelessWidget {
  const MySvgWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      r'''$svgCode''',
    );
  }
}
""";
    _outputController.text = dartCode;
  }

  @override
  void dispose() {
    _inputController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172B), Color(0xFF1D293D), Color(0xFF0F172B)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConverterHeader(onLoadExample: _loadExample),
              InputOutputPanels(
                inputController: _inputController,
                outputController: _outputController,
                onConvert: _convertCode,
              ),
              const SizedBox(height: 60),
              Center(
                child: Text(
                  'Note: Conversions are approximate and may require manual adjustments for complex code',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
