import 'package:flutter/material.dart';

void main() {
  runApp(const FuturisticCalculatorApp());
}

class FuturisticCalculatorApp extends StatelessWidget {
  const FuturisticCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jhnn calculeitor xd',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'Roboto',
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
  String _display = '0';
  double? _firstValue;
  String? _operator;
  bool _shouldResetDisplay = false;

  final List<List<_CalcButtonData>> _layout = [
    [
      _CalcButtonData('C', type: _ButtonType.clear),
      _CalcButtonData('⌫', type: _ButtonType.clear),
      _CalcButtonData('%', type: _ButtonType.operator),
      _CalcButtonData('÷', type: _ButtonType.operator),
    ],
    [
      _CalcButtonData('7'),
      _CalcButtonData('8'),
      _CalcButtonData('9'),
      _CalcButtonData('×', type: _ButtonType.operator),
    ],
    [
      _CalcButtonData('4'),
      _CalcButtonData('5'),
      _CalcButtonData('6'),
      _CalcButtonData('-', type: _ButtonType.operator),
    ],
    [
      _CalcButtonData('1'),
      _CalcButtonData('2'),
      _CalcButtonData('3'),
      _CalcButtonData('+', type: _ButtonType.operator),
    ],
    [
      _CalcButtonData('0', flex: 2),
      _CalcButtonData('.'),
      _CalcButtonData('=', type: _ButtonType.equals),
    ],
  ];

  void _onButtonTap(String label) {
    setState(() {
      if (_isNumber(label) || label == '.') {
        _handleNumberInput(label);
        return;
      }

      switch (label) {
        case 'C':
          _clearAll();
          break;
        case '⌫':
          _deleteLast();
          break;
        case '+':
        case '-':
        case '×':
        case '÷':
        case '%':
          _setOperator(label);
          break;
        case '=':
          _calculateResult();
          break;
      }
    });
  }

  void _handleNumberInput(String input) {
    if (_shouldResetDisplay) {
      _display = '0';
      _shouldResetDisplay = false;
    }

    if (input == '.' && _display.contains('.')) return;

    if (_display == '0' && input != '.') {
      _display = input;
      return;
    }

    _display += input;
  }

  void _setOperator(String op) {
    if (_operator != null && !_shouldResetDisplay) {
      _calculateResult();
    }
    _firstValue = double.tryParse(_display) ?? 0;
    _operator = op;
    _shouldResetDisplay = true;
  }

  void _calculateResult() {
    if (_operator == null || _firstValue == null) return;

    final secondValue = double.tryParse(_display) ?? 0;
    double result = _displayAsDouble();

    switch (_operator) {
      case '+':
        result = _firstValue! + secondValue;
        break;
      case '-':
        result = _firstValue! - secondValue;
        break;
      case '×':
        result = _firstValue! * secondValue;
        break;
      case '÷':
        if (secondValue == 0) {
          _display = 'Error';
          _operator = null;
          _firstValue = null;
          _shouldResetDisplay = true;
          return;
        }
        result = _firstValue! / secondValue;
        break;
      case '%':
        result = _firstValue! % secondValue;
        break;
    }

    _display = _formatResult(result);
    _operator = null;
    _firstValue = null;
    _shouldResetDisplay = true;
  }

  void _deleteLast() {
    if (_shouldResetDisplay || _display == 'Error') {
      _display = '0';
      _shouldResetDisplay = false;
      return;
    }

    if (_display.length <= 1) {
      _display = '0';
      return;
    }
    _display = _display.substring(0, _display.length - 1);
  }

  void _clearAll() {
    _display = '0';
    _firstValue = null;
    _operator = null;
    _shouldResetDisplay = false;
  }

  bool _isNumber(String input) => int.tryParse(input) != null;

  double _displayAsDouble() => double.tryParse(_display) ?? 0;

  String _formatResult(double value) {
    if (value.isInfinite || value.isNaN) return 'Error';
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(6).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  alignment: Alignment.bottomRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _display,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 88,
                        height: 1,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ..._layout.map((row) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: row.map((button) {
                      return Expanded(
                        flex: button.flex,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: _CalculatorButton(
                            label: button.label,
                            type: button.type,
                            onTap: _onButtonTap,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

enum _ButtonType { number, operator, clear, equals }

class _CalcButtonData {
  const _CalcButtonData(this.label, {this.type = _ButtonType.number, this.flex = 1});

  final String label;
  final _ButtonType type;
  final int flex;
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({
    required this.label,
    required this.type,
    required this.onTap,
  });

  final String label;
  final _ButtonType type;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final style = _styleByType(type);
    final isZeroWideButton = label == '0';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(isZeroWideButton ? 40 : 100),
        onTap: () => onTap(label),
        child: Container(
          height: 78,
          decoration: BoxDecoration(
            color: style.fillColor,
            shape: isZeroWideButton ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: isZeroWideButton ? BorderRadius.circular(40) : null,
          ),
          child: Align(
            alignment: isZeroWideButton ? Alignment.centerLeft : Alignment.center,
            child: Padding(
              padding: EdgeInsets.only(left: isZeroWideButton ? 28 : 0),
              child: Text(
                label,
                style: TextStyle(
                  color: style.textColor,
                  fontSize: 34,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  _ButtonVisualStyle _styleByType(_ButtonType type) {
    switch (type) {
      case _ButtonType.operator:
        return const _ButtonVisualStyle(
          fillColor: Color(0xFFFF9F0A),
          textColor: Colors.white,
        );
      case _ButtonType.clear:
        return const _ButtonVisualStyle(
          fillColor: Color(0xFFA5A5A5),
          textColor: Colors.black,
        );
      case _ButtonType.equals:
        return const _ButtonVisualStyle(
          fillColor: Color(0xFFFF9F0A),
          textColor: Colors.white,
        );
      case _ButtonType.number:
        return const _ButtonVisualStyle(
          fillColor: Color(0xFF333333),
          textColor: Colors.white,
        );
    }
  }
}

class _ButtonVisualStyle {
  const _ButtonVisualStyle({
    required this.fillColor,
    required this.textColor,
  });

  final Color fillColor;
  final Color textColor;
}
