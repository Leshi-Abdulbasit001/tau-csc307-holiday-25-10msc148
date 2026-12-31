import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
    home: const Home()));

class Note {
  Note({required this.title, required this.body, required this.time, this.done = false});
  String title, body;
  DateTime time;
  bool done;
  Map<String, dynamic> toJson() =>
      {'title': title, 'body': body, 'time': time.toIso8601String(), 'done': done};
  factory Note.fromJson(Map<String, dynamic> j) => Note(
      title: j['title'], body: j['body'], time: DateTime.parse(j['time']), done: j['done']);
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Note> notes = [];
  String query = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('notes') ?? '[]';
    if (!mounted) return;
    setState(() {
      notes = [for (final j in jsonDecode(raw)) Note.fromJson(j)];
      loading = false;
    });
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('notes', jsonEncode([for (final n in notes) n.toJson()]));
  }

  void change(VoidCallback action) {
    setState(action);
    save();
  }

  Future<void> edit([Note? note]) async {
    var title = note?.title ?? '', body = note?.body ?? '';
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: Text(note == null ? 'New note or task' : 'Edit note'),
      content: SingleChildScrollView(child: Column(children: [
        TextFormField(initialValue: title, onChanged: (v) => title = v,
            decoration: const InputDecoration(labelText: 'Title (required)')),
        TextFormField(initialValue: body, onChanged: (v) => body = v, maxLines: 4,
            decoration: const InputDecoration(labelText: 'Details')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
        FilledButton(onPressed: () { if (title.trim().isNotEmpty) Navigator.pop(c, true); },
            child: const Text('Save')),
      ],
    ));
    if (ok != true || !mounted) return;
    change(() {
      if (note == null) {
        notes.insert(0, Note(title: title.trim(), body: body.trim(), time: DateTime.now()));
      } else {
        note..title = title.trim()..body = body.trim()..time = DateTime.now();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = query.toLowerCase();
    final shown = notes.where((n) => '${n.title} ${n.body}'.toLowerCase().contains(q)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('My Notes & Tasks')),
      floatingActionButton: loading ? null : FloatingActionButton.extended(
          onPressed: edit, icon: const Icon(Icons.add), label: const Text('New note')),
      body: loading ? const Center(child: CircularProgressIndicator()) : Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Search title or content'),
            onChanged: (v) => setState(() => query = v))),
        const Text('Tick to complete. Tap a note to edit it.'),
        Expanded(child: shown.isEmpty
            ? const Center(child: Text('No notes to show'))
            : ListView(padding: const EdgeInsets.only(bottom: 90), children: [
                for (final n in shown)
                  ListTile(
                    key: ObjectKey(n),
                    leading: Checkbox(value: n.done, onChanged: (v) => change(() => n.done = v!)),
                    title: Text(n.title, style: TextStyle(decoration: n.done ? TextDecoration.lineThrough : null)),
                    subtitle: Text('${n.body}\n${n.time.toString().substring(0, 16)}'),
                    trailing: IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete),
                        onPressed: () => change(() => notes.remove(n))),
                    onTap: () => edit(n),
                  ),
              ])),
      ]),
    );
  }
}
