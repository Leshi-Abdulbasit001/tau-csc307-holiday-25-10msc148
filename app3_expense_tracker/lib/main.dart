import 'package:flutter/material.dart';
void main() => runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.green),
    home: const Home()));

const categories = ['Food', 'Transport', 'Data', 'Other'];

class Tx {
  Tx(this.title, this.amount, this.category, this.income, this.date);
  final String title, category;
  final double amount;
  final bool income;
  final DateTime date;
}

String naira(double v) => '₦${v.toStringAsFixed(2)}';
String day(DateTime d) => '${d.day}/${d.month}/${d.year}';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final all = <Tx>[];
  String filter = 'All';
  double sum(bool income) => all.where((t) => t.income == income).fold(0, (s, t) => s + t.amount);

  Future<void> add() async {
    final tx = await Navigator.push<Tx>(context, MaterialPageRoute(builder: (_) => const AddScreen()));
    if (tx != null) setState(() => all.insert(0, tx));
  }

  void remove(Tx t) {
    final i = all.indexOf(t);
    setState(() => all.removeAt(i));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${t.title} deleted'),
        action: SnackBarAction(label: 'Undo', onPressed: () => setState(() => all.insert(i.clamp(0, all.length), t)))));
  }

  @override
  Widget build(BuildContext context) {
    final shown = all.where((t) =>
        filter == 'All' || (filter == 'Income' && t.income) ||
        (filter == 'Expense' && !t.income) || t.category == filter).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('My Budget')),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: add, icon: const Icon(Icons.add), label: const Text('Add transaction')),
      body: Column(children: [
        Card(margin: const EdgeInsets.all(12), child: ListTile(
            title: Text('Balance: ${naira(sum(true) - sum(false))}'),
            subtitle: Text('Income: ${naira(sum(true))}\nExpenses: ${naira(sum(false))}'))),
        Wrap(spacing: 8, children: [
          for (final f in ['All', 'Income', 'Expense', ...categories])
            ChoiceChip(label: Text(f), selected: filter == f, onSelected: (_) => setState(() => filter = f)),
        ]),
        const Text('Swipe a transaction to delete it'),
        Expanded(child: shown.isEmpty
            ? const Center(child: Text('Nothing here yet. Tap "Add transaction".'))
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 90),
                itemCount: shown.length,
                itemBuilder: (_, i) {
                  final t = shown[i];
                  return Dismissible(
                    key: ObjectKey(t),
                    background: Container(color: Colors.red, child: const Icon(Icons.delete, color: Colors.white)),
                    onDismissed: (_) => remove(t),
                    child: ListTile(
                        title: Text(t.title),
                        subtitle: Text('${t.category}, ${day(t.date)}'),
                        trailing: Text('${t.income ? '+' : '-'}${naira(t.amount)}',
                            style: TextStyle(color: t.income ? Colors.green : Colors.red))),
                  );
                })),
      ]),
    );
  }
}

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});
  @override
  State<AddScreen> createState() => _AddState();
}

class _AddState extends State<AddScreen> {
  final form = GlobalKey<FormState>();
  String title = '', amount = '', category = categories.first;
  bool income = false;
  DateTime date = DateTime.now();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Add transaction')),
        body: Form(key: form, child: ListView(padding: const EdgeInsets.all(16), children: [
          SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Expense')),
                ButtonSegment(value: true, label: Text('Income')),
              ],
              selected: {income},
              onSelectionChanged: (s) => setState(() => income = s.first)),
          TextFormField(
              decoration: const InputDecoration(labelText: 'Title, e.g. Lunch'),
              onChanged: (v) => title = v.trim(),
              validator: (_) => title.isEmpty ? 'Enter a title' : null),
          TextFormField(
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount (₦)'),
              onChanged: (v) => amount = v,
              validator: (_) {
                final n = double.tryParse(amount);
                return n == null || !n.isFinite || n <= 0 ? 'Enter an amount above 0' : null;
              }),
          DropdownButtonFormField<String>(initialValue: category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [for (final c in categories) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: (v) => category = v!),
          ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text('Date: ${day(date)}'),
              subtitle: const Text('Tap to change'),
              onTap: () async {
                final d = await showDatePicker(context: context, initialDate: date,
                    firstDate: DateTime(2020), lastDate: DateTime(2035));
                if (d != null && mounted) setState(() => date = d);
              }),
          FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) {
                  Navigator.pop(context, Tx(title, double.parse(amount), category, income, date));
                }
              },
              child: const Text('Save transaction')),
        ])),
      );
}
