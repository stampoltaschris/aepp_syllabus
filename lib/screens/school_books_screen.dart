import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'add_question_screen.dart';

class SchoolBooksScreen extends StatefulWidget {
  final String? pdfPath;
  final String? title;

  const SchoolBooksScreen({
    super.key,
    this.pdfPath,
    this.title,
  });

  @override
  State<SchoolBooksScreen> createState() => _SchoolBooksScreenState();
}

class _SchoolBooksScreenState extends State<SchoolBooksScreen> {
  final String _book1Asset = 'assets/pdfs/AEPP.pdf';
  final String _book2Asset = 'assets/pdfs/SYMPLIROMATIKO.pdf';

  late PdfViewerController _pdfViewerController1;
  late PdfViewerController _pdfViewerController2;
  late PdfViewerController _customPdfViewerController;

  PdfTextSearchResult _searchResult1 = PdfTextSearchResult();
  PdfTextSearchResult _searchResult2 = PdfTextSearchResult();
  PdfTextSearchResult _customSearchResult = PdfTextSearchResult();

  Uint8List? _book1Bytes;
  Uint8List? _book2Bytes;
  Uint8List? _customBytes;

  final TextEditingController _searchTextController = TextEditingController();
  final TextEditingController _pageJumpController = TextEditingController();
  final TextEditingController _bookmarkNoteController = TextEditingController();

  bool _isDarkMode = false;
  PdfScrollDirection _scrollDirection = PdfScrollDirection.vertical;

  final Map<String, List<Map<String, dynamic>>> _userBookmarks = {
    'book1': [],
    'book2': [],
    'custom': [],
  };

  @override
  void initState() {
    super.initState();
    _pdfViewerController1 = PdfViewerController();
    _pdfViewerController2 = PdfViewerController();
    _customPdfViewerController = PdfViewerController();
    _loadUserBookmarks();
    _preloadPdfs();
  }

  Future<void> _preloadPdfs() async {
    if (widget.pdfPath != null) {
      final custom = await rootBundle.load(widget.pdfPath!);
      setState(() {
        _customBytes = custom.buffer.asUint8List();
      });
    } else {
      final b1 = await rootBundle.load(_book1Asset);
      final b2 = await rootBundle.load(_book2Asset);
      setState(() {
        _book1Bytes = b1.buffer.asUint8List();
        _book2Bytes = b2.buffer.asUint8List();
      });
    }
  }

  @override
  void dispose() {
    _pdfViewerController1.dispose();
    _pdfViewerController2.dispose();
    _customPdfViewerController.dispose();
    _searchTextController.dispose();
    _pageJumpController.dispose();
    _bookmarkNoteController.dispose();
    super.dispose();
  }

  Future<void> _loadUserBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? b1Json = prefs.getString('user_bookmarks_book1');
    final String? b2Json = prefs.getString('user_bookmarks_book2');
    final String? customJson = prefs.getString('user_bookmarks_custom');

