import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// ============================================================
// ROOT WIDGET - Sets up the app theme and tab navigation
// In Python terms: this is like your FastAPI app = FastAPI()
// ============================================================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit Converter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// ============================================================
// HOME PAGE - Contains the TabBar with 3 tabs
// DefaultTabController manages which tab is active
// ============================================================
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // DefaultTabController: manages tab state (which tab is selected)
    // length: 3 means we have 3 tabs
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Unit Converter'),
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          // TabBar: the row of clickable tabs at the top
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.thermostat), text: 'Temperature'),
              Tab(icon: Icon(Icons.straighten), text: 'Length'),
              Tab(icon: Icon(Icons.scale), text: 'Weight'),
            ],
          ),
        ),
        // TabBarView: the content that changes when you tap a tab
        // Each child corresponds to a tab (same order)
        body: TabBarView(
          children: [
            ConverterTab(
              units: const ['Celsius', 'Fahrenheit', 'Kelvin'],
              convert: convertTemperature,
            ),
            ConverterTab(
              units: const ['Meters', 'Centimeters', 'Feet', 'Inches'],
              convert: convertLength,
            ),
            ConverterTab(
              units: const ['Kilograms', 'Grams', 'Pounds', 'Ounces'],
              convert: convertWeight,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// CONVERTER TAB - Reusable widget for each conversion type
// StatefulWidget because user input changes over time
//
// In Python terms: like a reusable Jinja2 template or
// a React component if you've seen frontend code
// ============================================================
class ConverterTab extends StatefulWidget {
  // 'final' = immutable after construction (like Python's frozen dataclass)
  final List<String> units;
  // Function type: takes (double, String, String) returns double
  // In Python: Callable[[float, str, str], float]
  final double Function(double value, String from, String to) convert;

  const ConverterTab({
    super.key,
    required this.units,
    required this.convert,
  });

  @override
  State<ConverterTab> createState() => _ConverterTabState();
}

class _ConverterTabState extends State<ConverterTab> {
  // TextEditingController: controls and reads a text input field
  // Similar to how you'd track form state in a web framework
  final TextEditingController _controller = TextEditingController();

  // 'late' = will be initialized before use (like a lazy property)
  late String _fromUnit;
  late String _toUnit;
  String _result = '';

  @override
  void initState() {
    super.initState();
    // widget.units accesses the parent widget's 'units' property
    // like self.units in Python
    _fromUnit = widget.units[0];
    _toUnit = widget.units[1];
  }

  // Called whenever input changes - recalculates the conversion
  void _doConversion() {
    // setState() tells Flutter: "something changed, rebuild the UI"
    // Without this, the screen won't update (unlike Python print)
    setState(() {
      final input = double.tryParse(_controller.text);
      if (input == null) {
        _result = _controller.text.isEmpty ? '' : 'Enter a valid number';
        return;
      }
      final output = widget.convert(input, _fromUnit, _toUnit);
      // toStringAsFixed(4) = like Python's f"{value:.4f}"
      _result = '${input.toStringAsFixed(2)} $_fromUnit = ${output.toStringAsFixed(4)} $_toUnit';
    });
  }

  // dispose() = cleanup when widget is removed (like Python's __del__ or context manager __exit__)
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // build() = generates the UI tree. Called every time setState() runs.
  @override
  Widget build(BuildContext context) {
    // Padding: adds space around its child (like CSS padding)
    return Padding(
      padding: const EdgeInsets.all(24.0),
      // Column: arranges children vertically (like a vertical flexbox)
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),

          // --- INPUT FIELD ---
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Enter value',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.input),
            ),
            // onChanged fires every keystroke (like an event listener)
            onChanged: (_) => _doConversion(),
          ),

          const SizedBox(height: 24),

          // --- FROM/TO DROPDOWNS ---
          // Row: arranges children horizontally (like horizontal flexbox)
          Row(
            children: [
              // Expanded: takes up remaining space equally
              Expanded(
                child: _buildDropdown(
                  label: 'From',
                  value: _fromUnit,
                  onChanged: (val) {
                    setState(() {
                      _fromUnit = val!;
                      _doConversion();
                    });
                  },
                ),
              ),
              // Swap button between the two dropdowns
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: IconButton(
                  icon: const Icon(Icons.swap_horiz, size: 32),
                  onPressed: () {
                    setState(() {
                      final temp = _fromUnit;
                      _fromUnit = _toUnit;
                      _toUnit = temp;
                      _doConversion();
                    });
                  },
                ),
              ),
              Expanded(
                child: _buildDropdown(
                  label: 'To',
                  value: _toUnit,
                  onChanged: (val) {
                    setState(() {
                      _toUnit = val!;
                      _doConversion();
                    });
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // --- RESULT DISPLAY ---
          if (_result.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _result,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  // Helper method to build dropdown widgets (avoids repeating code)
  // In Python you'd extract this into a helper function too
  Widget _buildDropdown({
    required String label,
    required String value,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      // .map() = like Python's [Item(x) for x in list]
      items: widget.units.map((unit) {
        return DropdownMenuItem(value: unit, child: Text(unit));
      }).toList(),
      onChanged: onChanged,
    );
  }
}

// ============================================================
// CONVERSION FUNCTIONS
// Pure logic - no UI code. Just like Python functions!
// These could live in a separate file (like a utils.py)
// ============================================================

double convertTemperature(double value, String from, String to) {
  if (from == to) return value;

  // First convert everything to Celsius (base unit)
  double celsius;
  switch (from) {
    case 'Celsius':
      celsius = value;
    case 'Fahrenheit':
      celsius = (value - 32) * 5 / 9;
    case 'Kelvin':
      celsius = value - 273.15;
    default:
      return value;
  }

  // Then convert from Celsius to target unit
  switch (to) {
    case 'Celsius':
      return celsius;
    case 'Fahrenheit':
      return celsius * 9 / 5 + 32;
    case 'Kelvin':
      return celsius + 273.15;
    default:
      return value;
  }
}

// Length: convert to meters first (base unit), then to target
double convertLength(double value, String from, String to) {
  if (from == to) return value;

  // Map each unit to its value in meters
  // Like Python: factors = {'Meters': 1.0, 'Centimeters': 0.01, ...}
  const factors = {
    'Meters': 1.0,
    'Centimeters': 0.01,
    'Feet': 0.3048,
    'Inches': 0.0254,
  };

  final meters = value * factors[from]!;  // ! = "I know this isn't null"
  return meters / factors[to]!;
}

// Weight: convert to kilograms first (base unit), then to target
double convertWeight(double value, String from, String to) {
  if (from == to) return value;

  const factors = {
    'Kilograms': 1.0,
    'Grams': 0.001,
    'Pounds': 0.453592,
    'Ounces': 0.0283495,
  };

  final kilograms = value * factors[from]!;
  return kilograms / factors[to]!;
}
