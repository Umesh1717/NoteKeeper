import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'note_detail.dart';
import 'dart:convert';

class NoteList extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return NoteListState();
  }
}

class NoteListState extends State<NoteList> {
  Map<String, dynamic> notes = {}; // Store fetched notes
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchNotes();
  }

  Future<void> fetchNotes() async {
    try {
      var url = Uri.parse(
        'https://notelist-38812-default-rtdb.firebaseio.com/key.json',
      );
      var response = await http.get(url);

      if (response.statusCode == 200) {
        print("Success: ${response.statusCode}");
        setState(() {
          notes = json.decode(response.body) ?? {};
          isLoading = false;
        });
      } else {
        print("Error: ${response.statusCode}");
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching notes: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> deleteNote(String noteId) async {
    try {
      var url = Uri.parse(
        'https://notelist-38812-default-rtdb.firebaseio.com/key/$noteId.json',
      );
      var response = await http.delete(url);

      if (response.statusCode == 200) {
        // Remove from local state so UI updates instantly
        setState(() {
          notes.remove(noteId);
        });
        print("Note deleted successfully");
      } else {
        print("Error deleting note: ${response.statusCode}");
      }
    } catch (e) {
      print("Error deleting note: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    var notesList = notes.values.toList();
    var notesKeys = notes.keys.toList();
    return Scaffold(
      appBar: AppBar(title: Text("Notes",style: TextStyle(color: Colors.white),),backgroundColor: Colors.indigo  ,),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: notesList.length,
              itemBuilder: (context, index) {
                return Card(
                  elevation: 2.0,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: notesList[index]["priority"]=="High"?Colors.red:Colors.yellow,
                      child: notesList[index]["priority"]=="High"
                          ? Icon(Icons.play_arrow, color: Colors.white)
                          : Icon(Icons.keyboard_arrow_right),
                    ),
                    title: Text(notesList[index]["title"]),
                    subtitle: Text(notesList[index]["description"]),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.grey),
                      onPressed: () {
                        deleteNote(notesKeys[index]);
                      },
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => NoteDetail(["Edit Notes","Update",notesList[index]["title"],notesList[index]["description"],notesKeys[index]])),
                      ).then((refresh){
                        if(refresh==true){
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Data Updated Successfully'),
                            ),
                          );
                          fetchNotes();

                        }
                      });
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => NoteDetail(["Add Notes","Save","",""])),
        ).then((_){
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Data added successfully!'),
            ),
          );
            fetchNotes();
        }),backgroundColor: Colors.indigo,
        child: Icon(Icons.add,color: Colors.white,),
      ),
    );
  }
}
