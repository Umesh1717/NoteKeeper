import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:note_list_flutter/screens/note_list.dart';

class NoteDetail extends StatefulWidget {
  final props;

  NoteDetail(this.props);

  @override
  State<StatefulWidget> createState() {
    return NoteDetailState();
  }
}

class NoteDetailState extends State<NoteDetail> {
  var _priorities = ['High', 'Low'];
  String _selectedPriority = 'High'; // default value
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  Future<void> addData(
    String title,
    String description,
    String priority,
  ) async {
    if (widget.props[1] == "Update") {
      final url = Uri.parse(
        'https://notelist-38812-default-rtdb.firebaseio.com/key/${widget.props[4]}.json',
      );
      final response = await http.put(
        url,
        body: json.encode({
          'title': title,
          'description': description,
          'priority': priority,
        }),
      );
    } else {
      final url = Uri.parse(
        'https://notelist-38812-default-rtdb.firebaseio.com/key.json',
      );
      final response = await http.post(
        url,
        body: json.encode({
          'title': title,
          'description': description,
          'priority': priority,
        }),
      );
    }

  }

  @override
  Widget build(BuildContext context) {
  if(widget.props[1]=="Update"){
    titleController.text = widget.props[2];
    descriptionController.text = widget.props[3];
  }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.props[0], style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.indigo,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.only(top: 15.0, left: 10.0, right: 10.0),
        child: ListView(
          children: [
            ListTile(
              title: DropdownButton<String>(
                items: _priorities.map((String dropDownStringItem) {
                  return DropdownMenuItem<String>(
                    value: dropDownStringItem,
                    child: Text(dropDownStringItem),
                  );
                }).toList(),
                value: _selectedPriority,
                onChanged: (value) {
                  setState(() {
                    _selectedPriority = value!;
                  });
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 15.0, bottom: 15.0),
              child: TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 15.0, bottom: 15.0),
              child: TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 15.0, bottom: 15.0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                      ),
                      child: Text(
                        widget.props[1],
                        style: TextStyle(color: Colors.white),
                      ),
                      onPressed: () {
                        if (titleController.text.trim().isEmpty ||
                            descriptionController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('⚠ Please enter the values'),
                            ),
                          );
                          return;
                        }

                        addData(
                          titleController.text.trim(),
                          descriptionController.text.trim(),
                          _selectedPriority,
                        ).then((_) => Navigator.pop(context, true));
                      },
                    ),
                  ),
                  Container(width: 5.0),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                      ),
                      child: Text(
                        'Delete',
                        style: TextStyle(color: Colors.white),
                      ),
                      onPressed: () {
                        Navigator.pop(context, true);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
