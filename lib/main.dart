import 'package:flutter/material.dart';
import 'package:tp4_etudiants_app/models/scol_list.dart';
import 'package:tp4_etudiants_app/ui/scol_list_dialog.dart';
import 'package:tp4_etudiants_app/util/dbuse.dart';
import 'package:tp4_etudiants_app/ui/students_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Class List',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: ShList(),
    );
  }
}

class ShList extends StatefulWidget {
  @override
  _ShListState createState() => _ShListState();
}

class _ShListState extends State<ShList> {
  List<ScolList> scolList = [];
  dbuse helper = dbuse();
  late ScolListDialog dialog;

  @override
  void initState() {
    super.initState();
    dialog = ScolListDialog();
    loadData();
  }

  Future loadData() async {
    await helper.showData(); // Remplit la base avec des données de test
    scolList = await helper.getClasses();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Classes list')),
      body: ListView.builder(
        itemCount: scolList.length,
        itemBuilder: (context, index) {
          return Dismissible(
            key: Key(scolList[index].nomClass),
            onDismissed: (direction) async {
              String strName = scolList[index].nomClass;
              await helper.deleteList(scolList[index]);
              setState(() {
                scolList.removeAt(index);
              });
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("$strName deleted")));
            },
            child: ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => StudentsScreen(scolList[index]),
                  ),
                );
              },
              title: Text(scolList[index].nomClass),
              leading: CircleAvatar(
                child: Text(scolList[index].codClass.toString()),
              ),
              trailing: IconButton(
                icon: Icon(Icons.edit),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) =>
                        dialog.buildDialog(context, scolList[index], false),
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
            builder: (BuildContext context) =>
                dialog.buildDialog(context, ScolList(0, '', 0), true),
          );
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.pink,
      ),
    );
  }
}
