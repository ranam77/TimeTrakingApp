import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:provider/provider.dart';
import 'data/providers/time_entry_provider.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/project_management_screen.dart';
import 'ui/screens/task_management_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initLocalStorage();
  runApp(MyApp(localStorage: localStorage));
}
class MyApp extends StatelessWidget {
  final LocalStorage localStorage;
  const MyApp({Key? key, required this.localStorage}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => TimeEntryProvider(localStorage)),
      ],
      child: MaterialApp(
        title: 'Time Tracking App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(),
        initialRoute: '/',
        routes: {
          '/': (context) => HomeScreen(),
          '/manage_project': (context) => ProjectManagementScreen(),
          '/manage_tasks': (context) => TaskManagementScreen(),
        },
      ),
    );
  }
}