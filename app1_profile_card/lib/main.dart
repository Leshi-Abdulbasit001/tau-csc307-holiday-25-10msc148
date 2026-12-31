import 'package:flutter/material.dart';
void main() => runApp(const App());

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  bool dark = false;
  Widget info(IconData i, String label, String value) =>
      Card(child: ListTile(leading: Icon(i), title: Text(value), subtitle: Text(label)));
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        darkTheme: ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        home: Scaffold(
          appBar: AppBar(title: const Text('My Student Profile')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              SwitchListTile(title: const Text('Dark mode'), value: dark,
                  onChanged: (v) => setState(() => dark = v)),
              const CircleAvatar(radius: 56, child: Text('LA', style: TextStyle(fontSize: 36))),
              const SizedBox(height: 12),
              const Text('Leshi Abdulbasit Abiola', textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const Text('Computer Science student who enjoys building mobile apps.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              info(Icons.badge, 'Matric number', '25/10MSC148'),
              info(Icons.school, 'Department', 'Computer Science'),
              info(Icons.stairs, 'Level', '300lvl'),
              info(Icons.email, 'Email', 'leshi.abdulbasit.3119@st.tau.edu.ng'),
              info(Icons.phone, 'Phone', '08152774719'),
              info(Icons.code, 'GitHub', 'github.com/Leshi-Abdulbasit001'),
            ]),
          ),
        ),
      );
}
