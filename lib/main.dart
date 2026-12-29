import 'package:flutter/material.dart';

import 'data/collision_loader.dart';
import 'models/collision.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Resonance',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const DataCheckPage(),
    );
  }
}

// Temporary screen to check that the data loads correctly.
class DataCheckPage extends StatefulWidget {
  const DataCheckPage({super.key});

  @override
  State<DataCheckPage> createState() => _DataCheckPageState();
}

class _DataCheckPageState extends State<DataCheckPage> {
  late final Future<List<Collision>> _collisions;

  @override
  void initState() {
    super.initState();
    // Stored here so the file is not read again on every rebuild.
    _collisions = loadCollisions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data check')),
      body: FutureBuilder<List<Collision>>(
        future: _collisions,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return _buildResults(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildResults(List<Collision> collisions) {
    final opposite = collisions.where((c) => c.isOppositeCharge).length;
    final firstOnes = collisions.take(20).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Collisions loaded: ${collisions.length}\n'
            'Opposite charge: $opposite',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            itemCount: firstOnes.length,
            itemBuilder: (context, index) {
              final c = firstOnes[index];
              return ListTile(
                dense: true,
                leading: Text('${index + 1}'),
                title: Text('Run ${c.run}, event ${c.event}'),
                subtitle: Text(
                  'M file: ${c.mass.toStringAsFixed(4)} GeV   '
                  'M calc: ${c.calculatedMass.toStringAsFixed(4)} GeV',
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
