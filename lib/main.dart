import 'package:flutter/material.dart';
import 'package:note_list_flutter/screens/note_list.dart';

void main() {
  runApp(MyApp());
}
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NoteKeeper',
      debugShowCheckedModeBanner: false,
      home: NoteList(),
    );
  }
}