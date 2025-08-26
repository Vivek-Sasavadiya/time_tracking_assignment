import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const TimeTrackerApp());
}

class TimeTrackerApp extends StatelessWidget {
  const TimeTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Time Tracker Assignment',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, String>> entries = [];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedData = prefs.getString('entries');
    if (savedData != null) {
      setState(() {
        entries = List<Map<String, String>>.from(json.decode(savedData));
      });
    }
  }

  Future<void> _saveEntries() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('entries', json.encode(entries));
  }

  void _addEntry() {
    TextEditingController projectController = TextEditingController();
    TextEditingController taskController = TextEditingController();
    TextEditingController durationController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Time Entry"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: projectController, decoration: const InputDecoration(labelText: "Project")),
            TextField(controller: taskController, decoration: const InputDecoration(labelText: "Task")),
            TextField(controller: durationController, decoration: const InputDecoration(labelText: "Duration (hrs)")),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (projectController.text.isNotEmpty &&
                  taskController.text.isNotEmpty &&
                  durationController.text.isNotEmpty) {
                setState(() {
                  entries.add({
                    "project": projectController.text,
                    "task": taskController.text,
                    "duration": durationController.text,
                    "date": DateTime.now().toString().split(" ")[0],
                  });
                });
                _saveEntries();
                Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Time Tracking Assignment")),
      body: entries.isEmpty
          ? const Center(child: Text("No entries yet. Tap + to add."))
          : ListView.builder(
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return ListTile(
                  title: Text("${entry['project']} - ${entry['task']}"),
                  subtitle: Text("Duration: ${entry['duration']} hrs | Date: ${entry['date']}"),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addEntry,
        child: const Icon(Icons.add),
      ),
    );
  }
}
