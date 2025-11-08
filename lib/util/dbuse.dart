import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:tp4_etudiants_app/models/list_etudiants.dart';
import 'package:tp4_etudiants_app/models/scol_list.dart';
import 'package:intl/intl.dart';

class dbuse {
  final int version = 1;
  Database? db;

  static final dbuse _dbHelper = dbuse._internal();
  dbuse._internal();
  factory dbuse() => _dbHelper;

  Future<Database> openDb() async {
    db ??= await openDatabase(
      join(await getDatabasesPath(), 'scol.db'),
      onCreate: (database, version) {
        database.execute(
          'CREATE TABLE classes(codClass INTEGER PRIMARY KEY, nomClass TEXT, nbreEtud INTEGER)',
        );
        database.execute(
          'CREATE TABLE etudiants(id INTEGER PRIMARY KEY, codClass INTEGER, nom TEXT, prenom TEXT, datNais TEXT, FOREIGN KEY(codClass) REFERENCES classes(codClass))',
        );
      },
      version: version,
    );

    return db!;
  }

  // -----------------------------
  // CRUD pour les classes
  // -----------------------------
  Future<int> insertClass(ScolList list) async {
    await openDb();
    int codClass = await db!.insert(
      'classes',
      list.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return codClass;
  }

  Future<List<ScolList>> getClasses() async {
    await openDb();
    final List<Map<String, dynamic>> maps = await db!.query('classes');
    return List.generate(maps.length, (i) {
      return ScolList(
        maps[i]['codClass'],
        maps[i]['nomClass'],
        maps[i]['nbreEtud'],
      );
    });
  }

  Future<int> deleteList(ScolList list) async {
    await openDb();
    int result = await db!.delete(
      'classes',
      where: 'codClass = ?',
      whereArgs: [list.codClass],
    );
    return result;
  }

  // -----------------------------
  // CRUD pour les étudiants
  // -----------------------------
  Future<int> insertEtudiants(ListEtudiants etud) async {
    await openDb();
    int id = await db!.insert(
      'etudiants',
      etud.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return id;
  }

  Future<List<ListEtudiants>> getEtudiants(int code) async {
    await openDb();
    final List<Map<String, dynamic>> maps = await db!.query(
      'etudiants',
      where: 'codClass = ?',
      whereArgs: [code],
    );
    return List.generate(maps.length, (i) {
      return ListEtudiants(
        maps[i]['id'],
        maps[i]['codClass'],
        maps[i]['nom'],
        maps[i]['prenom'],
        maps[i]['datNais'],
      );
    });
  }

  Future<int> deleteStudent(ListEtudiants student) async {
    await openDb();
    int result = await db!.delete(
      'etudiants',
      where: 'id = ?',
      whereArgs: [student.id],
    );
    return result;
  }

  // -----------------------------
  // Méthode showData() pour insérer des données de test
  // -----------------------------
  Future showData() async {
    await _dbHelper.openDb();

    // 🔹 insérer quelques classes
    ScolList list1 = ScolList(11, "DSI31", 30);
    int ClassId1 = await _dbHelper.insertClass(list1);

    ScolList list2 = ScolList(12, "DSI32", 26);
    int ClassId2 = await _dbHelper.insertClass(list2);

    ScolList list3 = ScolList(13, "DSI33", 28);
    int ClassId3 = await _dbHelper.insertClass(list3);

    // 🔹 format de date
    String dateStart = '22-04-2021';
    DateFormat inputFormat = DateFormat('dd-MM-yyyy');
    DateTime input = inputFormat.parse(dateStart);
    String datee = DateFormat('dd-MM-yyyy').format(input);

    final DateTime now = DateTime.now();
    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    final String formatted = formatter.format(now);

    // 🔹 insérer quelques étudiants
    ListEtudiants etud = ListEtudiants(
      1,
      ClassId1,
      "Ali",
      "Ben Mohamed",
      datee,
    );
    int etudId1 = await insertEtudiants(etud);

    print('classe Id: $ClassId1');
    print('etudiant Id: $etudId1');

    etud = ListEtudiants(2, ClassId2, "Salah", "Ben Salah", datee);
    await insertEtudiants(etud);

    etud = ListEtudiants(3, ClassId2, "Slim", "Ben Slim", datee);
    await insertEtudiants(etud);

    etud = ListEtudiants(4, ClassId3, "Foulen", "Ben Foulen", datee);
    await insertEtudiants(etud);
  }

  Future testDb() async {
    db = await openDb();
    await db?.execute('INSERT INTO classes VALUES (101, "DSI31", 28)');
    await db?.execute(
      'INSERT INTO etudiants VALUES (1, 101, "Ben Foulen", "Foulen", "05/10/2023")',
    );
    List classes = await db!.rawQuery('select * from classes');
    List etudiants = await db!.rawQuery('select * from etudiants');
    print(classes[0]);
    print(etudiants[0]);
  }
}
