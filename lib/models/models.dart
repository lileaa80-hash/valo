class AppUser {
  final int id;
  final String name, email;
  final String? createdAt;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'],
        name: j['name'],
        email: j['email'],
        createdAt: j['created_at'],
      );
}

class Agent {
  final int id;
  final String name;
  final String? iconUrl;

  Agent({required this.id, required this.name, this.iconUrl});

  factory Agent.fromJson(Map<String, dynamic> j) => Agent(
        id: j['id'],
        name: j['name'],
        iconUrl: j['icon_url'],
      );
}

class GameMap {
  final int id;
  final String name, imageUrl;
  final String? minimapUrl;
  final bool isActive;
  final int lineupsCount;
  final List<Lineup> lineups;

  GameMap({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.minimapUrl,
    required this.isActive,
    this.lineupsCount = 0,
    this.lineups = const [],
  });

  factory GameMap.fromJson(Map<String, dynamic> j) => GameMap(
        id: j['id'],
        name: j['name'],
        imageUrl: j['image_url'],
        minimapUrl: j['minimap_url'],
        isActive: j['is_active'] == true || j['is_active'] == 1,
        lineupsCount: j['lineups_count'] ?? 0,
        lineups: (j['lineups'] as List? ?? [])
            .map((e) => Lineup.fromJson(e))
            .toList(),
      );
}

class Lineup {
  final int id;
  final String title, agentName;
  final String? description, agentIcon, site;
  final double startX, startY, endX, endY;

  Lineup({
    required this.id,
    required this.title,
    required this.agentName,
    this.description,
    this.agentIcon,
    this.site,
    required this.startX,
    required this.startY,
    required this.endX,
    required this.endY,
  });

  factory Lineup.fromJson(Map<String, dynamic> j) => Lineup(
        id: j['id'],
        title: j['title'],
        agentName: j['agent']?['name'] ?? '-',
        agentIcon: j['agent']?['icon_url'],
        description: j['description'],
        site: j['site'],
        startX: (j['start_x'] as num).toDouble(),
        startY: (j['start_y'] as num).toDouble(),
        endX: (j['end_x'] as num).toDouble(),
        endY: (j['end_y'] as num).toDouble(),
      );
}