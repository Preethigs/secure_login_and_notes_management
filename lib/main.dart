import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: SignUpPage(),
    );
  }
}

/* ---------------- PASSWORD VALIDATION ---------------- */
bool isValidPassword(String password) {
  return password.length >= 8 &&
      RegExp(r'[A-Z]').hasMatch(password) &&
      RegExp(r'[a-z]').hasMatch(password) &&
      RegExp(r'[0-9]').hasMatch(password) &&
      RegExp(r'[!@#\$&*~]').hasMatch(password);
}

/* ---------------- SIGN UP ---------------- */
class SignUpPage extends StatefulWidget {
  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final user = TextEditingController();
  final pass = TextEditingController();

  Future<void> signUp() async {
    if (!isValidPassword(pass.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Weak Password!")),
      );
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("username", user.text);
    await prefs.setString("password", pass.text);

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Sign Up")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: user, decoration: InputDecoration(labelText: "Username")),
            TextField(controller: pass, obscureText: true, decoration: InputDecoration(labelText: "Password")),
            SizedBox(height: 20),
            ElevatedButton(onPressed: signUp, child: Text("SIGN UP")),
          ],
        ),
      ),
    );
  }
}

/* ---------------- LOGIN ---------------- */
class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final user = TextEditingController();
  final pass = TextEditingController();

  int attempts = 2;
  bool disabled = false;

  Future<void> login() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? u = prefs.getString("username");
    String? p = prefs.getString("password");

    if (user.text == u && pass.text == p) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => NotesPage()),
      );
    } else {
      attempts--;
      if (attempts == 0) {
        setState(() => disabled = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Login Disabled")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Wrong! Attempts left: $attempts")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: user, decoration: InputDecoration(labelText: "Username")),
            TextField(controller: pass, obscureText: true, decoration: InputDecoration(labelText: "Password")),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: disabled ? null : login,
              child: Text("LOGIN"),
            ),
          ],
        ),
      ),
    );
  }
}

/* ---------------- NOTES ---------------- */
class NotesPage extends StatefulWidget {
  @override
  _NotesPageState createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  List<String> notes = [];
  final controller = TextEditingController();

  Future<void> loadNotes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    notes = prefs.getStringList("notes") ?? [];
    setState(() {});
  }

  Future<void> saveNotes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setStringList("notes", notes);
  }

  void addNote() {
    if (controller.text.isNotEmpty) {
      notes.add(controller.text);
      controller.clear();
      saveNotes();
      setState(() {});
    }
  }

  void editNote(int index) {
    controller.text = notes[index];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Edit Note"),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () {
              notes[index] = controller.text;
              saveNotes();
              controller.clear();
              Navigator.pop(context);
              setState(() {});
            },
            child: Text("Save"),
          )
        ],
      ),
    );
  }

  void deleteNote(int index) {
    notes.removeAt(index);
    saveNotes();
    setState(() {});
  }

  void logout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Logout?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => LoginPage()),
              );
            },
            child: Text("Yes"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("No"),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Notes"),
        actions: [
          IconButton(icon: Icon(Icons.logout), onPressed: logout),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(10),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: "Enter Note",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton(onPressed: addNote, child: Text("Add Note")),

            SizedBox(height: 10),

            Expanded(
              child: notes.isEmpty
                  ? Center(child: Text("No Notes Yet"))
                  : ListView.builder(
                itemCount: notes.length,
                itemBuilder: (_, i) => Card(
                  child: ListTile(
                    title: Text(notes[i]),
                    leading: IconButton(
                      icon: Icon(Icons.edit),
                      onPressed: () => editNote(i),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => deleteNote(i),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
