import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:todo_app_sqflite/task.dart';

class DatabaseServices{

  //create an instance of db
  static final DatabaseServices instance = DatabaseServices._init();

  //create a constructor
  DatabaseServices._init();

  static Database? _db;

  Future<Database> get database async{
    if(_db != null) return _db!;
    _db = await getDatabase();
    return _db!;
  }

  Future<Database> getDatabase() async{
    final databaseDirPath = await getDatabasesPath();

    final databasePath = join(databaseDirPath, "master_db.db");

    final database = await openDatabase(
      version: 1,
      databasePath,
      onCreate: (db, version){
        db.execute("""
        CREATE TABLE task (
        id INTEGER PRIMARY KEY,
        content TEXT NOT NULL,
        status INTEGER NOT NULL
        )""");
      }
    );
    return database;
  }

  void addTask(String content) async{
    final db = await database;

    await db.insert("task", {
      "content"  : content,
      "status" : 0,
    });
    print("added");
  }


  void updateTask(int id, int status) async{
    final db = await database;

    await db.update("task", {
      "status" : status,},
      where : "id = ?",
      whereArgs : [id,],
    );
  }

  void deleteTask(int id) async{
    final db = await database;

    await db.delete("task",
      where : "id = ?",
      whereArgs : [id,],
    );
  }

  Future <List<Task>> getTask() async{
    final db = await database;

    final data = await db.query("task");
    List<Task> task = data.map((e) => Task(id: e["id"] as int, status: e["status"] as int , content: e["content"] as String),
    ).toList();
    return task;
  }
}