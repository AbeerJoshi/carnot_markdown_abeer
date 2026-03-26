import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

void main() {
  runApp(const CarnotApp());
}

// Segment 1 completed.
// --
class CarnotApp extends StatelessWidget {
  const CarnotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carnot Markdown Editor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        primaryColor: const Color(0xFF2D2D2D),
      ),
      home: const EditorScreen(),
    );
  }
}

// Segment 2 completed.
// --
// segment 3, editor screen will be mutable.
class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

// Segment 3 completed.
// ----

class _EditorScreenState extends State<EditorScreen> {
  // Controller to manage the text in the editor
  final TextEditingController _textController = TextEditingController();
  String? _currentFilePath;
  // Current markdown text for the preview, abhi toh it has null value.
  String _markdownText = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 1, child: _buildLeftPanel()),
                  // flex 1; half-half ratio in the screen.
                  const SizedBox(width: 16), // Space between panels
                  Expanded(flex: 1, child: _buildRightPanel()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF000000),
      child: Row(
        children: [
          MenuAnchor(
            builder: (context, controller, child) {
              return TextButton(
                onPressed: () {
                  if (controller.isOpen) {
                    controller.close();
                  } else {
                    controller.open();
                  }
                },
                child: const Text(
                  'File',
                  style: TextStyle(color: Colors.white),
                ),
              );
            },
            menuChildren: [
              MenuItemButton(onPressed: _newDocument, child: const Text('New')),
              MenuItemButton(
                onPressed: _openFile,
                child: const Text('Open...'),
              ),
              MenuItemButton(onPressed: _saveFile, child: const Text('Save')),
              MenuItemButton(
                onPressed: _saveFileAs,
                child: const Text('Save As...'),
              ),
            ],
          ),

          const SizedBox(width: 16),

          // about button, on pressed will shoe a dialogue box.
          TextButton(
            onPressed: _showAboutDialog,
            child: const Text('About', style: TextStyle(color: Colors.white)),
          ),

          const Spacer(),

          const Text(
            'carnot.',
            style: TextStyle(
              fontFamily: 'serif', //serif font is not available tho...
              fontSize: 32,
              fontWeight: FontWeight.w500,
              letterSpacing: 8,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  //hello, this was segment 5. till now we have concluded header as well onto our application.

  // Build the left panel with toolbar and editor
  Widget _buildLeftPanel() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        // ← ADD THIS to clip all children!
        borderRadius: BorderRadius.circular(12), // ← ADD THIS!
        child: Column(
          children: [
            _buildToolbar(),

            Expanded(child: _buildEditor()),
          ],
        ),
      ), // ← Closes ClipRRect
    );
  }

  // Build the toolbar with formatting buttons
  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: const BoxDecoration(color: Color(0xFF1A1A1A)),
      child: Row(
        children: [
          // GROUP 1: Text formatting
          _buildButtonGroup([
            _buildToolbarButton('B', _makeBold, isBold: true),
            _buildToolbarButton('I', _makeItalic, isItalic: true),
            _buildToolbarButton('T̶', _makeStrikethrough),
            _buildToolbarButton('#', _makeHeading),
          ]),

          const SizedBox(width: 12),

          // GROUP 2: Lists
          _buildButtonGroup([
            _buildToolbarButton('☰', _makeBulletList),
            _buildToolbarButton('≡', _makeNumberedList),
          ]),

          const SizedBox(width: 12),

          // GROUP 3: Quote & Code
          _buildButtonGroup([
            _buildToolbarButton('"', _makeQuote),
            _buildToolbarButton('</>', _makeCode),
          ]),
          //provided parameters.
          const Spacer(),
        ],
      ),
    );
  }

  // Helper to create a group of buttons
  Widget _buildButtonGroup(List<Widget> buttons) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF3D3D3D),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(mainAxisSize: MainAxisSize.min, children: buttons),
    );
  }

  // Helper to build individual toolbar buttons
  Widget _buildToolbarButton(
    String label,
    VoidCallback onPressed, {
    bool isBold = false,
    bool isItalic = false,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
          ),
        ),
      ),
    );
  }

  // Build the text editor
  Widget _buildEditor() {
    return Container(
      padding: const EdgeInsets.all(16),

      child: TextField(
        controller: _textController,
        maxLines: null,
        expands: true,
        style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
        decoration: const InputDecoration(
          hintText: '#Markdown goes here...',
          hintStyle: TextStyle(color: Colors.white38),
          border: InputBorder.none,
        ),
        onChanged: (text) {
          setState(() {
            _markdownText = text;
          });
        },
      ),
    );
  }

  // Build the markdown preview panel
  Widget _buildRightPanel() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Markdown(
        data: _markdownText.isEmpty ? '# Preview' : _markdownText,
        styleSheet: MarkdownStyleSheet(
          p: const TextStyle(color: Colors.white, fontSize: 16),
          h1: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
          h2: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
          h3: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          code: const TextStyle(
            color: Colors.greenAccent,
            backgroundColor: Color(0xFF1A1A1A),
          ),
        ),
      ),
    );
  }

  // ==================== FORMATTING METHODS ====================

  // Insert markdown syntax around selected text or at cursor
  void _insertMarkdown(String before, String after) {
    final text = _textController.text;
    final selection = _textController.selection;

    // Get the selected text (or empty string if nothing selected)
    final selectedText = selection.textInside(text);

    // Build the new text with markdown
    final newText = text.replaceRange(
      selection.start,
      selection.end,
      before + selectedText + after,
    );

    // Update the controller
    _textController.text = newText;

    // Move cursor to end of inserted text
    final newCursorPos =
        selection.start + before.length + selectedText.length + after.length;
    _textController.selection = TextSelection.collapsed(offset: newCursorPos);

    // Update preview
    setState(() {
      _markdownText = newText;
    });
  }

  // Insert text at the start of the current line
  void _insertAtLineStart(String prefix) {
    final text = _textController.text;
    final selection = _textController.selection;

    // Find the start of the current line
    int lineStart = selection.start;
    while (lineStart > 0 && text[lineStart - 1] != '\n') {
      lineStart--;
    }

    // Insert the prefix at line start
    final newText = text.replaceRange(lineStart, lineStart, prefix);

    // Update the controller
    _textController.text = newText;

    // Move cursor after the prefix
    _textController.selection = TextSelection.collapsed(
      offset: selection.start + prefix.length,
    );

    // Update preview
    setState(() {
      _markdownText = newText;
    });
  }

  // Button handler methods
  void _makeBold() {
    _insertMarkdown('**', '**');
  }

  void _makeItalic() {
    _insertMarkdown('*', '*');
  }

  void _makeStrikethrough() {
    _insertMarkdown('~~', '~~');
  }

  void _makeHeading() {
    _insertAtLineStart('# ');
  }

  void _makeBulletList() {
    _insertAtLineStart('- ');
  }

  void _makeNumberedList() {
    _insertAtLineStart('1. ');
  }

  void _makeQuote() {
    _insertAtLineStart('> ');
  }

  void _makeCode() {
    _insertMarkdown('```', '```');
  }

  // ==================== FILE OPERATIONS ====================

  // Create a new document (clear editor)
  void _newDocument() {
    setState(() {
      _textController.clear();
      _markdownText = '';
      _currentFilePath = null;
    });
  }

  // Open a markdown file
  Future<void> _openFile() async {
    try {
      // Use file picker to select a file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['md', 'markdown', 'txt'],
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;

        // Read the file
        final file = File(filePath);
        final content = await file.readAsString();

        // Update the editor
        setState(() {
          _textController.text = content;
          _markdownText = content;
          _currentFilePath = filePath;
        });
      }
    } catch (e) {
      // Show error dialog
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error'),
            content: Text('Failed to open file: $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  // Save the current document
  Future<void> _saveFile() async {
    if (_currentFilePath != null) {
      // Save to existing file
      await _saveToFile(_currentFilePath!);
    } else {
      // No file path, do Save As
      await _saveFileAs();
    }
  }

  // Save As - choose where to save
  Future<void> _saveFileAs() async {
    try {
      // Use file picker to choose save location
      String? filePath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Markdown File',
        fileName: 'untitled.md',
        type: FileType.custom,
        allowedExtensions: ['md'],
      );

      if (filePath != null) {
        await _saveToFile(filePath);
        setState(() {
          _currentFilePath = filePath;
        });
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error'),
            content: Text('Failed to save file: $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  // Helper method to write content to file
  Future<void> _saveToFile(String filePath) async {
    final file = File(filePath);
    await file.writeAsString(_textController.text);
  }

  // Show About dialog
  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Carnot'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Carnot Markdown Editor',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Version 1.0.0'),
            SizedBox(height: 16),
            Text('Flagship product of The Entropy Program'),
            Text('Website: entropy-program-web.vercel.app'),
            SizedBox(height: 8),
            Text('Built by Abeer Joshi.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
