import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

void main() {
  runApp(const DioPracticeApp());
}

class DioPracticeApp extends StatelessWidget {
  const DioPracticeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        // Tema pastel sesuai preferensi desainmu
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 2, 27, 248),
          brightness: Brightness.light,
        ),
      ),
      home: const DioIntegrationScreen(),
    );
  }
}

class DioIntegrationScreen extends StatefulWidget {
  const DioIntegrationScreen({super.key});

  @override
  State<DioIntegrationScreen> createState() => _DioIntegrationScreenState();
}

class _DioIntegrationScreenState extends State<DioIntegrationScreen> {
  late final Dio _dio;
  String _displayData = "Tekan tombol di bawah untuk mengambil data";
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _setupDio();
  }

  // --- 2.	Tulis kode untuk membuat instance dio dengan konfigurasi BaseOptions termasuk baseURL, timeout, dan header default! ---
  void _setupDio() {
    final options = BaseOptions(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    _dio = Dio(options);

    // --- 3. Buatlah custom interceptor untuk dio yang menambahkan token autentikasi ke setiap request dan log request/response ke console! ---
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Menambahkan Token Autentikasi otomatis
          options.headers['Authorization'] = 'Bearer TOKEN_PIW';

          debugPrint('--> [INTERCEPTOR] Request ke: ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          debugPrint('<-- [INTERCEPTOR] Response: ${response.statusCode}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          debugPrint('[ERROR] ${e.message}');
          return handler.next(e);
        },
      ),
    );
  }

  // --- 1.	Buatlah kode untuk melakukan GET request sederhana menggunakan dio! ---
  Future<void> _fetchSinglePost() async {
    setState(() => _isLoading = true);
    try {
      final response = await _dio.get('/posts/1');

      setState(() {
        _displayData =
            "Judul: ${response.data['title']}\n\nIsi: ${response.data['body']}";
      });
    } on DioException catch (e) {
      setState(() {
        _displayData = "Gagal mengambil data: ${e.message}";
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Soal Praktek Dio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Area Tampilan Data
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Text(
                      _displayData,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, height: 1.5),
                    ),
            ),
            const SizedBox(height: 30),

            // Tombol Trigger GET
            ElevatedButton.icon(
              onPressed: _fetchSinglePost,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.download_rounded),
              label: const Text("Jalankan GET Request"),
            ),
          ],
        ),
      ),
      // Footer status sederhana
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Text(
          "Cek Debug Console untuk melihat log Interceptor",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
        ),
      ),
    );
  }
}