    setState(() {
      if (b1Json != null) {
        _userBookmarks['book1'] =
            List<Map<String, dynamic>>.from(jsonDecode(b1Json));
      }
      if (b2Json != null) {
        _userBookmarks['book2'] =
            List<Map<String, dynamic>>.from(jsonDecode(b2Json));
      }
      if (customJson != null) {
        _userBookmarks['custom'] =
            List<Map<String, dynamic>>.from(jsonDecode(customJson));
      }
    });
  }

  Future<void> _addUserBookmark(String bookKey, int pageNumber) async {
    _bookmarkNoteController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Προσθήκη Σελιδοδείκτη (Σελίδα $pageNumber)'),
        content: TextField(
          controller: _bookmarkNoteController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Προσθέστε σημείωση (π.χ. Σημαντικός ορισμός)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ακύρωση'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0284C7),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final note = _bookmarkNoteController.text.trim();
              final newItem = {
                'page': pageNumber,
                'note': note.isEmpty ? 'Σελίδα $pageNumber' : note,
                'date': DateTime.now().toString().substring(0, 10),
              };

              setState(() {
                _userBookmarks[bookKey]?.add(newItem);
              });

              final prefs = await SharedPreferences.getInstance();
              await prefs.setString(
                'user_bookmarks_$bookKey',
                jsonEncode(_userBookmarks[bookKey]),
              );

              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Ο σελιδοδείκτης αποθηκεύτηκε!')),
                );
              }
            },
            child: const Text('Αποθήκευση'),
          ),
        ],
      ),
    );
  }

  Future<void> _removeUserBookmark(String bookKey, int index) async {
    setState(() {
      _userBookmarks[bookKey]?.removeAt(index);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'user_bookmarks_$bookKey',
      jsonEncode(_userBookmarks[bookKey]),
    );
  }

  Future<void> _printOrSharePdf(String assetPath,
      {required bool isShare}) async {
    try {
      final ByteData bytes = await rootBundle.load(assetPath);
      final Uint8List pdfData = bytes.buffer.asUint8List();

      if (isShare) {
        await Share.shareXFiles(
          [
            XFile.fromData(pdfData,
                mimeType: 'application/pdf', name: 'Document.pdf')
          ],
          text: widget.title ?? 'Έγγραφο PDF',
        );
      } else {
        await Printing.layoutPdf(
          onLayout: (format) async => pdfData,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Σφάλμα: $e')),
        );
      }
    }
  }

  void _showBookmarksDrawer(
    BuildContext context,
    String bookKey,
    PdfViewerController controller,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final bookmarks = _userBookmarks[bookKey] ?? [];

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Προσωπικοί Σελιδοδείκτες 📌',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.bookmark_add,
                            color: Color(0xFF0284C7)),
                        tooltip: 'Προσθήκη τρέχουσας σελίδας',
                        onPressed: () {
                          Navigator.pop(context);
                          _addUserBookmark(bookKey, controller.pageNumber);
                        },
                      ),
                    ],
                  ),
                  const Divider(),
                  Expanded(
                    child: bookmarks.isEmpty
                        ? const Center(
                            child: Text(
                              'Δεν έχετε προσθέσει σελιδοδείκτες ακόμα.\nΠατήστε το κουμπί + για προσθήκη.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            itemCount: bookmarks.length,
                            itemBuilder: (context, index) {
                              final item = bookmarks[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFF0284C7)
                                      .withValues(alpha: 0.1),
                                  child: Text(
                                    '${item['page']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0284C7),
                                    ),
                                  ),
                                ),
                                title: Text(item['note'] ?? ''),
                                subtitle: Text('Ημερομηνία: ${item['date']}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () {
                                    _removeUserBookmark(bookKey, index);
                                    Navigator.pop(context);
                                  },
                                ),
                                onTap: () {
                                  controller.jumpToPage(item['page']);
                                  Navigator.pop(context);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showJumpToPageDialog(PdfViewerController controller) {
    _pageJumpController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Μετάβαση σε Σελίδα'),
        content: TextField(
          controller: _pageJumpController,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Εισάγετε σελίδα (1 - ${controller.pageCount})',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ακύρωση'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0284C7),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final page = int.tryParse(_pageJumpController.text);
              if (page != null && page > 0 && page <= controller.pageCount) {
                controller.jumpToPage(page);
                Navigator.pop(context);
              }
            },
            child: const Text('Μετάβαση'),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog(
    PdfViewerController controller,
    PdfTextSearchResult searchResult,
    Function(PdfTextSearchResult) onSearchResultChanged,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Αναζήτηση στο Βιβλίο'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _searchTextController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Λέξη ή πρόταση...',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: () async {
                          final result = await controller
                              .searchText(_searchTextController.text);
                          setDialogState(() => onSearchResultChanged(result));
                        },
                      ),
                    ),
                    onSubmitted: (val) async {
                      final result = await controller.searchText(val);
                      setDialogState(() => onSearchResultChanged(result));
                    },
                  ),
                  if (searchResult.hasResult) ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Βρέθηκε: ${searchResult.currentInstanceIndex} / ${searchResult.totalInstanceCount}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.navigate_before),
                              onPressed: () {
                                searchResult.previousInstance();
                                setDialogState(() {});
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.navigate_next),
                              onPressed: () {
                                searchResult.nextInstance();
                                setDialogState(() {});
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    searchResult.clear();
                    Navigator.pop(context);
                  },
                  child: const Text('Κλείσιμο'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isWideScreen = MediaQuery.of(context).size.width > 800;

    // Αν έχει δοθεί συγκεκριμένο pdfPath (π.χ. Οδηγίες Διδασκαλίας)
    if (widget.pdfPath != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.title ?? 'Προβολή PDF 📖',
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: const Color(0xFF0F172A),
          iconTheme: const IconThemeData(color: Colors.white),
          actions: _buildAppBarActions(),
        ),
        body: _buildPdfView(
          bookKey: 'custom',
          assetPath: widget.pdfPath!,
          bytes: _customBytes,
          controller: _customPdfViewerController,
          searchResult: _customSearchResult,
          onSearchResultChanged: (res) =>
              setState(() => _customSearchResult = res),
          bookTitle: widget.title ?? 'Έγγραφο PDF',
          isWideScreen: isWideScreen,
        ),
      );
    }

    // Προεπιλεγμένη προβολή σχολικών βιβλίων με Tabs
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Σχολικά Βιβλία ΑΕΠΠ 📖',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: const Color(0xFF0F172A),
          iconTheme: const IconThemeData(color: Colors.white),
          actions: _buildAppBarActions(),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: Color(0xFF0284C7),
            indicatorWeight: 3,
            tabs: [
              Tab(icon: Icon(Icons.looks_one), text: 'Βιβλίο 1 (ΑΕΠΠ)'),
              Tab(
                  icon: Icon(Icons.looks_two),
                  text: 'Βιβλίο 2 (Συμπληρωματικό)'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildPdfView(
              bookKey: 'book1',
              assetPath: _book1Asset,
              bytes: _book1Bytes,
              controller: _pdfViewerController1,
              searchResult: _searchResult1,
              onSearchResultChanged: (res) =>
                  setState(() => _searchResult1 = res),
              bookTitle: 'Ανάπτυξη Εφαρμογών σε Προγραμματιστικό Περιβάλλον',
              isWideScreen: isWideScreen,
            ),
            _buildPdfView(
              bookKey: 'book2',
              assetPath: _book2Asset,
              bytes: _book2Bytes,
              controller: _pdfViewerController2,
              searchResult: _searchResult2,
              onSearchResultChanged: (res) =>
                  setState(() => _searchResult2 = res),
              bookTitle: 'Πληροφορική - Συμπληρωματικό Εκπαιδευτικό Υλικό',
              isWideScreen: isWideScreen,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAppBarActions() {
    return [
      IconButton(
        icon: Icon(
          _isDarkMode ? Icons.light_mode : Icons.dark_mode,
          color: Colors.amber,
        ),
        tooltip: _isDarkMode ? 'Φωτεινή λειτουργία' : 'Σκοτεινή λειτουργία',
        onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
      ),
      IconButton(
        icon: Icon(
          _scrollDirection == PdfScrollDirection.vertical
              ? Icons.swap_horiz
              : Icons.swap_vert,
          color: Colors.white,
        ),
        tooltip: _scrollDirection == PdfScrollDirection.vertical
            ? 'Οριζόντια κύλιση (Βιβλίο)'
            : 'Κατακόρυφη κύλιση',
        onPressed: () {
          setState(() {
            _scrollDirection = _scrollDirection == PdfScrollDirection.vertical
                ? PdfScrollDirection.horizontal
                : PdfScrollDirection.vertical;
          });
        },
      ),
      IconButton(
        icon: const Icon(Icons.home, color: Colors.white),
        tooltip: 'Αρχική Οθόνη',
        onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
      ),
    ];
  }

  Widget _buildPdfView({
    required String bookKey,
    required String assetPath,
    required Uint8List? bytes,
    required PdfViewerController controller,
    required PdfTextSearchResult searchResult,
    required Function(PdfTextSearchResult) onSearchResultChanged,
    required String bookTitle,
    required bool isWideScreen,
  }) {
    if (bytes == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    Widget pdfWidget = SfPdfViewer.memory(
      bytes,
      controller: controller,
      scrollDirection: _scrollDirection,
      pageLayoutMode: PdfPageLayoutMode.continuous,
      initialZoomLevel: 1.5,
      enableDoubleTapZooming: true,
      enableTextSelection: true,
      canShowScrollHead: true,
      canShowScrollStatus: true,
      canShowPaginationDialog: true,
      onDocumentLoaded: (PdfDocumentLoadedDetails details) {
        controller.zoomLevel = 1.0;
      },
      onTextSelectionChanged: (PdfTextSelectionChangedDetails details) {
        if (details.selectedText != null &&
            details.selectedText!.trim().isNotEmpty) {
          final selectedText = details.selectedText!;
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Επιλέχθηκε: "${selectedText.length > 35 ? "${selectedText.substring(0, 35)}..." : selectedText}"',
              ),
              action: SnackBarAction(
                label: 'Δημιουργία Ερώτησης 📝',
                textColor: Colors.amber,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddQuestionScreen(),
                    ),
                  );
                },
              ),
              duration: const Duration(seconds: 5),
            ),
          );
        }
      },
    );

    if (_isDarkMode) {
      pdfWidget = ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          -1,
          0,
          0,
          0,
          255,
          0,
          -1,
          0,
          0,
          255,
          0,
          0,
          -1,
          0,
          255,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: pdfWidget,
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          color: const Color(0xFFF1F5F9),
          child: Row(
            children: [
              const Icon(Icons.picture_as_pdf, color: Colors.red, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  bookTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Color(0xFF0F172A),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.collections_bookmark,
                    size: 22, color: Color(0xFF0284C7)),
                tooltip: 'Σελιδοδείκτες & Σημειώσεις',
                onPressed: () =>
                    _showBookmarksDrawer(context, bookKey, controller),
              ),
              IconButton(
                icon: const Icon(Icons.search,
                    size: 22, color: Color(0xFF0284C7)),
                tooltip: 'Αναζήτηση κειμένου',
                onPressed: () => _showSearchDialog(
                  controller,
                  searchResult,
                  onSearchResultChanged,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.find_in_page,
                    size: 22, color: Color(0xFF0284C7)),
                tooltip: 'Μετάβαση σε σελίδα',
                onPressed: () => _showJumpToPageDialog(controller),
              ),
              IconButton(
                icon: const Icon(Icons.share, size: 22, color: Colors.green),
                tooltip: 'Κοινοποίηση PDF',
                onPressed: () => _printOrSharePdf(assetPath, isShare: true),
              ),
              IconButton(
                icon: const Icon(Icons.print, size: 22, color: Colors.purple),
                tooltip: 'Εκτύπωση',
                onPressed: () => _printOrSharePdf(assetPath, isShare: false),
              ),
              IconButton(
                icon: const Icon(Icons.zoom_in, size: 22),
                tooltip: 'Μεγέθυνση',
                onPressed: () {
                  setState(() {
                    controller.zoomLevel = controller.zoomLevel + 0.5;
                  });
                },
              ),
              IconButton(
                icon: const Icon(Icons.zoom_out, size: 22),
                tooltip: 'Σμίκρυνση',
                onPressed: () {
                  setState(() {
                    if (controller.zoomLevel > 1.25) {
                      controller.zoomLevel -= 0.5;
                    } else {
                      controller.zoomLevel = 1.0;
                    }
                  });
                },
              ),
            ],
          ),
        ),
        Expanded(child: pdfWidget),
      ],
    );
  }
}
