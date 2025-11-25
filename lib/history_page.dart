import 'package:flutter/material.dart';
import 'history_repository.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = HistoryRepository.instance;
    final entries = repo.entries;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
      ),
      body: entries.isEmpty
          ? const Center(
              child: Text('Aucun mouvement pour le moment.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final e = entries[index];
                final dateText =
                    '${e.date.day.toString().padLeft(2, '0')}/${e.date.month.toString().padLeft(2, '0')}/${e.date.year} ${e.date.hour.toString().padLeft(2, '0')}:${e.date.minute.toString().padLeft(2, '0')}';
                IconData icon;
                Color color;

                switch (e.type) {
                  case 'entree':
                    icon = Icons.arrow_downward;
                    color = Colors.green;
                    break;
                  case 'sortie':
                    icon = Icons.arrow_upward;
                    color = Colors.red;
                    break;
                  case 'commande':
                    icon = Icons.shopping_cart;
                    color = Colors.blue;
                    break;
                  default:
                    icon = Icons.info_outline;
                    color = Colors.grey;
                }
                return Card(
                  margin: const EdgeInsets.only(bottom: 8.0),
                  child: ListTile(
                    leading: Icon(icon, color: color),
                    title: Text(e.description),
                    subtitle: Text(
                      dateText,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
