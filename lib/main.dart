import 'package:flowly/Model/note_model.dart';
import 'package:flowly/home_screen.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Import for checking the platform
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  print("DEBUG: App starting...");
  try {
    // Ensure that Flutter widgets are initialized.
    WidgetsFlutterBinding.ensureInitialized();
    print("DEBUG: WidgetsFlutterBinding initialized.");

    // --- PLATFORM-SPECIFIC INITIALIZATION ---
    if (kIsWeb) {
      // For web, just initialize Hive without a specific path.
      // It will use IndexedDB automatically.
      await Hive.initFlutter();
      print("DEBUG: Hive initialized for Web.");
    } else {
      // For mobile/desktop, get the app documents directory.
      final appDocumentDir = await getApplicationDocumentsDirectory();
      print("DEBUG: Got application documents directory: ${appDocumentDir.path}");
      await Hive.initFlutter(appDocumentDir.path);
      print("DEBUG: Hive initialized for Mobile/Desktop.");
    }
    // -----------------------------------------

    // Register the adapter for our Note model.
    Hive.registerAdapter(NoteAdapter());
    print("DEBUG: NoteAdapter registered.");

    // Open the Hive box where we will store notes.
    await Hive.openBox<Note>('notes');
    print("DEBUG: 'notes' box opened.");

    print("DEBUG: All initializations complete. Running the app...");
    runApp(const MyApp());

  } catch (e) {
    print("!!!!!!!!!! AN ERROR OCCURRED DURING INITIALIZATION !!!!!!!!!!");
    print(e);
    // You can optionally run a simple error-displaying app here
    // runApp(ErrorApp(error: e.toString()));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    print("DEBUG: MyApp build method called.");
    return MaterialApp(
      title: 'Genz Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1F1F1F),
        primaryColor: Colors.grey[800],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// Optional: A simple app to display an error message if startup fails
class ErrorApp extends StatelessWidget {
  final String error;
  const ErrorApp({Key? key, required this.error}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text("Fatal Error:\n$error", style: TextStyle(color: Colors.red)),
          ),
        ),
      ),
    );
  }
}

