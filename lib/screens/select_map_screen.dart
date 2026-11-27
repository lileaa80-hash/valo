import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../theme.dart';
import 'map_detail_screen.dart';

class SelectMapScreen extends StatefulWidget {
  const SelectMapScreen({super.key});

  @override
  State<SelectMapScreen> createState() => _SelectMapScreenState();
}

class _SelectMapScreenState extends State<SelectMapScreen> {
  late Future<List<GameMap>> _future = ApiService.getMaps();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.white54),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '// LINEUPS',
                      style: TextStyle(
                        color: kRed,
                        fontSize: 10,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      'SELECT_MAP',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const TabBar(
            indicatorColor: kRed,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white38,
            labelStyle: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
            tabs: [Tab(text: 'ACTIVE MAPS'), Tab(text: 'OTHER MAPS')],
          ),
          Expanded(
            child: FutureBuilder<List<GameMap>>(
              future: _future,
              builder: (context, s) {
                if (s.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(color: kRed),
                  );
                }
                if (s.hasError) {
                  return Center(
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          _future = ApiService.getMaps();
                        });
                      },
                      child: const Text('Gagal memuat. Ketuk untuk coba lagi'),
                    ),
                  );
                }
                final all = s.data!;
                return TabBarView(
                  children: [
                    _list(all, all.where((m) => m.isActive).toList()),
                    _list(all, all.where((m) => !m.isActive).toList()),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(List<GameMap> all, List<GameMap> maps) {
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: maps.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, i) => _MapCard(map: maps[i], all: all),
    );
  }
}

class _MapCard extends StatelessWidget {
  final GameMap map;
  final List<GameMap> all;
  const _MapCard({required this.map, required this.all});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MapDetailScreen(mapId: map.id, maps: all),
          ),
        );
      },
      child: Container(
        height: 88,
        decoration: BoxDecoration(border: Border.all(color: Colors.white12)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: map.imageUrl,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) => Container(color: kCard),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black87, Colors.transparent],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          map.name.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 4,
                          ),
                        ),
                        Text(
                          '${map.lineupsCount} LINEUPS',
                          style: const TextStyle(
                            color: kRed,
                            fontSize: 10,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white54),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}