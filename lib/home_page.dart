import 'package:database/Database/db_helper.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> allNotes = [];
  DBHelper? dbRef;

  @override
  void initState() {
    super.initState();
    dbRef = DBHelper.getInstance;
    getNotes();
  }

  void getNotes() async {
    allNotes = await dbRef!.getAllNotes();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Center(child: Text('Notes')),
      ),
      body: allNotes.isNotEmpty
          ? ListView.builder(
              itemCount: allNotes.length,
              itemBuilder: (_, index) {
                return ListTile(
                  leading: Text(allNotes[index][DBHelper.columnNoteSno].toString()),
                  title: Text(allNotes[index][DBHelper.columnNoteTitle]),
                  subtitle: Text(allNotes[index][DBHelper.columnNoteDesc]),
                  trailing: SizedBox(
                    width: 80,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        InkWell(
                          onTap: () async {
                            await showModalBottomSheet(
                            context: context,
                            builder: (context) {
                              return BottomSheetView(
                                isUpdate: true,
                                sno: allNotes[index][DBHelper.columnNoteSno],
                                initialTitle: allNotes[index][DBHelper.columnNoteTitle],
                                initialDesc: allNotes[index][DBHelper.columnNoteDesc],
                              );
                            });
                            getNotes();
                          },
                            child: const Icon(Icons.edit)
                        ),
                        const SizedBox(width: 8,),
                        InkWell(
                          onTap: () async {
                            await dbRef!.deleteNote(sno: allNotes[index][DBHelper.columnNoteSno]);
                            getNotes();
                          },
                          child: const Icon(Icons.delete, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                );
              })
          : const Center(
              child: Text('No Notes Yet!'),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await showModalBottomSheet(
              context: context,
              builder: (context) {
                return const BottomSheetView();
              });
          getNotes();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class BottomSheetView extends StatefulWidget {
  final bool isUpdate;
  final String? initialTitle;
  final String? initialDesc;
  final int? sno;

  const BottomSheetView({
    super.key,
    this.isUpdate = false,
    this.initialTitle,
    this.initialDesc,
    this.sno,
  });

  @override
  State<BottomSheetView> createState() => _BottomSheetViewState();
}

class _BottomSheetViewState extends State<BottomSheetView> {
  late TextEditingController titleController;
  late TextEditingController descController;
  DBHelper? dbRef = DBHelper.getInstance;
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.initialTitle ?? "");
    descController = TextEditingController(text: widget.initialDesc ?? "");
  }

  @override
  void dispose() {
    titleController.dispose();
    descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.all(11.0),
        child: Column(
          children: [
            Text(
              widget.isUpdate ? 'Update Note' : 'Add Note',
              style: const TextStyle(fontSize: 25),
            ),
            const SizedBox(height: 21),
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                hintText: 'Enter the note',
                label: const Text('Note'),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
            const SizedBox(height: 21),
            TextField(
              controller: descController,
              decoration: InputDecoration(
                hintText: 'Enter Description',
                label: const Text('Description'),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
            if (errorMessage.isNotEmpty)
              Text(
                errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
            const SizedBox(height: 21),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11))),
                      onPressed: () async {
                        var title = titleController.text;
                        var desc = descController.text;
                        if (title.isNotEmpty && desc.isNotEmpty) {
                          bool check = false;
                          if (widget.isUpdate) {
                            check = await dbRef!.updateNote(
                                title: title, desc: desc, sno: widget.sno!);
                          } else {
                            check = await dbRef!
                                .addNote(myTitle: title, myDesc: desc);
                          }

                          if (!mounted) return;

                          if (check) {
                            Navigator.pop(context);
                          }
                        } else {
                          setState(() {
                            errorMessage = "Fill All the boxes!";
                          });
                        }
                        titleController.clear();
                        descController.clear();
                      },
                      child: Text(widget.isUpdate ? 'Update' : 'Save')),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11))),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('Cancel')
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
