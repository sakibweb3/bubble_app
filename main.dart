import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'package:csv/csv.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final uCtrl = TextEditingController();
  final pCtrl = TextEditingController();
  final tCtrl = TextEditingController();
  final cCtrl = TextEditingController();
  final fCtrl = TextEditingController();
  bool showForm = false;

  @override
  void initState() {
    super.initState();
    askPermission();
  }

  void askPermission() async {
    await Permission.storage.request();
    await Permission.manageExternalStorage.request();
  }

  void saveToCsv() async {
    final path = '/storage/emulated/0/Download';
    final file = File('$path/Data.csv');

    List<List<dynamic>> rows = [];
    if (await file.exists()) {
      String data = await file.readAsString();
      rows = CsvToListConverter().convert(data);
    } else {
      rows.add(['U', 'P', 'T', 'C', 'F', 'Time']);
    }

    rows.add([
      uCtrl.text,
      pCtrl.text,
      tCtrl.text,
      cCtrl.text,
      fCtrl.text,
      DateTime.now().toString(),
    ]);

    String csv = ListToCsvConverter().convert(rows);
    await file.writeAsString(csv);

    uCtrl.clear();
    pCtrl.clear();
    tCtrl.clear();
    cCtrl.clear();
    fCtrl.clear();

    setState(() {
      showForm = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved! ✅')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Bubble App')),
      body: Stack(
        children: [
          Center(child: Text('🫧 App is running', style: TextStyle(fontSize: 20))),
          if (showForm)
            Center(
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Form', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: Icon(Icons.close, color: Colors.red),
                            onPressed: () => setState(() => showForm = false),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      TextField(controller: uCtrl, decoration: InputDecoration(labelText: 'U 🫶', border: OutlineInputBorder())),
                      SizedBox(height: 8),
                      TextField(controller: pCtrl, decoration: InputDecoration(labelText: 'P 🫶', border: OutlineInputBorder())),
                      SizedBox(height: 8),
                      TextField(controller: tCtrl, decoration: InputDecoration(labelText: 'T 🫶', border: OutlineInputBorder())),
                      SizedBox(height: 8),
                      TextField(controller: cCtrl, decoration: InputDecoration(labelText: 'C 🫶', border: OutlineInputBorder())),
                      SizedBox(height: 8),
                      TextField(controller: fCtrl, decoration: InputDecoration(labelText: 'F 🫶', border: OutlineInputBorder())),
                      SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: EdgeInsets.all(14)),
                          onPressed: saveToCsv,
                          child: Text('SAVE', style: TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        onPressed: () => setState(() => showForm = true),
        child: Text('🫧', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}