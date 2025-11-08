import 'package:flutter/material.dart';
import '../models/list_etudiants.dart';
import '../models/scol_list.dart';
import '../util/dbuse.dart';
import 'list_student_dialog.dart';

class StudentsScreen extends StatefulWidget {
  final ScolList scolList;
  StudentsScreen(this.scolList);

  @override
  _StudentsScreenState createState() => _StudentsScreenState(this.scolList);
}

class _StudentsScreenState extends State<StudentsScreen> {
  final ScolList scolList;
  _StudentsScreenState(this.scolList);

  dbuse helper = dbuse();
  List<ListEtudiants> students = [];

  @override
  Widget build(BuildContext context) {
    helper = dbuse();
    ListStudentDialog dialog = ListStudentDialog();

    showData(this.scolList.codClass);

    return Scaffold(
      appBar: AppBar(title: Text(scolList.nomClass)),
      body: ListView.builder(
        itemCount: students.length,
        itemBuilder: (context, index) {
          return Dismissible(
            key: Key(students[index].nom),
            onDismissed: (direction) {
              String strName = students[index].nom;
              helper.deleteStudent(students[index]);
              setState(() {
                students.removeAt(index);
              });
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("$strName supprimé")));
            },
            child: ListTile(
              title: Text(students[index].nom),
              subtitle: Text(
                'Prénom: ${students[index].prenom} - Date de naissance: ${students[index].datNais}',
              ),
              trailing: IconButton(
                icon: Icon(Icons.edit),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) =>
                        dialog.buildAlert(context, students[index], false),
                  );
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (BuildContext context) => dialog.buildAlert(
              context,
              ListEtudiants(0, scolList.codClass, '', '', ''),
              true,
            ),
          );
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.pink,
      ),
    );
  }

  Future showData(int idList) async {
    await helper.openDb();
    students = await helper.getEtudiants(idList);
    setState(() {
      students = students;
    });
  }
}
