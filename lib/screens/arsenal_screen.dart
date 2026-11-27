import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../theme.dart';

class ArsenalScreen extends StatefulWidget {
  const ArsenalScreen({super.key});

  @override
  State<ArsenalScreen> createState() => _ArsenalScreenState();
}

class _ArsenalScreenState extends State<ArsenalScreen> {
  late Future<List<Agent>> _future = ApiService.getAgents();
  String _q = '';

  void _showAgent(Agent a) {
    showModalBottomSheet(
      context: context,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (a.iconUrl != null)
              CachedNetworkImage(imageUrl: a.iconUrl!, width: 120, height: 120),
            const SizedBox(height: 12),
            Text(
              a.name.toUpperCase(),
              style: const TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 4),
            ),
            const SizedBox(height: 4),
            const Text('OPERATOR',
                style: TextStyle(color: kRed, fontSize: 10, letterSpacing: 3)),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('// ARSENAL',
                    style:
                        TextStyle(color: kRed, fontSize: 10, letterSpacing: 2)),
                Text('AGENTS',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3)),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: TextField(
            onChanged: (v) => setState(() => _q = v.toLowerCase()),
            decoration: const InputDecoration(
              hintText: 'Cari agent...',
              hintStyle: TextStyle(color: Colors.white38),
              prefixIcon: Icon(Icons.search, color: Colors.white54),
              filled: true,
              fillColor: kCard,
              isDense: true,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: Colors.white12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: kRed),
              ),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Agent>>(
            future: _future,
            builder: (context, s) {
              if (s.connectionState != ConnectionState.done) {
                return const Center(
                    child: CircularProgressIndicator(color: kRed));
              }
              if (s.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: () =>
                        setState(() => _future = ApiService.getAgents()),
                    child: const Text('Gagal memuat. Ketuk untuk coba lagi'),
                  ),
                );
              }
              final list = s.data!
                  .where((a) => a.name.toLowerCase().contains(_q))
                  .toList();
              if (list.isEmpty) {
                return const Center(
                  child: Text('Agent tidak ditemukan',
                      style: TextStyle(color: Colors.white38)),
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 130,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.85,
                ),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final a = list[i];
                  return GestureDetector(
                    onTap: () => _showAgent(a),
                    child: Container(
                      decoration: BoxDecoration(
                        color: kCard,
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: a.iconUrl != null
                                  ? CachedNetworkImage(
                                      imageUrl: a.iconUrl!,
                                      fit: BoxFit.contain,
                                      errorWidget: (context, url, error) =>
                                          const Icon(Icons.person,
                                              color: Colors.white24),
                                    )
                                  : const Icon(Icons.person,
                                      color: Colors.white24),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              a.name.toUpperCase(),
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}