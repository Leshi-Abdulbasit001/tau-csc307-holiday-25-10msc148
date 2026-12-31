import 'package:flutter/material.dart';
void main() => runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: const DefaultTabController(length: 2, child: Home())));

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Converter & CGPA'), bottom: const TabBar(tabs: [
        Tab(icon: Icon(Icons.swap_horiz), text: 'Unit converter'),
        Tab(icon: Icon(Icons.calculate), text: 'CGPA calculator'),
      ])),
      body: const TabBarView(children: [Converter(), Gpa()]));
}

class Converter extends StatefulWidget {
  const Converter({super.key});
  @override
  State<Converter> createState() => _ConverterState();
}

class _ConverterState extends State<Converter> with AutomaticKeepAliveClientMixin {
  static const types = ['°C to °F', '°F to °C', 'Metres to feet', 'Feet to metres', 'Kg to lb', 'Lb to kg'];
  String type = types.first, input = '';
  @override
  bool get wantKeepAlive => true;

  String get result {
    if (input.isEmpty) return 'Type a number to see the result';
    final x = double.tryParse(input);
    if (x == null || !x.isFinite) return 'Please enter a valid number';
    if (x < 0 && types.indexOf(type) > 1) return 'Length and weight cannot be negative';
    final y = switch (types.indexOf(type)) {
      0 => x * 9 / 5 + 32,
      1 => (x - 32) * 5 / 9,
      2 => x * 3.28084,
      3 => x / 3.28084,
      4 => x * 2.20462,
      _ => x / 2.20462,
    };
    return 'Result: ${y.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListView(padding: const EdgeInsets.all(16), children: [
      DropdownButton<String>(value: type, isExpanded: true,
          items: [for (final t in types) DropdownMenuItem(value: t, child: Text(t))],
          onChanged: (v) => setState(() => type = v!)),
      TextField(
          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
          decoration: const InputDecoration(labelText: 'Value to convert'),
          onChanged: (v) => setState(() => input = v.trim())),
      const SizedBox(height: 24),
      Text(result, style: Theme.of(context).textTheme.headlineSmall),
    ]);
  }
}

class Gpa extends StatefulWidget {
  const Gpa({super.key});
  @override
  State<Gpa> createState() => _GpaState();
}

class _GpaState extends State<Gpa> with AutomaticKeepAliveClientMixin {
  static const points = {'A': 5, 'B': 4, 'C': 3, 'D': 2, 'E': 1, 'F': 0};
  final form = GlobalKey<FormState>();
  final code = TextEditingController(), unit = TextEditingController();
  final courses = <({String code, int unit, String grade})>[];
  String grade = 'A';
  @override
  bool get wantKeepAlive => true;

  void add() {
    if (!form.currentState!.validate()) return;
    setState(() => courses.add((code: code.text.trim(), unit: int.parse(unit.text), grade: grade)));
    code.clear();
    unit.clear();
  }

  @override
  void dispose() {
    code.dispose();
    unit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final units = courses.fold(0, (s, c) => s + c.unit);
    final total = courses.fold(0, (s, c) => s + c.unit * points[c.grade]!);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(units == 0 ? 'Add your courses below' : 'CGPA: ${(total / units).toStringAsFixed(2)} / 5.00  ($units units)',
          style: Theme.of(context).textTheme.headlineSmall),
      Form(key: form, child: Column(children: [
        TextFormField(controller: code,
            decoration: const InputDecoration(labelText: 'Course code, e.g. CSC 307'),
            validator: (v) => v!.trim().isEmpty ? 'Enter a course code' : null),
        TextFormField(controller: unit, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Credit units (1 to 6)'),
            validator: (v) {
              final n = int.tryParse(v!);
              return n == null || n < 1 || n > 6 ? 'Enter a whole number from 1 to 6' : null;
            }),
        DropdownButtonFormField<String>(initialValue: grade,
            decoration: const InputDecoration(labelText: 'Grade'),
            items: [for (final g in points.keys) DropdownMenuItem(value: g, child: Text(g))],
            onChanged: (v) => grade = v!),
      ])),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: add, icon: const Icon(Icons.add), label: const Text('Add course')),
      for (final c in courses)
        ListTile(title: Text(c.code), subtitle: Text('${c.unit} units, grade ${c.grade}'),
            trailing: IconButton(tooltip: 'Remove', icon: const Icon(Icons.delete),
                onPressed: () => setState(() => courses.remove(c)))),
    ]);
  }
}
