import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../services/books_service.dart';

class BookReaderPage extends StatefulWidget {
  final Book book;

  const BookReaderPage({super.key, required this.book});

  @override
  State<BookReaderPage> createState() => _BookReaderPageState();
}

class _BookReaderPageState extends State<BookReaderPage> {
  String? localPath;
  bool isLoading = true;
  String? errorMessage;
  int currentPage = 0;
  int totalPages = 0;

  // Configuraciones de lectura
  double fontSize = 16.0;
  Color backgroundColor = Colors.white;
  Color textColor = Colors.black;
  bool isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadBook();
  }

  Future<void> _loadBook() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Para este ejemplo, crearemos un PDF simple desde el texto del libro
      // En una implementación real, tendrías URLs a PDFs reales
      await _createPdfFromBook();
    } catch (e) {
      setState(() {
        errorMessage = 'Error al cargar el libro: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _createPdfFromBook() async {
    try {
      // Simulamos la descarga de un PDF
      // En la vida real, tendrías una URL real del PDF del libro
      final pdfUrl =
          'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf';

      final response = await http.get(Uri.parse(pdfUrl));

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/${widget.book.id}.pdf');
        await file.writeAsBytes(bytes);

        setState(() {
          localPath = file.path;
          isLoading = false;
        });
      } else {
        throw Exception('No se pudo descargar el libro');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error al cargar el libro: $e';
        isLoading = false;
      });
    }
  }

  void _showReadingOptions() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ReadingOptionsSheet(
        fontSize: fontSize,
        isDarkMode: isDarkMode,
        onFontSizeChanged: (size) {
          setState(() => fontSize = size);
        },
        onDarkModeChanged: (dark) {
          setState(() {
            isDarkMode = dark;
            backgroundColor = dark ? Colors.black : Colors.white;
            textColor = dark ? Colors.white : Colors.black;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(widget.book.title, style: TextStyle(color: textColor)),
        backgroundColor: backgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showReadingOptions,
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Marcador guardado')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de progreso
          if (totalPages > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Text(
                    'Página ${currentPage + 1} de $totalPages',
                    style: TextStyle(color: textColor, fontSize: 12),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: totalPages > 0
                          ? (currentPage + 1) / totalPages
                          : 0,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Contenido del libro
          Expanded(child: _buildBookContent()),

          // Controles de navegación
          if (localPath != null)
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    onPressed: currentPage > 0
                        ? () {
                            // Ir a página anterior (implementar lógica del PDF)
                          }
                        : null,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Anterior'),
                  ),
                  Text(
                    '${currentPage + 1}/$totalPages',
                    style: TextStyle(color: textColor),
                  ),
                  ElevatedButton.icon(
                    onPressed: currentPage < totalPages - 1
                        ? () {
                            // Ir a página siguiente (implementar lógica del PDF)
                          }
                        : null,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Siguiente'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBookContent() {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando libro...'),
          ],
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadBook,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (localPath != null) {
      return PDFView(
        filePath: localPath!,
        enableSwipe: true,
        swipeHorizontal: true,
        autoSpacing: false,
        pageFling: false,
        backgroundColor: backgroundColor,
        onRender: (pages) {
          setState(() {
            totalPages = pages ?? 0;
          });
        },
        onPageChanged: (page, total) {
          setState(() {
            currentPage = page ?? 0;
          });
        },
        onError: (error) {
          setState(() {
            errorMessage = error.toString();
          });
        },
      );
    }

    // Fallback: mostrar texto simple del libro
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.book.title,
            style: TextStyle(
              fontSize: fontSize + 4,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Por ${widget.book.author ?? 'Autor desconocido'}',
            style: TextStyle(
              fontSize: fontSize - 2,
              fontStyle: FontStyle.italic,
              color: textColor.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            (widget.book.description?.isNotEmpty == true)
                ? widget.book.description!
                : 'Contenido del libro no disponible. En una implementación real, aquí se mostraría el texto completo del libro.',
            style: TextStyle(fontSize: fontSize, height: 1.6, color: textColor),
          ),
        ],
      ),
    );
  }
}

class _ReadingOptionsSheet extends StatefulWidget {
  final double fontSize;
  final bool isDarkMode;
  final Function(double) onFontSizeChanged;
  final Function(bool) onDarkModeChanged;

  const _ReadingOptionsSheet({
    required this.fontSize,
    required this.isDarkMode,
    required this.onFontSizeChanged,
    required this.onDarkModeChanged,
  });

  @override
  State<_ReadingOptionsSheet> createState() => _ReadingOptionsSheetState();
}

class _ReadingOptionsSheetState extends State<_ReadingOptionsSheet> {
  late double _fontSize;
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _fontSize = widget.fontSize;
    _isDarkMode = widget.isDarkMode;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Opciones de lectura',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          // Tamaño de fuente
          const Text(
            'Tamaño de fuente',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('A', style: TextStyle(fontSize: 12)),
              Expanded(
                child: Slider(
                  value: _fontSize,
                  min: 12.0,
                  max: 24.0,
                  divisions: 6,
                  onChanged: (value) {
                    setState(() => _fontSize = value);
                    widget.onFontSizeChanged(value);
                  },
                ),
              ),
              const Text('A', style: TextStyle(fontSize: 20)),
            ],
          ),

          const SizedBox(height: 16),

          // Modo oscuro
          SwitchListTile(
            title: const Text('Modo oscuro'),
            subtitle: const Text('Reduce la fatiga visual'),
            value: _isDarkMode,
            onChanged: (value) {
              setState(() => _isDarkMode = value);
              widget.onDarkModeChanged(value);
            },
          ),

          const SizedBox(height: 16),

          // Botón cerrar
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cerrar'),
            ),
          ),
        ],
      ),
    );
  }
}
