import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/database_helper.dart';
import '../widgets/note_form.dart';
import '../widgets/note_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  late Future<List<Note>> _notes;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  void _loadNotes() {
    _notes = _databaseHelper.getNotes();
  }

  Future<void> _addNote(String content) async {
    if (content.trim().isEmpty) return;

    final note = Note(
      content: content,
      createdAt: DateTime.now(),
    );

    await _databaseHelper.insertNote(note);
    setState(() {
      _loadNotes();
    });
  }

  Future<void> _deleteNote(int id) async {
    await _databaseHelper.deleteNote(id);
    setState(() {
      _loadNotes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мої нотатки'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          NoteForm(onAddNote: _addNote),
          const SizedBox(height: 16),
          Expanded(
            child: FutureBuilder<List<Note>>(
              future: _notes,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Помилка: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Немає збережених нотаток'));
                } else {
                  return NoteList(
                    notes: snapshot.data!,
                    onDeleteNote: _deleteNote,
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}