import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'calculator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Калькулятор КЗ',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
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
  final _currentKz = TextEditingController();
  final _shutdownTime = TextEditingController();
  final _calculatedLoad = TextEditingController();
  final _nominalVoltage = TextEditingController();
  final _economicCurrentDensity = TextEditingController();
  final _powerKz = TextEditingController();

  CalculationResults? _results;
  bool _showResults = false;

  @override
  void dispose() {
    _currentKz.dispose();
    _shutdownTime.dispose();
    _calculatedLoad.dispose();
    _nominalVoltage.dispose();
    _economicCurrentDensity.dispose();
    _powerKz.dispose();
    super.dispose();
  }

  void _calculate() {
    final inputData = InputData(
      currentKz: double.tryParse(_currentKz.text) ?? 0.0,
      shutdownTime: double.tryParse(_shutdownTime.text) ?? 0.0,
      calculatedLoad: double.tryParse(_calculatedLoad.text) ?? 0.0,
      nominalVoltage: double.tryParse(_nominalVoltage.text) ?? 0.0,
      economicCurrentDensity:
          double.tryParse(_economicCurrentDensity.text) ?? 0.0,
      powerKz: double.tryParse(_powerKz.text) ?? 0.0,
    );
    setState(() {
      _results = Calculator.calculate(inputData);
      _showResults = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            Text(
              'Калькулятор для розрахунку струму трифазного КЗ, струму однофазного КЗ, та перевірки на термічну та динамічну стійкість',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 20,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _InputField(
              controller: _currentKz,
              label: 'Струм КЗ, kA',
            ),
            _InputField(
              controller: _shutdownTime,
              label: 'Фіктивний час вимикання струму КЗ, c',
            ),
            _InputField(
              controller: _calculatedLoad,
              label: 'Розрахункове навантаження, кВ * А',
            ),
            _InputField(
              controller: _nominalVoltage,
              label: 'Номінальна напруга, кВ',
            ),
            _InputField(
              controller: _economicCurrentDensity,
              label: 'Економічна густина струму, А/мм²',
            ),
            _InputField(
              controller: _powerKz,
              label: 'Потужність КЗ, МВ * А',
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              height: 56,
              child: FilledButton(
                onPressed: _calculate,
                child: const Text('Розрахувати', style: TextStyle(fontSize: 18)),
              ),
            ),
            if (_showResults && _results != null) ...[
              const SizedBox(height: 32),
              _ResultsSection(results: _results!),
            ],
          ],
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const _InputField({
    required this.controller,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[\d\.\-]')),
        ],
      ),
    );
  }
}

class _ResultsSection extends StatelessWidget {
  final CalculationResults results;

  const _ResultsSection({required this.results});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Результати розрахунків',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        _ResultCard(
          title: 'Завдання 7.1',
          items: [
            ('Розрахунковий струм для нормального режиму, A',
                results.designatedCurrentForNormal),
            ('Розрахунковий струм для аварійного режиму, A',
                results.designatedCurrentForEmergency),
            ('Економічний переріз, мм^2', results.economicCrossSection),
            ('Переріз, мм^2', results.section),
          ],
        ),
        _ResultCard(
          title: 'Завдання 7.2',
          items: [
            ('Початкове діюче значення струму трифазного КЗ, кА', results.ip0),
          ],
        ),
        _ResultCard(
          title: 'Завдання 7.4 (Приведені до напруги 110 кВ)',
          items: [
            ('Струм трифазного КЗ на шинах 10 кВ в нормальному режимі, А',
                results.iSh3),
            ('Струм двофазного КЗ на шинах 10 кВ в нормальному режимі, А',
                results.iSh2),
            ('Струм трифазного КЗ на шинах 10 кВ в мінімальному режимі, А',
                results.iShMin3),
            ('Струм двофазного КЗ на шинах 10 кВ в мінімальному режимі, А',
                results.iShMin2),
          ],
        ),
        _ResultCard(
          title: 'Дійсні струми на шинах 10 кВ',
          items: [
            ('Струм трифазного КЗ (нормальний режим), А', results.iShN3),
            ('Струм двофазного КЗ (нормальний режим), А', results.iShN2),
            ('Струм трифазного КЗ (мінімальний режим), А', results.iShNMin3),
            ('Струм двофазного КЗ (мінімальний режим), А', results.iShNMin2),
          ],
        ),
        _ResultCard(
          title: 'Струми на відхідних лініях 10 кВ',
          items: [
            ('Струм трифазного КЗ (нормальний режим), А', results.iLN3),
            ('Струм двофазного КЗ (нормальний режим), А', results.iLN2),
            ('Струм трифазного КЗ (мінімальний режим), А', results.iLNMin3),
            ('Струм двофазного КЗ (мінімальний режим), А', results.iLNMin2),
          ],
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String title;
  final List<(String, double)> items;

  const _ResultCard({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                  ),
            ),
            const SizedBox(height: 8),
            ...items.map((e) {
              final (label, value) = e;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(label),
                    ),
                    const SizedBox(width: 8),
                    Text(value.toStringAsFixed(1)),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
