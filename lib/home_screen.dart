import 'package:flowly/Model/note_model.dart';
import 'package:flowly/Screens/note_editor_screen.dart';
import 'package:flowly/Widgets/note_card.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:share_plus/share_plus.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Note? selectedNote;

  // --- Logic Handling ---

  // Centralized logic for what happens when a card is tapped
  void _handleNoteTap(Note note) {
    if (selectedNote != null) {
      // If we are currently selecting notes, tapping toggles selection
      setState(() {
        selectedNote = (selectedNote == note) ? null : note;
      });
    } else {
      // Normal Navigation: Go to Editor
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NoteEditorScreen(note: note),
        ),
      );
    }
  }

  void _handleNoteLongPress(Note note) {
    setState(() {
      selectedNote = note;
    });
  }

  void _clearSelection() {
    setState(() {
      selectedNote = null;
    });
  }

  void _shareNote() {
    if (selectedNote != null) {
      final String textToShare = "${selectedNote!.title}\n\n${selectedNote!.content}";
      Share.share(textToShare);
      _clearSelection();
    }
  }

  void _showDeleteConfirmation(BuildContext context) {
    if (selectedNote == null) return;
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C3E50),
          title: const Text('Delete Note?', style: TextStyle(color: Colors.white)),
          content: const Text(
            'This action cannot be undone.', 
            style: TextStyle(color: Colors.white70)
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
              onPressed: () {
                selectedNote!.delete();
                _clearSelection();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final notesBox = Hive.box<Note>('notes');
    final bool isSelectionMode = selectedNote != null;

    return PopScope(
      canPop: !isSelectionMode,
      onPopInvokedWithResult: (didPop, result) {
        if (isSelectionMode) {
          _clearSelection();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1A1A), // Darker, cleaner background
        
        // Animated FAB that scales down when selecting
        floatingActionButton: AnimatedScale(
          scale: isSelectionMode ? 0.0 : 1.0, 
          duration: const Duration(milliseconds: 200),
          child: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NoteEditorScreen()),
              );
            },
            backgroundColor: const Color(0xFF2C3E50),
            shape: const CircleBorder(),
            child: const Icon(Icons.add, color: Colors.white, size: 32),
          ),
        ),
        
        body: CustomScrollView(
          slivers: [
            // 1. The Modern Collapsing App Bar
            SliverAppBar(
              expandedHeight: 120.0,
              floating: true,
              pinned: true,
              backgroundColor: const Color(0xFF1A1A1A),
              leading: isSelectionMode
                  ? IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: _clearSelection,
                    )
                  : null,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                title: Text(
                  isSelectionMode ? '1 Selected' : 'My Notes',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              actions: isSelectionMode
                  ? [
                      IconButton(
                        icon: const Icon(Icons.share, color: Colors.white),
                        onPressed: _shareNote,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => _showDeleteConfirmation(context),
                      ),
                      const SizedBox(width: 10),
                    ]
                  : [],
            ),

            // 2. The Grid of Notes
            ValueListenableBuilder(
              valueListenable: notesBox.listenable(),
              builder: (context, Box<Note> box, _) {
                if (box.values.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(
                      child: Text(
                        "No notes yet.\nTime to write something!",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ),
                  );
                }

                // Reverse to show newest first
                final notes = box.values.toList().reversed.toList();

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.0,
                      mainAxisSpacing: 12.0,
                      childAspectRatio: 0.85, 
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final note = notes[index];
                        final isSelected = selectedNote == note;

                        // UI Fix: Use Stack to overlay the selection visual
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            // Small white border pop when selected
                            border: isSelected 
                                ? Border.all(color: Colors.white, width: 2) 
                                : Border.all(color: Colors.transparent, width: 2),
                          ),
                          child: Stack(
                            children: [
                              // The Actual Card
                              // CRITICAL FIX: Pass logic INTO the card
                              Positioned.fill(
                                child: NoteCard(
                                  note: note,
                                  onTap: () => _handleNoteTap(note),
                                  onLongPress: () => _handleNoteLongPress(note),
                                ),
                              ),
                              
                              // Selection Overlay (Darken + Checkmark)
                              if (isSelected)
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.4),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: const Center(
                                      child: CircleAvatar(
                                        backgroundColor: Colors.white,
                                        radius: 20,
                                        child: Icon(Icons.check, color: Colors.black),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                      childCount: notes.length,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}