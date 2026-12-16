import 'package:flutter/material.dart';

enum ReviewStatus { inReview, rejected, verified }

class Game {
  const Game({
    required this.id,
    required this.title,
    required this.developer,
    required this.genre,
    required this.description,
    required this.platform,
    required this.version,
    required this.size,
    required this.status,
    required this.color,
    required this.icon,
  });

  final String id;
  final String title;
  final String developer;
  final String genre;
  final String description;
  final String platform;
  final String version;
  final String size;
  final ReviewStatus status;
  final Color color;
  final IconData icon;

  String get statusLabel => switch (status) {
        ReviewStatus.inReview => 'EN REVISIÓN',
        ReviewStatus.rejected => 'NO APROBADA',
        ReviewStatus.verified => 'VERIFICADA',
      };
}

const demoGames = <Game>[
  Game(
    id: 'neon-drift',
    title: 'Neon Drift',
    developer: 'Foxplay Demo Studio',
    genre: 'Carreras',
    description:
        'Recorre una ciudad nocturna de neón en este concepto de carreras '
        'creado para mostrar el catálogo de FOXPLAY.',
    platform: 'Android · PC',
    version: '0.1.0 demo',
    size: '—',
    status: ReviewStatus.inReview,
    color: Color(0xFF573184),
    icon: Icons.directions_car_rounded,
  ),
  Game(
    id: 'ember-ruins',
    title: 'Ruinas de Ember',
    developer: 'Foxplay Demo Studio',
    genre: 'Aventura',
    description:
        'Explora unas ruinas antiguas en esta ficha de muestra. El título '
        'no incluye archivos instalables.',
    platform: 'Android',
    version: '0.1.0 demo',
    size: '—',
    status: ReviewStatus.inReview,
    color: Color(0xFF984A2E),
    icon: Icons.local_fire_department_rounded,
  ),
  Game(
    id: 'astro-garden',
    title: 'Astro Garden',
    developer: 'Foxplay Demo Studio',
    genre: 'Casual',
    description:
        'Una experiencia tranquila de jardinería espacial, presentada como '
        'contenido demostrativo.',
    platform: 'Android · PC',
    version: '0.1.0 demo',
    size: '—',
    status: ReviewStatus.inReview,
    color: Color(0xFF236A64),
    icon: Icons.park_rounded,
  ),
  Game(
    id: 'boreal-tactics',
    title: 'Táctica Boreal',
    developer: 'Foxplay Demo Studio',
    genre: 'Estrategia',
    description:
        'Planifica cada movimiento en una ficha conceptual de estrategia. '
        'No es una publicación descargable.',
    platform: 'PC',
    version: '0.1.0 demo',
    size: '—',
    status: ReviewStatus.inReview,
    color: Color(0xFF315579),
    icon: Icons.hub_rounded,
  ),
  Game(
    id: 'pixel-forge',
    title: 'Pixel Forge',
    developer: 'Foxplay Demo Studio',
    genre: 'Acción',
    description:
        'Una aventura de acción retro de demostración para explorar el '
        'diseño de las fichas de juego.',
    platform: 'Android · PC',
    version: '0.1.0 demo',
    size: '—',
    status: ReviewStatus.inReview,
    color: Color(0xFF8A3E50),
    icon: Icons.sports_esports_rounded,
  ),
  Game(
    id: 'quiet-orbit',
    title: 'Quiet Orbit',
    developer: 'Foxplay Demo Studio',
    genre: 'Puzzle',
    description:
        'Resuelve desafíos orbitales en esta ficha ilustrativa. El juego y '
        'sus archivos aún no están publicados.',
    platform: 'Android',
    version: '0.1.0 demo',
    size: '—',
    status: ReviewStatus.inReview,
    color: Color(0xFF44617E),
    icon: Icons.public_rounded,
  ),
];
