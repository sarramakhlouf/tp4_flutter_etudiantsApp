import 'package:flutter/material.dart';
import '../util/dbuse.dart';
import '../models/scol_list.dart';

class ScolListDialog {
  final txtNomClass = TextEditingController();
  final txtNbreEtud = TextEditingController();

  Widget buildDialog(BuildContext context, ScolList list, bool isNew) {
    dbuse helper = dbuse();

    if (!isNew) {
      txtNomClass.text = list.nomClass;
      txtNbreEtud.text = list.nbreEtud.toString();
    }

    return AlertDialog(
      title: Text((isNew) ? 'Nouvelle classe' : 'Modifier la classe'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            TextField(
              controller: txtNomClass,
              decoration: InputDecoration(hintText: 'Nom de la classe'),
            ),
            TextField(
              controller: txtNbreEtud,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(hintText: 'Nombre d\'étudiants'),
            ),
            ElevatedButton(
              child: Text('Enregistrer'),
              onPressed: () {
                list.nomClass = txtNomClass.text;
                list.nbreEtud = int.parse(txtNbreEtud.text);
                helper.insertClass(list);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
