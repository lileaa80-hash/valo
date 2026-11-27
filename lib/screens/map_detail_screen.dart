import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../theme.dart';

class MapDetailScreen extends StatefulWidget {
  final int mapId;
  final List<GameMap> maps;
  const MapDetailScreen({super.key, required this.mapId, required this.maps});

  @override
  State<MapDetailScreen> createState() => _MapDetailScreenState();
}

class _MapDetailScreenState extends State<MapDetailScreen> {
  late int _mapId = widget.mapId;
  late Future<GameMap> _future = ApiService.getMap(_mapId);
  String _agent = 'ALL';
  Lineup? _sel;

  void _switchMap(int id) {
    setState(() {
      _mapId = id;
      _agent = 'ALL';
      _sel = null;
      _future = ApiService.getMap(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Row(
          children: [
            Icon(Icons.map_outlined, color: kRed, size: 18),
            SizedBox(width: 8),
            Text(
              'MAP',
              style: TextStyle(
                fontSize: 16,
                letterSpacing: 2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _mapTabs(),
          Expanded(
            child: FutureBuilder<GameMap>(
              future: _future,
              builder: (context, s) {
                if (s.hasError) {
                  return const Center(child: Text('Gagal memuat data'));
                }
                if (!s.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: kRed),
                  );
                }
                return _content(s.data!);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapTabs() {
    return SizedBox(
      height: 62,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: widget.maps.length,
        itemBuilder: (context, i) {
          final m = widget.maps[i];
          final on = m.id == _mapId;
          return GestureDetector(
            onTap: () => _switchMap(m.id),
            child: Container(
              width: 64,
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: on ? kRed : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: CachedNetworkImage(
                      imageUrl: m.minimapUrl ?? m.imageUrl,
                      fit: BoxFit.contain,
                      color: on ? null : Colors.black54,
                      colorBlendMode: BlendMode.darken,
                    ),
                  ),
                  Text(
                    m.name.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 1,
                      color: on ? kRed : Colors.white54,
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

  Widget _content(GameMap map) {
    final agents = <String>{
      'ALL',
      ...map.lineups.map((l) => l.agentName.toUpperCase()),
    };
    final list = map.lineups
        .where((l) => _agent == 'ALL' || l.agentName.toUpperCase() == _agent)
        .toList();
    final sites = map.lineups.map((l) => l.site).whereType<String>().toSet();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0B131B),
              border: Border.all(color: Colors.white12),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: map.minimapUrl ?? map.imageUrl,
                  fit: BoxFit.contain,
                  errorWidget: (context, url, error) => const SizedBox(),
                ),
                if (_sel != null)
                  CustomPaint(painter: LineupPainter(_sel!)),
              ],
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          color: kCard,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _info('MAPPING', '${list.length}/${map.lineups.length}'),
              _info('AGENTS', '${agents.length - 1}'),
              _info('SITE', '${sites.length}'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: agents.map((a) {
              final on = _agent == a;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _agent = a;
                    _sel = null;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? kRed : Colors.transparent,
                    border: Border.all(color: on ? kRed : Colors.white24),
                  ),
                  child: Text(
                    a,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: on ? Colors.black : Colors.white70,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text(
                'Belum ada lineup',
                style: TextStyle(color: Colors.white38),
              ),
            ),
          ),
        ...list.map(_lineupTile),
      ],
    );
  }

  Widget _info(String k, String v) {
    return Row(
      children: [
        Text(
          '$k: ',
          style: const TextStyle(
            fontSize: 10,
            color: Colors.white38,
            letterSpacing: 1.5,
          ),
        ),
        Text(
          v,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _lineupTile(Lineup l) {
    final sel = _sel?.id == l.id;
    final agent = l.agentName.toUpperCase();
    final desc = l.description;
    final subtitle = desc != null ? '$agent • ${desc.toUpperCase()}' : agent;

    final sx = (l.startX * 100).toStringAsFixed(0);
    final sy = (l.startY * 100).toStringAsFixed(0);
    final ex = (l.endX * 100).toStringAsFixed(0);
    final ey = (l.endY * 100).toStringAsFixed(0);

    return GestureDetector(
      onTap: () {
        setState(() {
          _sel = sel ? null : l;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kCard,
          border: Border.all(color: sel ? kRed : Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (l.agentIcon != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: CachedNetworkImage(
                      imageUrl: l.agentIcon!,
                      width: 32,
                      height: 32,
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.title.toUpperCase(),
                        style: const TextStyle(
                          color: kRed,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white54,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(sel ? Icons.remove : Icons.add, color: kRed),
              ],
            ),
            if (sel) ...[
              const SizedBox(height: 10),
              Text(
                'START  $sx, $sy   →   TARGET  $ex, $ey',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class LineupPainter extends CustomPainter {
  final Lineup l;
  LineupPainter(this.l);

  @override
  void paint(Canvas canvas, Size size) {
    final a = Offset(l.startX * size.width, l.startY * size.height);
    final b = Offset(l.endX * size.width, l.endY * size.height);
    final p = Paint()
      ..color = kRed
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final total = (b - a).distance;
    if (total > 0) {
      final dir = (b - a) / total;
      for (double d = 0; d < total; d += 12) {
        final e = math.min(d + 6, total);
        canvas.drawLine(a + dir * d, a + dir * e, p);
      }
    }

    canvas.drawCircle(a, 7, p);
    canvas.drawCircle(a, 2.5, Paint()..color = kRed);
    canvas.drawCircle(b, 10, p);
    canvas.drawLine(b + const Offset(-5, -5), b + const Offset(5, 5), p);
    canvas.drawLine(b + const Offset(-5, 5), b + const Offset(5, -5), p);
  }

  @override
  bool shouldRepaint(covariant LineupPainter old) => old.l.id != l.id;
}