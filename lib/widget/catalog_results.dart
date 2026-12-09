import 'package:flutter/material.dart';

class CatalogResults<T> extends StatelessWidget {
  final Future<List<T>> future;
  final VoidCallback retry;
  final Widget Function(List<T>) content;
  const CatalogResults({
    super.key,
    required this.future,
    required this.retry,
    required this.content,
  });

  @override
  Widget build(BuildContext context) => FutureBuilder<List<T>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF4B8E96),
                strokeWidth: 2.5,
              ),
            );
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = error is FormatException
                ? error.message
                : 'Gagal terhubung ke YouTube Music.\nPeriksa koneksi internet Anda.';
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 36,
                      color: Color(0xFF93989D),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF93989D),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: retry,
                      icon: const Icon(Icons.refresh_rounded,
                          size: 16, color: Color(0xFF4B8E96)),
                      label: const Text(
                        'Coba lagi',
                        style: TextStyle(color: Color(0xFF4B8E96)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          final data = snapshot.data ?? const [];
          if (data.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.music_off_rounded,
                    size: 32,
                    color: Color(0xFF93989D),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tidak ada hasil di katalog YouTube Music.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF93989D)),
                  ),
                  TextButton(
                    onPressed: retry,
                    child: const Text('Muat ulang'),
                  ),
                ],
              ),
            );
          }
          return content(data);
        },
      );
}
