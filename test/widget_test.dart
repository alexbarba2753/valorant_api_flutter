import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:valorant_api_flutter/models/valorant_models.dart';
import 'package:valorant_api_flutter/screens/valorant_list_screen.dart';
import 'package:valorant_api_flutter/services/favorites_service.dart';
import 'package:valorant_api_flutter/services/valorant_service.dart';
import 'package:valorant_api_flutter/theme/valorant_theme.dart';

void main() {
  group('Modelos de Valorant', () {
    test('Agent.fromJson parsea rol y habilidades correctamente', () {
      final agent = Agent.fromJson({
        'uuid': 'agent-1',
        'displayName': 'Jett',
        'description': 'Representando a Corea del Sur...',
        'developerName': 'Wushu',
        'isPlayableCharacter': true,
        'role': {
          'uuid': 'role-1',
          'displayName': 'Duelista',
          'description': 'Los duelistas son asesinos autosuficientes.',
        },
        'abilities': [
          {
            'slot': 'Ability1',
            'displayName': 'Corriente Ascendente',
            'description': 'Impulsa a Jett hacia arriba.',
          },
        ],
      });

      expect(agent.uuid, 'agent-1');
      expect(agent.displayName, 'Jett');
      expect(agent.role?.displayName, 'Duelista');
      expect(agent.abilities.length, 1);
      expect(agent.abilities.first.displayName, 'Corriente Ascendente');
    });

    test('FavoriteItem serializa y deserializa JSON correctamente', () {
      const original = FavoriteItem(
        uuid: 'map-1',
        category: 'maps',
        displayName: 'Ascent',
        subtitle: 'A/B Sites',
        imageUrl: 'https://example.com/ascent.png',
        extraInfo: 'Mapa táctico en Italia.',
      );

      final restored = FavoriteItem.fromJson(original.toJson());
      expect(restored.uuid, original.uuid);
      expect(restored.category, original.category);
      expect(restored.displayName, original.displayName);
      expect(restored.subtitle, original.subtitle);
      expect(restored.imageUrl, original.imageUrl);
      expect(restored.extraInfo, original.extraInfo);
    });
  });

  group('FavoritesService', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await FavoritesService.instance.refreshCache();
    });

    test('agrega, verifica y elimina favoritos de forma persistente', () async {
      const item = FavoriteItem(
        uuid: 'agent-jett',
        category: 'agents',
        displayName: 'Jett',
        subtitle: 'Duelista',
      );

      expect(FavoritesService.instance.isFavorite(item.uuid), isFalse);

      final added = await FavoritesService.instance.toggleFavorite(item);
      expect(added, isTrue);
      expect(FavoritesService.instance.isFavorite(item.uuid), isTrue);

      final list = await FavoritesService.instance.getFavorites();
      expect(list.length, 1);
      expect(list.first.displayName, 'Jett');

      final removed = await FavoritesService.instance.toggleFavorite(item);
      expect(removed, isFalse);
      expect(FavoritesService.instance.isFavorite(item.uuid), isFalse);
    });
  });

  group('ValorantListScreen UI y flujo principal', () {
    late ValorantService mockService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await FavoritesService.instance.refreshCache();

      final mockClient = MockClient((http.Request request) async {
        expect(request.url.queryParameters['language'], 'es-MX');

        if (request.url.path.endsWith('/agents')) {
          return http.Response(
            jsonEncode({
              'status': 200,
              'data': [
                {
                  'uuid': 'agent-jett',
                  'displayName': 'Jett',
                  'description': 'Agente ágil de Corea del Sur.',
                  'developerName': 'Wushu',
                  'isPlayableCharacter': true,
                  'role': {
                    'uuid': 'r1',
                    'displayName': 'Duelista',
                    'description': 'Rol ofensivo.',
                  },
                  'abilities': [
                    {
                      'slot': 'Ability1',
                      'displayName': 'Corriente Ascendente',
                      'description': 'Salta alto.',
                    },
                  ],
                },
                {
                  'uuid': 'agent-sage',
                  'displayName': 'Sage',
                  'description': 'El bastión de China.',
                  'developerName': 'Thorne',
                  'isPlayableCharacter': true,
                  'role': {
                    'uuid': 'r2',
                    'displayName': 'Centinela',
                    'description': 'Rol defensivo.',
                  },
                  'abilities': [],
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path.endsWith('/agents/agent-jett')) {
          return http.Response(
            jsonEncode({
              'status': 200,
              'data': {
                'uuid': 'agent-jett',
                'displayName': 'Jett',
                'description': 'Agente ágil de Corea del Sur.',
                'developerName': 'Wushu',
                'isPlayableCharacter': true,
                'role': {
                  'uuid': 'r1',
                  'displayName': 'Duelista',
                  'description': 'Rol ofensivo.',
                },
                'abilities': [
                  {
                    'slot': 'Ability1',
                    'displayName': 'Corriente Ascendente',
                    'description': 'Salta alto.',
                  },
                ],
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        return http.Response(jsonEncode({'status': 200, 'data': []}), 200);
      });

      mockService = ValorantService(client: mockClient);
    });

    testWidgets('carga agentes, filtra por chip y navega al detalle',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ValorantTheme.darkTheme,
          home: ValorantListScreen(valorantService: mockService),
        ),
      );

      await tester.pumpAndSettle();

      // Verifica encabezado, categorías y primer agente cargado
      expect(find.text('Valorant Explorer'), findsOneWidget);
      expect(find.text('Agentes'), findsOneWidget);
      expect(find.text('Mapas'), findsOneWidget);
      expect(find.text('Skins'), findsOneWidget);
      expect(find.text('Favoritos'), findsOneWidget);
      expect(find.text('Jett'), findsOneWidget);

      // Filtra usando el chip de rol "Centinela" para mostrar solo a Sage
      await tester.tap(find.widgetWithText(ChoiceChip, 'Centinela'));
      await tester.pumpAndSettle();
      expect(find.text('Sage'), findsOneWidget);
      expect(find.text('Jett'), findsNothing);

      // Restablece a "Todos" y abre el detalle de Jett
      await tester.tap(find.widgetWithText(ChoiceChip, 'Todos'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Jett'));
      await tester.pumpAndSettle();

      expect(find.text('Biografía del Agente'), findsOneWidget);
      expect(find.text('HABILIDADES ESPECIALES'), findsOneWidget);
      expect(find.text('Corriente Ascendente'), findsOneWidget);
    });
  });
}
