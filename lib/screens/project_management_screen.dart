import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/time_entry_provider.dart';
import '../widgets/add_project_dialog.dart';

class ProjectManagementScreen extends StatelessWidget {
  const ProjectManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true,title: const Text('Manage Projects')),
      body: Consumer<TimeEntryProvider>(
        builder: (context, provider, child) {
          if (provider.projects.isEmpty) {
            return const Center(child: Text('No projects available.'));
          }
          return ListView.builder(
            itemCount: provider.projects.length,
            itemBuilder: (context, index) {
              final project = provider.projects[index];
              return ListTile(
                title: Text(project.name),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => provider.deleteProject(project.id),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Project',
        onPressed: () async {
          final name = await showDialog<String>(
            context: context,
            builder: (_) => const AddProjectDialog(),
          );
          if (name != null && context.mounted) {
            context.read<TimeEntryProvider>().addProject(name);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
