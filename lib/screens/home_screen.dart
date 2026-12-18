import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/time_entry_provider.dart';
import 'add_time_entry_screen.dart';
import 'project_management_screen.dart';
import 'task_management_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMd();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text('Time Entries'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'All Entries'),
              Tab(text: 'Grouped by Projects'),
            ],
          ),
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    'Time Tracker',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.folder),
                title: const Text('Projects'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const ProjectManagementScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.task_alt),
                title: const Text('Tasks'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const TaskManagementScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        body: Consumer<TimeEntryProvider>(
          builder: (context, provider, child) {
            if (provider.entries.isEmpty) {
              return const TabBarView(
                children: [
                  Center(child: Text('No time entries yet.')),
                  Center(child: Text('No grouped entries yet.')),
                ],
              );
            }

            final grouped = provider.entriesGroupedByProject;

            return TabBarView(
              children: [
                ListView.builder(
                  itemCount: provider.entries.length,
                  itemBuilder: (context, index) {
                    final entry = provider.entries[index];
                    final projectName = provider.projectNameById(
                      entry.projectId,
                    );
                    final taskName = provider.taskNameById(entry.taskId);

                    return Dismissible(
                      key: ValueKey(entry.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        color: Theme.of(context).colorScheme.errorContainer,
                        child: const Icon(Icons.delete),
                      ),
                      onDismissed: (_) => provider.deleteTimeEntry(entry.id),
                      child: ListTile(
                        title: Text('$projectName • $taskName'),
                        subtitle: Text(
                          '${entry.totalTime} h • ${dateFormat.format(entry.date)} • ${entry.notes}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => provider.deleteTimeEntry(entry.id),
                        ),
                      ),
                    );
                  },
                ),
                ListView(
                  children: grouped.entries.map((group) {
                    final projectName = provider.projectNameById(group.key);
                    final totalHours = group.value.fold<double>(
                      0,
                      (sum, item) => sum + item.totalTime,
                    );

                    return ExpansionTile(
                      title: Text(projectName),
                      subtitle: Text(
                        'Total: ${totalHours.toStringAsFixed(1)} h',
                      ),
                      children: group.value.map((entry) {
                        final taskName = provider.taskNameById(entry.taskId);
                        return ListTile(
                          title: Text(taskName),
                          subtitle: Text(
                            '${dateFormat.format(entry.date)} — ${entry.notes}',
                          ),
                          trailing: Text('${entry.totalTime} h'),
                        );
                      }).toList(),
                    );
                  }).toList(),
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Add Time Entry',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const AddTimeEntryScreen(),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
