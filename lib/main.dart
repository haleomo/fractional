import 'package:flutter/material.dart';

void main() {
  runApp(const FractionalMeasureApp());
}

class FractionalMeasureApp extends StatelessWidget {
  const FractionalMeasureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fractional Measure Finder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const MeasureSelectionPage(),
    );
  }
}

class MeasureSelectionPage extends StatefulWidget {
  const MeasureSelectionPage({super.key});

  @override
  State<MeasureSelectionPage> createState() => _MeasureSelectionPageState();
}

class _MeasureSelectionPageState extends State<MeasureSelectionPage> {
  static const double minInches = 0.0;
  static const double maxInches = 1.0;
  double _selectedInches = 0.5;

  @override
  Widget build(BuildContext context) {
    final neighbors = buildNeighborValues(_selectedInches);
    final selectedLabel = formatInches(_selectedInches);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Imperial Measure Finder'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.offline_bolt, color: Colors.green, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Client-only mode: all calculations run locally in this app. No backend server is used.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.green.shade900,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Pick a measurement and compare the neighboring fractions.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: Colors.indigo.withValues(alpha: 0.15)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                  child: Column(
                    children: [
                      Text(
                        'Selected value',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.indigo.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        selectedLabel,
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _VerticalFractionSlider(
                            value: _selectedInches,
                            min: minInches,
                            max: maxInches,
                            onChanged: (value) {
                              setState(() {
                                _selectedInches = _snapTo16th(value);
                              });
                            },
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _NeighborTable(selectedInches: _selectedInches),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${formatInches(minInches)} to ${formatInches(maxInches)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _FractionColumn(
                      title: 'Slightly smaller',
                      values: neighbors.below,
                      accentColor: Colors.blueGrey,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _FractionColumn(
                      title: 'Slightly larger',
                      values: neighbors.above,
                      accentColor: Colors.deepOrange,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FractionColumn extends StatelessWidget {
  const _FractionColumn({
    required this.title,
    required this.values,
    required this.accentColor,
  });

  final String title;
  final List<double> values;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 8),
          ...values.map(
            (value) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                formatInches(value),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NeighborTable extends StatelessWidget {
  const _NeighborTable({required this.selectedInches});

  final double selectedInches;

  @override
  Widget build(BuildContext context) {
    final rows = [
      _NeighborRow(label: '-1/8"', value: _clampToRange(selectedInches - (1 / 8))),
      _NeighborRow(label: '-1/16"', value: _clampToRange(selectedInches - (1 / 16))),
      _NeighborRow(label: '-1/32"', value: _clampToRange(selectedInches - (1 / 32))),
      _NeighborRow(label: '-1/64"', value: _clampToRange(selectedInches - (1 / 64))),
      _NeighborRow(label: '0', value: selectedInches),
      _NeighborRow(label: '+1/64"', value: _clampToRange(selectedInches + (1 / 64))),
      _NeighborRow(label: '+1/32"', value: _clampToRange(selectedInches + (1 / 32))),
      _NeighborRow(label: '+1/16"', value: _clampToRange(selectedInches + (1 / 16))),
      _NeighborRow(label: '+1/8"', value: _clampToRange(selectedInches + (1 / 8))),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.indigo.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nearby values',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade700,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Offset')),
                DataColumn(label: Text('Imperial\nFractions')),
                DataColumn(label: Text('Imperial\nDecimal')),
                DataColumn(label: Text('Metric (mm)')),
              ],
              rows: rows
                  .map(
                    (row) => DataRow(
                      cells: [
                        DataCell(Text(row.label)),
                        DataCell(Text(formatInches(row.value))),
                        DataCell(Text(row.value.toStringAsFixed(4))),
                        DataCell(Text(formatMillimeters(row.value))),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _NeighborRow {
  const _NeighborRow({required this.label, required this.value});

  final String label;
  final double value;
}

class _VerticalFractionSlider extends StatelessWidget {
  const _VerticalFractionSlider({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final tickValues = List<double>.generate(17, (index) => min + ((max - min) / 16) * index);

    return SizedBox(
      width: 120,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.only(left: 8, right: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: Colors.indigo.withValues(alpha: 0.06),
                border: Border.all(color: Colors.indigo.withValues(alpha: 0.15)),
              ),
            ),
          ),
          Positioned(
            top: 8,
            bottom: 8,
            right: 16,
            child: IgnorePointer(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: tickValues.map((tickValue) {
                  final label = formatInches(tickValue);
                  return Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 9,
                      color: Colors.indigo.shade700,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Positioned(
            top: 12,
            bottom: 12,
            left: 20,
            right: 62,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: Colors.indigo,
                inactiveTrackColor: Colors.indigo.withValues(alpha: 0.15),
                thumbColor: Colors.white,
                overlayColor: Colors.indigo.withValues(alpha: 0.2),
                trackHeight: 8,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
              ),
              child: RotatedBox(
                quarterTurns: 1,
                child: Slider(
                  value: value,
                  min: min,
                  max: max,
                  divisions: 16,
                  label: formatInches(value),
                  onChanged: onChanged,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MeasurementRange {
  const MeasurementRange({required this.below, required this.above});

  final List<double> below;
  final List<double> above;
}

MeasurementRange buildNeighborValues(double selectedInches) {
  final base64 = (selectedInches * 64).round();
  final below = [
    _clampToRange((base64 - 1) / 64),
    _clampToRange((base64 - 2) / 64),
    _clampToRange((base64 - 4) / 64),
    _clampToRange((base64 - 8) / 64),
  ];
  final above = [
    _clampToRange((base64 + 1) / 64),
    _clampToRange((base64 + 2) / 64),
    _clampToRange((base64 + 4) / 64),
    _clampToRange((base64 + 8) / 64),
  ];

  return MeasurementRange(below: below, above: above);
}

double _snapTo16th(double value) {
  final snapped = (value * 16).round() / 16;
  return _clampToRange(snapped);
}

double _clampToRange(double value) {
  return value.clamp(0.0, 1.0);
}

String formatInches(double valueInches) {
  final whole = valueInches.floor();
  final fractional = valueInches - whole;
  final numerator = ((fractional * 64).round()).abs();

  if (numerator == 0) {
    return '$whole"';
  }

  int denominator = 64;
  int gcd(int a, int b) {
    while (b != 0) {
      final temp = a % b;
      a = b;
      b = temp;
    }
    return a;
  }

  final divisor = gcd(numerator, denominator);
  final reducedNumerator = numerator ~/ divisor;
  final reducedDenominator = denominator ~/ divisor;

  if (whole == 0) {
    return '$reducedNumerator/$reducedDenominator"';
  }

  return '$whole $reducedNumerator/$reducedDenominator"';
}

String formatMillimeters(double valueInches) {
  final millimeters = valueInches * 25.4;
  return '${millimeters.toStringAsFixed(1)} mm';
}