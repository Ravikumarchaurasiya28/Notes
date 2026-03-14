import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  //Singleton
  DBHelper._();

  static final DBHelper getInstance = DBHelper._();
  static const String tableNote = "note";
  static const String columnNoteSno = "s_no";
  static const String columnNoteTitle = "title";
  static const String columnNoteDesc = "desc";

  Database? myDb;

  //db open (path -> if exists the open else create db)
  Future<Database> getDB() async {
    myDb ??= await openDB();
    return myDb!;
  }

  Future<Database> openDB() async {
    Directory appDir = await getApplicationDocumentsDirectory();

    String dbPath = join(appDir.path, "noteDB.db");

    return await openDatabase(dbPath, onCreate: (db, version) {
      //create all tables here
      db.execute(
          "create table $tableNote ( $columnNoteSno integer primary key autoincrement, $columnNoteTitle text, $columnNoteDesc text)");
    }, version: 1);
  }

  //queries
  //insertion
  Future<bool> addNote({required String myTitle, required String myDesc}) async {
    var db = await getDB();

    int rowsEffected = await db.insert(tableNote, {
      columnNoteTitle: myTitle,
      columnNoteDesc: myDesc,
    });

    return rowsEffected > 0;
  }

  //reading
  Future<List<Map<String, dynamic>>> getAllNotes() async {
    var db = await getDB();

    List<Map<String, dynamic>> myData = await db.query(tableNote);

    return myData;
  }

  Future<bool> updateNote(
      {required String title, required String desc, required int sno}) async {
    var db = await getDB();

    int rowsAffected = await db.update(
        tableNote,
        {
          columnNoteTitle: title,
          columnNoteDesc: desc,
        },
        where: "$columnNoteSno = ?",
        whereArgs: [sno]);

    return rowsAffected > 0;
  }

  Future<bool> deleteNote({required int sno}) async {
    var db = await getDB();

    int rowsAffected = await db.delete(tableNote,
        where: "$columnNoteSno = ?", whereArgs: [sno]);

    return rowsAffected > 0;
  }
}
