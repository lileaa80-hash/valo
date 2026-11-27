import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../theme.dart';
import 'map_detail_screen.dart';

class _HomeData {
  final List<GameMap> maps;
  final List<Agent> agents;
  _HomeData(this.maps, this.agents);
}

class HomeScreen extends StatefulWidget {
  final void Function(int) onGoTo;
  const HomeScreen({super.key, required this.onGoTo});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeData> _future = _load();

  Future<_HomeData> _load() async {
    final maps = await ApiService.getMaps();
    final agents = await ApiService.getAgents();
    return _HomeData(maps, agents);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_HomeData>(
      future: _future,
      builder: (context, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: kRed));
        }
        if (s.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() => _future = _load()),
              child: const Text('Gagal memuat. Ketuk untuk coba lagi'),
            ),
          );
        }
        return _body(s.data!);
      },
    );
  }

  Widget _body(_HomeData d) {
    final name = (ApiService.user?.name ?? 'OPERATOR').toUpperCase();
    final totalLineups = d.maps.fold<int>(0, (sum, m) => sum + m.lineupsCount);
    final featured = d.maps.isEmpty
        ? null
        : d.maps.reduce((a, b) => a.lineupsCount >= b.lineupsCount ? a : b);

    return RefreshIndicator(
      color: kRed,
      onRefresh: () async {
        setState(() => _future = _load());
        await _future;
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('// WELCOME BACK',
              style: TextStyle(color: kRed, fontSize: 10, letterSpacing: 2)),
          const SizedBox(height: 4),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 3),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _stat('${d.maps.length}', 'MAPS'),
              const SizedBox(width: 8),
              _stat('$totalLineups', 'LINEUPS'),
              const SizedBox(width: 8),
              _stat('${d.agents.length}', 'AGENTS'),
            ],
          ),
          const SizedBox(height: 20),
          const Text('FEATURED MAP',
              style: TextStyle(
                  fontSize: 11, color: Colors.white38, letterSpacing: 2)),
          const SizedBox(height: 8),
          if (featured != null) _featuredCard(featured, d.maps),
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: () => widget.onGoTo(1),
              icon: const Icon(Icons.my_location, size: 18),
              label: const Text('BROWSE LINEUPS',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, letterSpacing: 2)),
              style: FilledButton.styleFrom(
                backgroundColor: kRed,
                foregroundColor: Colors.black,
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () => widget.onGoTo(2),
              icon: const Icon(Icons.gps_fixed, size: 18),
              label: const Text('VIEW ARSENAL',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, letterSpacing: 2)),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white24),
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: kCard,
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800, color: kRed)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 9, color: Colors.white54, letterSpacing: 2)),
          ],
        ),
      ),
    );
  }

  Widget _featuredCard(GameMap m, List<GameMap> all) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MapDetailScreen(mapId: m.id, maps: all),
          ),
        );
      },
      child: Container(
        height: 170,
        decoration: BoxDecoration(border: Border.all(color: Colors.white12)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: m.imageUrl,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) => Container(color: kCard),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black87],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(
              left: 14,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.name.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 4),
                  ),
                  Text(
                    '${m.lineupsCount} LINEUPS',
                    style: const TextStyle(
                        color: kRed, fontSize: 10, letterSpacing: 2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
} 