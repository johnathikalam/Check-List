import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:todo_app_sqflite/database_services.dart';
import 'package:todo_app_sqflite/task.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DatabaseServices _databaseServices;
  String ? _task = null;
  final TextEditingController _taskControler = TextEditingController();

  @override
  void initState() {
    _databaseServices = DatabaseServices.instance;
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("To Do List",
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).primaryColor,
        ),),),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).secondaryHeaderColor,
        onPressed: (){
          showDialog(
              context: context,
              builder: (_) =>
                  AlertDialog(
                    backgroundColor: Theme.of(context).secondaryHeaderColor,
                    title: Text("Add Task", style: TextStyle(color:Theme.of(context).primaryColor, fontWeight: FontWeight.w500),),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10,),
                        TextField(
                          controller: _taskControler,
                          style: TextStyle(color: Theme.of(context).secondaryHeaderColor),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Theme.of(context).primaryColor,
                            hintText: "Task...",
                            hintStyle: TextStyle(color: Theme.of(context).secondaryHeaderColor),

                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(25.0)),
                            ),
                            contentPadding: const EdgeInsets.only(right: 10, bottom: 10, left: 20, top: 10),
                          ),
                          maxLines: null,
                        ),
                        const SizedBox(height: 10,),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: TextButton(
                            onPressed: () {
                              if (_taskControler != "") {
                                _databaseServices.addTask(_taskControler.text.toString());
                                _taskControler.clear();
                                setState(() {});
                                Navigator.pop(context);
                              }},
                            child: Text( "Submit", style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
          );
        },
        child: Icon(Icons.add),
      ),

      body: FutureBuilder(
          future: _databaseServices.getTask(),
          builder: (context, snapshot) {
            return ListView.builder(
              itemCount: snapshot.data?.length ?? 0,
              itemBuilder: (context, index) {
              Task task = snapshot.data![index];
              return Container(
                margin: EdgeInsets.only(left: 10, top: 5, right: 10, bottom: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  color: Theme.of(context).primaryColor,
                ),
                child: ListTile(
                  onLongPress: (){
                    _databaseServices.deleteTask(task.id);
                    setState(() {});
                  },
                  title: Text(task.content, style: TextStyle(color: Theme.of(context).secondaryHeaderColor, fontWeight: FontWeight.w500),),
                  trailing: Checkbox(
                    shape: CircleBorder(side: BorderSide(color: Theme.of(context).secondaryHeaderColor)),
                      checkColor: Theme.of(context).secondaryHeaderColor,
                      activeColor: Colors.transparent,
                      side: MaterialStateBorderSide.resolveWith(
                            (states) => BorderSide(
                            width: 1.5,
                            color: task.status == 1 ? Colors.transparent : Theme.of(context).secondaryHeaderColor
                            ),
                      ),
                      value: task.status == 1,
                      onChanged: (value){
                        _databaseServices.updateTask(task.id, value == true ? 1 : 0);
                        setState(() {});
                      })
                ),
              );
            },);
          },
      )
    );
  }
}
