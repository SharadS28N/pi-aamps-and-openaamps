
import 'package:flutter_test/flutter_test.dart';
import 'package:open_aamps/models/account.dart';

void main() {
  group('Account Model Tests', () {
    test('creates account with default values', () {
      final account = Account(
        id: 'user-1',
        name: 'Alex',
        email: 'alex@example.com',
        avatarUrl: 'avatar.png',
      );

      expect(account.id, 'user-1');
      expect(account.name, 'Alex');
      expect(account.email, 'alex@example.com');
      expect(account.avatarUrl, 'avatar.png');

      expect(account.isPremium, true);
      expect(account.playlistsCount, 0);
      expect(account.likedSongsCount, 0);
      expect(account.subscriptionsCount, 0);
      expect(account.isCoupleProfile, false);
      expect(account.partnerName, '');
      expect(account.partnerAvatarUrl, '');
    });

    test('creates account with custom values', () {
      final account = Account(
        id: 'user-2',
        name: 'Sam',
        email: 'sam@example.com',
        avatarUrl: 'sam.png',
        isPremium: false,
        playlistsCount: 5,
        likedSongsCount: 20,
        subscriptionsCount: 10,
        isCoupleProfile: true,
        partnerName: 'Alex',
        partnerAvatarUrl: 'alex.png',
      );

      expect(account.isPremium, false);
      expect(account.playlistsCount, 5);
      expect(account.likedSongsCount, 20);
      expect(account.subscriptionsCount, 10);
      expect(account.isCoupleProfile, true);
      expect(account.partnerName, 'Alex');
      expect(account.partnerAvatarUrl, 'alex.png');
    });

    test('converts account to JSON correctly', () {
      final account = Account(
        id: 'user-1',
        name: 'Alex',
        email: 'alex@example.com',
        avatarUrl: 'avatar.png',
        isPremium: true,
        playlistsCount: 8,
        likedSongsCount: 30,
        subscriptionsCount: 12,
        isCoupleProfile: true,
        partnerName: 'Sam',
        partnerAvatarUrl: 'sam.png',
      );

      final json = account.toJson();

      expect(json['id'], 'user-1');
      expect(json['name'], 'Alex');
      expect(json['email'], 'alex@example.com');
      expect(json['avatar_url'], 'avatar.png');
      expect(json['is_premium'], true);
      expect(json['playlists_count'], 8);
      expect(json['liked_songs_count'], 30);
      expect(json['subscriptions_count'], 12);
      expect(json['is_couple_profile'], true);
      expect(json['partner_name'], 'Sam');
      expect(json['partner_avatar_url'], 'sam.png');
    });

    test('creates account from JSON correctly', () {
      final account = Account.fromJson({
        'id': 'user-3',
        'name': 'Jordan',
        'email': 'jordan@example.com',
        'avatar_url': 'jordan.png',
        'is_premium': false,
        'playlists_count': 4,
        'liked_songs_count': 15,
        'subscriptions_count': 7,
        'is_couple_profile': true,
        'partner_name': 'Taylor',
        'partner_avatar_url': 'taylor.png',
      });

      expect(account.id, 'user-3');
      expect(account.name, 'Jordan');
      expect(account.email, 'jordan@example.com');
      expect(account.avatarUrl, 'jordan.png');
      expect(account.isPremium, false);
      expect(account.playlistsCount, 4);
      expect(account.likedSongsCount, 15);
      expect(account.subscriptionsCount, 7);
      expect(account.isCoupleProfile, true);
      expect(account.partnerName, 'Taylor');
      expect(account.partnerAvatarUrl, 'taylor.png');
    });

    test('uses fallback values for missing JSON fields', () {
      final account = Account.fromJson({});

      expect(account.id, 'user_default');
      expect(account.name, 'OpenAamps User');
      expect(account.email, 'user@open-aamps.org');
      expect(account.avatarUrl, '');
      expect(account.isPremium, true);

      expect(account.playlistsCount, 12);
      expect(account.likedSongsCount, 148);
      expect(account.subscriptionsCount, 24);

      expect(account.isCoupleProfile, false);
      expect(account.partnerName, '');
      expect(account.partnerAvatarUrl, '');
    });

    test('supports JSON round-trip', () {
      final original = Account(
        id: 'user-4',
        name: 'Morgan',
        email: 'morgan@example.com',
        avatarUrl: 'morgan.png',
        isPremium: false,
        playlistsCount: 10,
        likedSongsCount: 50,
        subscriptionsCount: 20,
        isCoupleProfile: true,
        partnerName: 'Casey',
        partnerAvatarUrl: 'casey.png',
      );

      final restored = Account.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.email, original.email);
      expect(restored.avatarUrl, original.avatarUrl);
      expect(restored.isPremium, original.isPremium);
      expect(restored.playlistsCount, original.playlistsCount);
      expect(restored.likedSongsCount, original.likedSongsCount);
      expect(restored.subscriptionsCount, original.subscriptionsCount);
      expect(restored.isCoupleProfile, original.isCoupleProfile);
      expect(restored.partnerName, original.partnerName);
      expect(restored.partnerAvatarUrl, original.partnerAvatarUrl);
    });
  });
}

