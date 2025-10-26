import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/note.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final dbHelper = DatabaseHelper.instance;
  final titleController = TextEditingController();
  final contentController = TextEditingController();

  List<Note> notes = [];

  @override
  void initState() {
    super.initState();
    refreshNotes();
  }

  void refreshNotes() async {
    final data = await dbHelper.getNotes();
    setState(() => notes = data);
  }

  void clearFields() {
    titleController.clear();
    contentController.clear();
  }

  void saveNote() async {
    if (titleController.text.isEmpty || contentController.text.isEmpty) return;

    await dbHelper.insert(Note(
      title: titleController.text,
      content: contentController.text,
    ));
    clearFields();
    refreshNotes();
  }

  void editNoteDialog(Note note) {
    titleController.text = note.title;
    contentController.text = note.content;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Editar Nota"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: "Título")),
            TextField(controller: contentController, decoration: const InputDecoration(labelText: "Contenido")),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Cancelar"),
            onPressed: () {
              clearFields();
              Navigator.pop(context);
            },
          ),
          ElevatedButton(
            child: const Text("Guardar"),
            onPressed: () async {
              await dbHelper.update(Note(
                id: note.id,
                title: titleController.text,
                content: contentController.text,
              ));
              Navigator.pop(context);
              clearFields();
              refreshNotes();
            },
          ),
        ],
      ),
    );
  }

  void deleteNoteDialog(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar Nota"),
        content: const Text("¿Seguro que deseas eliminar esta nota?"),
        actions: [
          TextButton(
            child: const Text("Cancelar"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Eliminar"),
            onPressed: () async {
              await dbHelper.delete(id);
              Navigator.pop(context);
              refreshNotes();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mis Notas")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: "Título")),
            TextField(controller: contentController, decoration: const InputDecoration(labelText: "Contenido")),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: saveNote, child: const Text("Guardar Nota")),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];
                  return Card(
                    child: ListTile(
                      title: Text(note.title),
                      subtitle: Text(note.content),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: const Icon(Icons.edit), onPressed: () => editNoteDialog(note)),
                          IconButton(icon: const Icon(Icons.delete), onPressed: () => deleteNoteDialog(note.id!)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
