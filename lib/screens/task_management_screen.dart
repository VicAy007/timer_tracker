import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/widgets/add_task_dialog.dart';
import 'package:time_tracker/providers/time_entry_provider.dart';

class TaskManagementScreen extends StatelessWidget {
  const TaskManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Manage Tasks')),
      body: Consumer<TimeEntryProvider>(
        builder: (context, provider, child) {
          if (provider.tasks.isEmpty) {
            return const Center(child: Text('No tasks available.'));
          }
          return ListView.builder(
            itemCount: provider.tasks.length,
            itemBuilder: (context, index) {
              final task = provider.tasks[index];
              return ListTile(
                title: Text(task.name),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => provider.deleteTask(task.id),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Task',
        onPressed: () async {
          final name = await showDialog<String>(
            context: context,
            builder: (_) => const AddTaskDialog(),
          );
          if (name != null && context.mounted) {
            context.read<TimeEntryProvider>().addTask(name);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
