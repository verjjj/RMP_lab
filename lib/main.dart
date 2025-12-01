import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class Task {
  String name;
  String info;
  bool done;

  Task({required this.name, required this.info, this.done = false});
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo',
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Task> allTasks = [];
  bool showDone = false;

@override
  void initState() {
    super.initState();
  }

  void addTask(Task newTask) {
    setState(() {
      allTasks.add(newTask);
    });
  }

  void updateTask(int index, Task updatedTask) {
    setState(() {
      allTasks[index] = updatedTask;
    });
  }

  void deleteTask(int index) {
    setState(() {
      allTasks.removeAt(index);
    });
  }

  void statusDone(int index) {
    setState(() {
      allTasks[index].done = !allTasks[index].done;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Task> visibleTasks = allTasks.where((task) {
      return showDone ? task.done : !task.done;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Todo'),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: Text('Текущие'),
                onTap: () {
                  setState(() {
                    showDone = false;
                  });
                },
              ),
              PopupMenuItem(
                child: Text('Выполненные'),
                onTap: () {
                  setState(() {
                    showDone = true;
                  });
                },
              ),
            ],
          ),
        ],
      ),
      body: visibleTasks.isEmpty
      ? Center(child: Text('Нет задач'))
      : ListView.builder(
        itemCount: visibleTasks.length,
        itemBuilder: (context, index) {
          Task currentTask = visibleTasks[index];
          int mainListIndex = allTasks.indexOf(currentTask);
          
          return ListTile(
            title: Text(currentTask.name),
            subtitle: Text(currentTask.info),
            trailing: IconButton(
              icon: Icon(
                currentTask.done 
                    ? Icons.check_box 
                    : Icons.check_box_outline_blank
              ),
              onPressed: () {
                statusDone(mainListIndex);
              },
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditPage(
                    task: currentTask,
                    onSave: (updatedTask) {
                      updateTask(mainListIndex, updatedTask);
                    },
                    onDelete: () {
                      deleteTask(mainListIndex);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          Task? result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddPage()),
          );
          if (result != null) {
            addTask(result);
          }
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

class AddPage extends StatefulWidget {
  @override
  _AddPageState createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final nameController = TextEditingController();
  final infoController = TextEditingController();

@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Добавить задачу')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(hintText: 'Название'),
            ),
            TextField(
              controller: infoController,
              decoration: InputDecoration(hintText: 'Описание'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  Navigator.pop(
                    context,
                    Task(
                      name: nameController.text,
                      info: infoController.text,
                    ),
                  );
                }
              },
              child: Text('Добавить'),
            ),
          ],
        ),
      ),
    );
  }
}

class EditPage extends StatefulWidget {
  final Task task;
  final Function(Task) onSave;
  final Function() onDelete;

  EditPage({required this.task, required this.onSave, required this.onDelete});

  @override
  _EditPageState createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  late TextEditingController nameController;
  late TextEditingController infoController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.task.name);
    infoController = TextEditingController(text: widget.task.info);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Редактировать')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nameController),
            TextField(controller: infoController),
            SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    Task updatedTask = Task(
                      name: nameController.text,
                      info: infoController.text,
                      done: widget.task.done,
                    );
                    widget.onSave(updatedTask);
                    Navigator.pop(context);
                  },
                  child: Text('Сохранить'),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    widget.onDelete();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: Text('Удалить', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}