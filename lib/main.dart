import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'controller.dart';
import 'users_page.dart';

const _useEmulator = bool.fromEnvironment(
  'FIREBASE_EMULATOR',
  defaultValue: true,
);
const _demoProject = 'demo-direktori-pengguna';
const _emulatorHost = String.fromEnvironment(
  'FIREBASE_EMULATOR_HOST',
  defaultValue: '10.0.2.2',
);

/// Menyiapkan Flutter dan menjalankan tampilan awal aplikasi.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DirektoriApp());
}

class DirektoriApp extends StatefulWidget {
  const DirektoriApp({super.key});

  @override
  State<DirektoriApp> createState() => _DirektoriAppState();
}

class _DirektoriAppState extends State<DirektoriApp> {
  late Future<Controller> _connection = _connect();

  /// Menyiapkan Firebase dan memberikan akses Firestore ke Controller.
  Future<Controller> _connect() async {
    final firstConnection = Firebase.apps.isEmpty;
    if (firstConnection) {
      if (_useEmulator) {
        await Firebase.initializeApp(
          name: '[DEFAULT]',
          demoProjectId: _demoProject,
        );
      } else {
        const options = FirebaseOptions(
          apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
          appId: String.fromEnvironment('FIREBASE_APP_ID'),
          messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
          projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
        );
        if (options.projectId.isEmpty ||
            options.appId.isEmpty ||
            options.apiKey.isEmpty ||
            options.messagingSenderId.isEmpty) {
          throw StateError('Konfigurasi Firebase Cloud belum lengkap.');
        }
        await Firebase.initializeApp(options: options);
      }
    }

    final auth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;
    if (firstConnection && _useEmulator) {
      firestore.useFirestoreEmulator(
        _emulatorHost,
        8080,
        automaticHostMapping: false,
      );
      await auth.useAuthEmulator(
        _emulatorHost,
        9099,
        automaticHostMapping: false,
      );
    }

    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }
    return Controller(firestore);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(seedColor: const Color(0xFF00685F));
    return MaterialApp(
      title: 'Direktori Pengguna',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colors,
        scaffoldBackgroundColor: const Color(0xFFF4F8F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF4F8F5),
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: FutureBuilder<Controller>(
        future: _connection,
        builder: (context, snapshot) {
          if (snapshot.hasError &&
              snapshot.connectionState == ConnectionState.done) {
            debugPrint('Koneksi Firebase gagal: ${snapshot.error}');
          }
          if (snapshot.hasData) {
            return UsersPage(
              controller: snapshot.requireData,
              isEmulator: _useEmulator,
            );
          }
          return Scaffold(
            appBar: AppBar(title: const Text('Direktori Pengguna')),
            body: Center(
              child:
                  snapshot.connectionState == ConnectionState.done &&
                      snapshot.hasError
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _useEmulator
                                ? 'Firebase lokal belum terhubung. Pastikan emulator berjalan.'
                                : 'Koneksi Firebase Cloud gagal. Periksa konfigurasi dan login anonim.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: () {
                              final connection = _connect();
                              setState(() {
                                _connection = connection;
                              });
                            },
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    )
                  : const CircularProgressIndicator(
                      semanticsLabel: 'Menghubungkan ke Firebase',
                    ),
            ),
          );
        },
      ),
    );
  }
}
