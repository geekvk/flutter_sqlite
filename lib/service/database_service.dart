import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqlite_crud/models/task.dart';

class DatabaseService {
    static Database? _db;
    static final DatabaseService instance = DatabaseService._constructor();

    DatabaseService._constructor();

    final String _tasksTableName = "tasks";
    final String _taskIdColumnName = "id";
    final String _taskContentColumnName = "content";
    final String _taskStatusColumnName = "status";

    Future<Database>get database async{
      if(_db != null){
        return _db!;
      }
      _db = await getDatabase();
        return _db!;

    }

    Future<Database> getDatabase() async{
      final databaseDirPath = await getDatabasesPath();
      final databasePath = join(databaseDirPath, "master_db.db");
      final database = await openDatabase(
        databasePath,
        version : 1,
        onCreate : (db, version){
          db.execute('''
            CREATE TABLE $_tasksTableName(
              $_taskIdColumnName INTEGER PRIMARY KEY,
              $_taskContentColumnName TEXT NOT NULL,
              $_taskStatusColumnName INTEGER NOT NULL
            )
          ''');
        }
      );
      return database;
      
    }

    void addTask(String content) async{
      final db = await database;
      await db.insert(
        _tasksTableName, 
        {
          _taskContentColumnName : content,
          _taskStatusColumnName : 0
        }
      );

    }

    Future<List<Task>> getData() async{
      final db = await getDatabase();
      final data = await db.query(_tasksTableName);
      print(data);
      List<Task> tasks = data.map((e) => Task(status: e["status"] as int, id: e["id"] as int, content: e["content"] as String)).toList();
      return tasks;
    }

    void updateTaskStatus(int id, int status) async{
      final db = await getDatabase();
      await db.update(_tasksTableName, 
        {
          _taskStatusColumnName : status,
        },
        where: 'id = ?',
        whereArgs: [
          id,
        ]
      );
    }

    void deleteTask(int id) async{
      final db = await getDatabase();
      await db.delete(
        _tasksTableName,
        where: 'id = ?',
        whereArgs: [
          id,
        ]
      );
    }
}
