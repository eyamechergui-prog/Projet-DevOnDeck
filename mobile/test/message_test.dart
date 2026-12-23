import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/models/message.dart';
import 'package:mobile/providers/message_provider.dart';
import 'package:mobile/services/message_service.dart';

Map<String, dynamic> _message({int id = 1, bool read = false}) => {
  'id': id,
  'senderId': 10,
  'senderName': 'DevOnDeck Tech',
  'recipientId': 4,
  'recipientName': 'Oussema Rouahi',
  'content': 'Bonjour, votre profil nous intéresse.',
  'sentAt': '2026-12-19T14:05:00',
  'read': read,
};

http.Response _json(Object body, int status) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  test('Message.fromJson lit les champs et formate la date', () {
    final message = Message.fromJson(_message());
    expect(message.senderName, 'DevOnDeck Tech');
    expect(message.read, isFalse);
    expect(message.formattedDate, '19/12/2026 14:05');
  });

  test('send : POST /api/organisation/messages avec le token', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return _json(_message(), 201);
    });
    final provider = MessageProvider(
      MessageService(client: client, tokenOverride: 'org-jwt'),
    );

    final error = await provider.send(recipientId: 4, content: '  Bonjour  ');

    expect(error, isNull);
    expect(captured.url.path, '/api/organisation/messages');
    expect(captured.headers['Authorization'], 'Bearer org-jwt');
    expect(jsonDecode(captured.body), {'recipientId': 4, 'content': 'Bonjour'});
  });

  test('send : message vide refusé sans appel réseau', () async {
    var called = false;
    final client = MockClient((_) async {
      called = true;
      return _json(_message(), 201);
    });
    final provider = MessageProvider(
      MessageService(client: client, tokenOverride: 'org-jwt'),
    );

    final error = await provider.send(recipientId: 4, content: '   ');

    expect(error, 'Le message ne peut pas être vide.');
    expect(called, isFalse);
  });

  test('send : remonte le message d\'erreur du serveur', () async {
    final client = MockClient(
      (_) async => _json({'message': 'Développeur introuvable'}, 404),
    );
    final provider = MessageProvider(
      MessageService(client: client, tokenOverride: 'org-jwt'),
    );

    expect(
      await provider.send(recipientId: 99, content: 'Bonjour'),
      'Développeur introuvable',
    );
  });

  test('inbox + markAsRead : met à jour la liste et le badge', () async {
    final client = MockClient((request) async {
      if (request.method == 'PUT') {
        expect(request.url.path, '/api/developpeur/messages/1/read');
        return _json(_message(read: true), 200);
      }
      expect(request.url.path, '/api/developpeur/messages');
      return _json([_message(), _message(id: 2)], 200);
    });
    final provider = MessageProvider(
      MessageService(client: client, tokenOverride: 'dev-jwt'),
    );

    await provider.loadInbox();
    expect(provider.messages, hasLength(2));

    expect(await provider.markAsRead(1), isNull);
    expect(provider.messages.first.read, isTrue);
    expect(provider.unreadCount, 1);
  });

  test('loadInbox : erreur 403 affichée', () async {
    final client = MockClient(
      (_) async => _json({'message': 'Accès réservé aux développeurs'}, 403),
    );
    final provider = MessageProvider(
      MessageService(client: client, tokenOverride: 'org-jwt'),
    );

    await provider.loadInbox();

    expect(provider.messages, isEmpty);
    expect(provider.errorMessage, 'Accès réservé aux développeurs');
  });
}
