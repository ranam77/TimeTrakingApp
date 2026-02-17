import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:timetrackingapp/ui/screens/add_time_entry_screen.dart';
import '../../data/models/time_entry.dart';
import '../../data/providers/time_entry_provider.dart';
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Time Tracking"),
        backgroundColor: Colors.teal[800],
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.yellow[600],
          labelColor: Colors.white,
          unselectedLabelColor: Colors.black,
          tabs: [
            Tab(text: "All Entries",),
            Tab(text: "Grouped by Project"),
          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.teal),
              child: Text('Menu',
                  style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              leading: Icon(Icons.folder, color: Colors.black),
              title: Text('Projects'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/manage_project');
              },
            ),
            ListTile(
              leading: Icon(Icons.list, color: Colors.black),
              title: Text('Tasks'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/manage_tasks');
              },
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          LoadAllEntites(context),
          Loadbyproject(context),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddTimeEntryScreen()),
          );
        },
        child: Icon(Icons.add),
        tooltip: 'Add Time Entry',
        backgroundColor: Colors.yellow[800],
      ),

    );
  }

  Widget LoadAllEntites(BuildContext context) {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, child) {
        if (provider.entries.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image(
                  image: AssetImage('images/sandclock.png'),
                  width: 100,
                  height: 100,
                ),
                SizedBox(height: 20),
                Text(
                  'No Time Entries yet!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Press + button to add yor first entry.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          itemCount: provider.entries.length,
          itemBuilder: (context, index) {
            final entry = provider.entries[index];
            String formattedDate = DateFormat('MMM dd, yyyy').format(entry.date);
            return Card(
              margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: ListTile(
                        title: Text("${provider.getprojectname(
                            entry.projectId)} - ${provider.gettaskname(
                            entry.taskId)}",
                            style: TextStyle(
                                color: Colors.teal, fontSize: 18)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Time: ${entry.totalTime} hours',
                                style: TextStyle(fontSize: 12)),
                            Text('Date: $formattedDate', style: TextStyle(
                                color: Colors.blueGrey, fontSize: 12),),
                            Text('Note: ${entry.notes}',
                                style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    ),
                    IconButton( // The delete button on the left
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          provider.deleteEntry(entry.id);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(
                              '${provider.entries[index]} deleted')),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget Loadbyproject(BuildContext context) {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, child) {
        if (provider.entries.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image(
                  image: AssetImage('images/sandclock.png'),
                  width: 100,
                  height: 100,
                ),
                SizedBox(height: 20),
                Text(
                  'No Time Entries yet!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Press + button to add yor first entry.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          );
        }
        var grouped = groupBy(provider.entries, (TimeEntry e) => e.projectId);
        return ListView(
          children: grouped.entries.map((entry) {
            String projectName = getProjectNameById(
                context, entry.key);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child:
                  Card(
                    margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: ListTile(
                              title: Text(
                                "$projectName ",
                                style: TextStyle(
                                    color: Colors.teal, fontSize: 18),
                              ),
                              subtitle: Column(
                                  children: [
                                    LoadRelatedEntries(provider , entry),
                                  ]
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        );
      },
    );
  }

  String getProjectNameById(BuildContext context, String categoryId) {
    var project = Provider
        .of<TimeEntryProvider>(context, listen: false)
        .projects
        .firstWhere((cat) => cat.id == categoryId);
    return project.name;
  }

  ListView LoadRelatedEntries(TimeEntryProvider provider , MapEntry<String, List<TimeEntry>> entry) {

    return ListView.builder(
      physics:
      NeverScrollableScrollPhysics(),
      shrinkWrap:
      true,
      itemCount: entry.value.length,
      itemBuilder: (context, index) {
        TimeEntry e = entry.value[index];
        String formattedDate = DateFormat('MMM dd, yyyy').format(e.date);
        return ListTile(
          title: Text("- ${provider.gettaskname(e.taskId)}: ${e.totalTime} hours ($formattedDate)"),
        );
      },
    );
  }
}




