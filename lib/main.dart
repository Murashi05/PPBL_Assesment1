import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

void main() {
  runApp(const DioExplorerApp());
}

class DioExplorerApp extends StatelessWidget {
  const DioExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dio Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        // Menggunakan skema warna pastel modern/aesthetic
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(
            255,
            64,
            76,
            248,
          ), // Soft Indigo/Pastel Blue
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
      ),
      home: const DioExplorerScreen(),
    );
  }
}

class DioExplorerScreen extends StatefulWidget {
  const DioExplorerScreen({super.key});

  @override
  State<DioExplorerScreen> createState() => _DioExplorerScreenState();
}

class _DioExplorerScreenState extends State<DioExplorerScreen> {
  // --- 1. BaseOptions ---
  // Mengonfigurasi parameter global seperti baseUrl dan timeout
  final BaseOptions _options = BaseOptions(
    baseUrl: 'https://jsonplaceholder.typicode.com',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  );

  // --- 2. Dio() Instance ---
  // Inisialisasi objek utama Dio menggunakan konfigurasi BaseOptions
  late final Dio _dio;

  // --- 8. CancelToken ---
  // Digunakan untuk membatalkan request HTTP yang sedang berjalan
  CancelToken? _cancelToken;

  List<dynamic> _posts = [];
  bool _isLoading = false;
  String _statusMessage = 'System Ready. Waiting for action...';

  @override
  void initState() {
    super.initState();
    _dio = Dio(_options);

    // --- 7. Interceptors ---
    // Menyisipkan logika kustom sebelum request dikirim atau saat response diterima
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          _updateStatus('Mengirim Request ke: ${options.uri}');
          debugPrint('--> [REQUEST] ${options.method} ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          debugPrint(
            '<-- [RESPONSE] ${response.statusCode} ${response.requestOptions.uri}',
          );
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          debugPrint('<-- [ERROR] ${e.message}');
          return handler.next(e);
        },
      ),
    );
  }

  void _updateStatus(String message) {
    setState(() {
      _statusMessage = message;
    });
  }

  // --- 3. dio.get() ---
  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _posts.clear();
      _cancelToken = CancelToken(); // Inisialisasi token baru setiap request
    });

    try {
      final response = await _dio.get(
        '/posts',
        queryParameters: {'_limit': 20}, // Ambil 10 data saja agar UI rapi
        cancelToken: _cancelToken,
      );

      if (response.statusCode == 200) {
        setState(() {
          _posts = response.data;
          _isLoading = false;
        });
        _updateStatus('GET Berhasil: Memuat ${_posts.length} data.');
      }
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // Aksi untuk membatalkan request (Fitur ke-8 lanjutan)
  void _cancelRequest() {
    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel('Request dibatalkan oleh pengguna.');
    } else {
      _updateStatus('Tidak ada request yang sedang berjalan.');
    }
  }

  // --- 4. dio.post() ---
  Future<void> _addPost() async {
    _updateStatus('Menyiapkan POST request...');
    try {
      final response = await _dio.post(
        '/posts',
        data: {
          'title': 'Post Baru (Dummy)',
          'body': 'Ini adalah hasil implementasi dio.post()',
          'userId': 1,
        },
      );

      if (response.statusCode == 201) {
        // 201 Created
        setState(() {
          _posts.insert(0, response.data); // Tambah ke UI (simulasi)
        });
        _updateStatus('POST Berhasil: Data baru ditambahkan.');
      }
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // --- 5. dio.put() ---
  Future<void> _updatePost(int id, int index) async {
    try {
      final response = await _dio.put(
        '/posts/$id',
        data: {
          'title': 'Post Diperbarui (PUT)',
          'body': 'Data ini telah diupdate menggunakan dio.put()',
          'userId': 1,
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _posts[index] = response.data; // Update UI (simulasi)
        });
        _updateStatus('PUT Berhasil: Item ID $id diperbarui.');
      }
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // --- 6. dio.delete() ---
  Future<void> _deletePost(int id, int index) async {
    try {
      final response = await _dio.delete('/posts/$id');

      if (response.statusCode == 200) {
        setState(() {
          _posts.removeAt(index); // Hapus dari UI (simulasi)
        });
        _updateStatus('DELETE Berhasil: Item ID $id dihapus.');
      }
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // --- 9. FormData ---
  // Simulasi pengiriman data multipart (misalnya untuk upload gambar/file)
  Future<void> _simulateFormDataUpload() async {
    try {
      // Membuat FormData dengan string simulasi file
      final formData = FormData.fromMap({
        'name': 'Administrator',
        'document': MultipartFile.fromString(
          'Ini adalah isi dokumen simulasi',
          filename: 'dummy_file.txt',
        ),
      });

      final response = await _dio.post('/posts', data: formData);

      if (response.statusCode == 201) {
        _updateStatus('FormData Berhasil dikirim! (Cek console)');
      }
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // --- 10. DioException ---
  // Penanganan error spesifik dari Dio
  void _handleDioError(DioException e) {
    setState(() => _isLoading = false);
    String errorMessage = 'Terjadi kesalahan: ';

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        errorMessage += 'Koneksi Timeout. Server terlalu lama merespon.';
        break;
      case DioExceptionType.badResponse:
        errorMessage += 'Bad Response (Code: ${e.response?.statusCode}).';
        break;
      case DioExceptionType.cancel:
        errorMessage += 'Request dibatalkan.';
        break;
      case DioExceptionType.connectionError:
        errorMessage += 'Koneksi terputus. Cek internet Anda.';
        break;
      default:
        errorMessage += e.message ?? 'Unknown error';
    }
    _updateStatus('ERROR: $errorMessage');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Assessment 1 (DIO)',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            tooltip: 'Test FormData Upload',
            onPressed: _simulateFormDataUpload,
          ),
          IconButton(
            icon: const Icon(Icons.cancel),
            tooltip: 'Cancel Request',
            onPressed: _cancelRequest,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Fetch Data (GET)',
            onPressed: _fetchData,
          ),
        ],
      ),
      body: Column(
        children: [
          // List Area
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _posts.isEmpty
                ? const Center(child: Text('Data kosong. Tekan ikon download.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _posts.length,
                    itemBuilder: (context, index) {
                      final post = _posts[index];
                      final id = post['id'];
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.secondaryContainer,
                            child: Text(id.toString()),
                          ),
                          title: Text(
                            post['title'].toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            post['body'].toString(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: Colors.blue,
                                ),
                                onPressed: () => _updatePost(id, index), // PUT
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () =>
                                    _deletePost(id, index), // DELETE
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          // Console / Status Area
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),
            child: Text(
              '> $_statusMessage',
              style: TextStyle(
                fontFamily:
                    'monospace', // Agar terlihat seperti terminal/console
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
      // Floating Action Button (POST)
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(
          bottom: 60.0,
        ), // Hindari tertutup console
        child: FloatingActionButton.extended(
          onPressed: _addPost,
          icon: const Icon(Icons.add),
          label: const Text('Add Post'),
        ),
      ),
    );
  }
}
