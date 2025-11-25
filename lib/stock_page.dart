import 'package:flutter/material.dart';
import 'product_repository.dart';
import 'history_repository.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  final ProductRepository _repository = ProductRepository.instance;

  void _ajouter(int index, int quantite) {
    setState(() {
      final produit = _repository.products[index];
      produit.stock = produit.stock + quantite;
      HistoryRepository.instance.addEntry(
        HistoryEntry(
          date: DateTime.now(),
          type: 'entree',
          description:
              'Entrée +$quantite ${produit.unite} sur ${produit.nom}',
        ),
      );
    });
  }

  void _retirer(int index, int quantite) {
    setState(() {
      final produit = _repository.products[index];
      final nouveau = produit.stock - quantite;
      produit.stock = nouveau < 0 ? 0 : nouveau;
      HistoryRepository.instance.addEntry(
        HistoryEntry(
          date: DateTime.now(),
          type: 'sortie',
          description:
              'Sortie -$quantite ${produit.unite} sur ${produit.nom}',
        ),
      );
    });
  }

  Future<void> _ajouterMateriau(BuildContext context) async {
    final nomController = TextEditingController();
    final stockController = TextEditingController(text: '0');
    final seuilController = TextEditingController(text: '10');

    // Liste des unités possibles pour les matériaux
    const List<String> unitesDisponibles = ['barres', 'sacs', 'm³', 'kg'];
    String uniteSelectionnee = unitesDisponibles.first;

    final resultat = await showDialog<Product>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ajouter un matériau'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomController,
                  decoration: const InputDecoration(
                    labelText: 'Nom du matériau',
                    hintText: 'Exemple : Fer',
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: uniteSelectionnee,
                  decoration: const InputDecoration(
                    labelText: 'Unité',
                  ),
                  items: unitesDisponibles
                      .map(
                        (u) => DropdownMenuItem<String>(
                          value: u,
                          child: Text(u),
                        ),
                      )
                      .toList(),
                  onChanged: (valeur) {
                    if (valeur != null) {
                      uniteSelectionnee = valeur;
                    }
                  },
                ),
                TextField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Stock initial',
                    hintText: 'Exemple : 0',
                  ),
                ),
                TextField(
                  controller: seuilController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Seuil de stock bas',
                    hintText: 'Exemple : 10',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                final nom = nomController.text.trim();
                final stock = int.tryParse(stockController.text.trim()) ?? 0;
                final seuil = int.tryParse(seuilController.text.trim()) ?? 10;

                if (nom.isEmpty || seuil <= 0) {
                  Navigator.of(context).pop();
                  return;
                }

                Navigator.of(context).pop(
                  Product(
                    id: DateTime.now()
                        .millisecondsSinceEpoch
                        .toString(), // id simple pour l'instant
                    nom: nom,
                    unite: uniteSelectionnee,
                    stock: stock < 0 ? 0 : stock,
                    seuil: seuil,
                    prix: 0,
                  ),
                );
              },
              child: const Text('Ajouter'),
            ),
          ],
        );
      },
    );

    if (resultat != null) {
      setState(() {
        _repository.products.add(resultat);
        HistoryRepository.instance.addEntry(
          HistoryEntry(
            date: DateTime.now(),
            type: 'entree',
            description:
                'Nouveau matériau ajouté : ${resultat.nom} (stock initial ${resultat.stock} ${resultat.unite})',
          ),
        );
      });
    }
  }

  Future<void> _modifierMateriau({
    required BuildContext context,
    required int index,
  }) async {
    final materiau = _repository.products[index];

    final nomController = TextEditingController(text: materiau.nom);
    final stockController = TextEditingController(
      text: materiau.stock.toString(),
    );
    final seuilController = TextEditingController(
      text: materiau.seuil.toString(),
    );

    // Même liste d'unités que pour l'ajout
    const List<String> unitesDisponibles = ['barres', 'sacs', 'm³', 'kg'];
    String uniteSelectionnee =
        unitesDisponibles.contains(materiau.unite)
            ? materiau.unite
            : unitesDisponibles.first;

    final resultat = await showDialog<Product>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Modifier le matériau'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomController,
                  decoration: const InputDecoration(
                    labelText: 'Nom du matériau',
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: uniteSelectionnee,
                  decoration: const InputDecoration(
                    labelText: 'Unité',
                  ),
                  items: unitesDisponibles
                      .map(
                        (u) => DropdownMenuItem<String>(
                          value: u,
                          child: Text(u),
                        ),
                      )
                      .toList(),
                  onChanged: (valeur) {
                    if (valeur != null) {
                      uniteSelectionnee = valeur;
                    }
                  },
                ),
                TextField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Stock actuel',
                  ),
                ),
                TextField(
                  controller: seuilController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Seuil de stock bas',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                final nom = nomController.text.trim();
                final stock = int.tryParse(stockController.text.trim()) ?? 0;
                final seuil = int.tryParse(seuilController.text.trim()) ?? 10;

                if (nom.isEmpty || seuil <= 0) {
                  Navigator.of(context).pop();
                  return;
                }

                Navigator.of(context).pop(
                  Product(
                    id: materiau.id,
                    nom: nom,
                    unite: uniteSelectionnee,
                    stock: stock < 0 ? 0 : stock,
                    seuil: seuil,
                    prix: materiau.prix,
                    imageUrl: materiau.imageUrl,
                  ),
                );
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );

    if (resultat != null) {
      setState(() {
        _repository.products[index] = resultat;
      });
    }
  }

  Future<void> _supprimerMateriau({
    required BuildContext context,
    required int index,
  }) async {
    final materiau = _repository.products[index];
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Supprimer le matériau'),
          content: Text(
            "Voulez-vous vraiment supprimer '${materiau.nom}' ?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirmer == true) {
      setState(() {
        _repository.products.removeAt(index);
      });
    }
  }

  Future<void> _modifierSeuil({
    required BuildContext context,
    required int index,
  }) async {
    final actuel = _repository.products[index].seuil;
    final controller = TextEditingController(text: actuel.toString());

    final nouveauSeuil = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Modifier le seuil de stock bas'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Seuil',
              hintText: 'Exemple : 10',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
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

    if (nouveauSeuil != null) {
      setState(() {
        _repository.products[index].seuil = nouveauSeuil;
      });
    }
  }

  Future<void> _demanderQuantite({
    required BuildContext context,
    required bool estEntree,
    required int index,
  }) async {
    final controller = TextEditingController(text: '1');

    final resultat = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(estEntree ? 'Entrée en stock' : 'Sortie de stock'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Quantité',
              hintText: 'Entrez une quantité entière',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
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

    if (resultat != null) {
      if (estEntree) {
        _ajouter(index, resultat);
      } else {
        _retirer(index, resultat);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon stock'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16.0),
        itemCount: _repository.products.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final produit = _repository.products[index];
          final int stock = produit.stock;
          final int seuilStockBas = produit.seuil;
          final bool estStockBas = stock < seuilStockBas;
          return Card(
            child: Padding
              (
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    produit.nom,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Stock actuel : $stock ${produit.unite}',
                    style: TextStyle(
                      color: estStockBas ? Colors.red : Colors.black,
                      fontWeight:
                          estStockBas ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  Text(
                    'Seuil : $seuilStockBas ${produit.unite}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  if (estStockBas)
                    const Text(
                      'Stock bas, pensez à réapprovisionner',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => _modifierMateriau(
                              context: context,
                              index: index,
                            ),
                            icon: const Icon(Icons.edit),
                            tooltip: 'Modifier',
                          ),
                          IconButton(
                            onPressed: () => _supprimerMateriau(
                              context: context,
                              index: index,
                            ),
                            icon: const Icon(Icons.delete),
                            tooltip: 'Supprimer',
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () => _demanderQuantite(
                              context: context,
                              estEntree: false,
                              index: index,
                            ),
                            icon: const Icon(Icons.remove),
                            label: const Text('Sortie'),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: () => _demanderQuantite(
                              context: context,
                              estEntree: true,
                              index: index,
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('Entrée'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _ajouterMateriau(context),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un matériau'),
      ),
    );
  }
}
