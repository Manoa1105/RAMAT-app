import 'package:flutter/material.dart';
import 'product_repository.dart';
import 'history_repository.dart';

class CommandePage extends StatefulWidget {
  const CommandePage({super.key});

  @override
  State<CommandePage> createState() => _CommandePageState();
}

class _CommandePageState extends State<CommandePage> {
  final ProductRepository _repository = ProductRepository.instance;

  Future<void> _commanderProduit(Product produit) async {
    final controller = TextEditingController();

    final quantite = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Commander ${produit.nom}'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Quantité',
              hintText: 'Exemple : 10',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                final texte = controller.text.trim();
                final valeur = int.tryParse(texte);
                if (valeur == null || valeur <= 0) {
                  Navigator.of(context).pop();
                  return;
                }
                Navigator.of(context).pop(valeur);
              },
              child: const Text('Valider'),
            ),
          ],
        );
      },
    );

    if (quantite == null) {
      return;
    }

    // Met à jour le stock du client final : une commande ajoute au stock
    ProductRepository.instance.ajouterStock(produit.id, quantite);

    // Ajoute l'opération dans l'historique
    HistoryRepository.instance.addEntry(
      HistoryEntry(
        date: DateTime.now(),
        type: 'commande',
        description:
            'Commande de $quantite ${produit.unite} de ${produit.nom}',
      ),
    );

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Récapitulatif de la commande'),
          content: Text(
            'Matériau : ${produit.nom}\n'
            'Unité : ${produit.unite}\n'
            'Quantité : $quantite',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Commander des matériaux'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _repository.products.length,
        itemBuilder: (context, index) {
          final produit = _repository.products[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12.0),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      produit.imageUrl ?? '',
                      width: 90,
                      height: 90,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          produit.nom,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Unité : ${produit.unite}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${produit.prix} MGA / ${produit.unite}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.teal,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: () => _commanderProduit(produit),
                            child: const Text('Commander'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
