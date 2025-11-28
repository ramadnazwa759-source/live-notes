import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CollectionReference _notes =
      FirebaseFirestore.instance.collection('notes');

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

void _showForm(BuildContext context, {DocumentSnapshot? document}) {
  if (document != null) {
    // mode edit
    _titleController.text = document['title'];
    _contentController.text = document['content'];
  } else {
    // mode tambah
    _titleController.clear();
    _contentController.clear();
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Judul'),
          ),
          TextField(
            controller: _contentController,
            decoration: const InputDecoration(labelText: 'Isi Catatan'),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              final String title = _titleController.text;
              final String content = _contentController.text;

              if (title.isEmpty || content.isEmpty) return;

              if (document == null) { // tambah
                await _notes.add({
                  "title": title,
                  "content": content,
                  "timestamp": FieldValue.serverTimestamp(),
                });
              } else { // update
                await _notes.doc(document.id).update({
                  "title": title,
                  "content": content,
                });
              }
              _titleController.clear();
              _contentController.clear();
              Navigator.of(context).pop();
            },
            child: Text(document == null ? "Simpan Catatan" : "Update Catatan"),
          ),
        ],
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Live Notes Fire")),
      body: StreamBuilder(
        stream: _notes.orderBy('timestamp', descending: true).snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Belum ada catatan."));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final DocumentSnapshot document = snapshot.data!.docs[index];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  onTap: () {
                    _showForm(context, document: document);
                  },
                  title: Text(
                    document['title'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(document['content']),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      _notes.doc(document.id).delete();
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
