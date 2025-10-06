import 'package:flutter/material.dart';
import 'package:sqlite_crud/models/task.dart';
import 'package:sqlite_crud/service/database_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _databaseService = DatabaseService.instance;
  String? _task = null;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: _addTaskButton(),
      body : _taskList()
    );
  }

  Widget _addTaskButton(){
    return FloatingActionButton(
      onPressed: (){
        showDialog(context: context, builder: (_) => AlertDialog(
          title: const Text("Add"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (value){
                  setState(() {
                    _task = value;
                  });
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Todo Content"
                ),
              ),
              MaterialButton(
                onPressed: (){
                  if(_task == null || _task == ""){
                    return;
                  }
                  _databaseService.addTask(_task!);
                  setState(() {
                    _task = null;
                  });

                  Navigator.pop(context);
                
                },
                color: Theme.of(context).colorScheme.primary,
                child: const Text(
                  "Done",
                  style: TextStyle(
                    color: Colors.white
                  ),
                ),
              )
            ],
          ),
        ));
      },
      child: const Icon(
        Icons.add
      ),
    );
  }

  Widget _taskList(){
    return FutureBuilder(
      future: _databaseService.getData(), 
      builder: (context,snapshot){
        return ListView.builder(
          itemCount: snapshot.data?.length ?? 0,
          itemBuilder: (context, index){
            Task task = snapshot.data![index];
            return ListTile(
              onLongPress: () => {
                _databaseService.deleteTask(task.id),
                setState(() {
                  
                })
              },
              title: Text(task.content),
              trailing: Checkbox(value: task.status == 1, onChanged: (value){
                _databaseService.updateTaskStatus(task.id, value == true ? 1 : 0);
                setState(() {
                  
                });
              }),
            );
          }
        );
      }
    );
  }
}