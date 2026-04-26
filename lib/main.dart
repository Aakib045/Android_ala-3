import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'student.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(StudentAdapter());
  await Hive.openBox<Student>('students');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StudentScreen(),
    );
  }
}

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key});

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  final box = Hive.box<Student>('students');

  final nameController = TextEditingController();
  final courseController = TextEditingController();

  void addStudent() {
    final student = Student(
      name: nameController.text,
      course: courseController.text,
    );

    box.add(student);
    nameController.clear();
    courseController.clear();
  }

  void updateStudent(int index) {
    final student = box.getAt(index)!;
    student.name = nameController.text;
    student.course = courseController.text;
    student.save();

    nameController.clear();
    courseController.clear();
  }

  void deleteStudent(int index) {
    box.deleteAt(index);
  }

  void showDialogBox({int? index}) {
    if (index != null) {
      final student = box.getAt(index)!;
      nameController.text = student.name;
      courseController.text = student.course;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(index == null ? "Add Student" : "Update Student"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: courseController, decoration: const InputDecoration(labelText: "Course")),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              if (index == null) {
                addStudent();
              } else {
                updateStudent(index);
              }
              Navigator.pop(context);
              setState(() {});
            },
            child: Text(index == null ? "Add" : "Update"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Student Manager")),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<Student> box, _) {
          if (box.isEmpty) {
            return const Center(child: Text("No Students"));
          }

          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final student = box.getAt(index)!;

              return ListTile(
                title: Text(student.name),
                subtitle: Text(student.course),
                onTap: () => showDialogBox(index: index),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => deleteStudent(index),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialogBox(),
        child: const Icon(Icons.add),
      ),
    );
  }
}