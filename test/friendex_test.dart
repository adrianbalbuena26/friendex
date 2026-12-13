import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:friendex/data/repositories/friendex_repository.dart';
import 'package:friendex/data/services/ics_service.dart';
import 'package:friendex/data/services/local_db_service.dart';
import 'package:friendex/data/services/pixelator_service.dart';
import 'package:friendex/data/services/zip_backup_service.dart';
import 'package:friendex/domain/models/moment.dart';
import 'package:friendex/domain/models/person.dart';
import 'package:friendex/ui/core/state/friendex_store.dart';

void main() {
  group('Friendex Core Logic', () {
    test('calculates in-person meetup count and consecutive-day streak accurately', () {
      final repo = FriendexRepository(db: LocalDbService());
      final today = DateTime(2026, 12, 14, 15, 0);
      final moments = [
        Moment(id: '1', personIds: const ['p1'], timestamp: today, isInPerson: true),
        Moment(
          id: '2',
          personIds: const ['p1'],
          timestamp: today.subtract(const Duration(days: 1)),
          isInPerson: true,
        ),
        Moment(
          id: '3',
          personIds: const ['p1'],
          timestamp: today.subtract(const Duration(days: 2)),
          isInPerson: true,
        ),
        // Note-only should NOT count as an in-person meetup or streak
        Moment(
          id: '4',
          personIds: const ['p1'],
          timestamp: today.subtract(const Duration(days: 3)),
          isInPerson: false,
        ),
      ];

      expect(repo.meetupCountFor('p1', moments), 3);
      expect(repo.currentStreakFor('p1', moments, today), 3);
    });

    test('pixelates a photo completely on-device into crisp PNG bytes', () {
      final svc = PixelatorService();
      final src = img.Image(width: 64, height: 64);
      img.fill(src, color: img.ColorRgb8(210, 80, 60));
      final rawPng = Uint8List.fromList(img.encodePng(src));

      final pixelated = svc.pixelatePhoto(rawPng, gridSize: 16, outputSize: 128);
      expect(pixelated, isNotNull);
      final decoded = img.decodePng(pixelated!);
      expect(decoded, isNotNull);
      expect(decoded!.width, 128);
      expect(decoded.height, 128);
    });

    test('generates RFC 5545 .ics calendar events for birthdays and follow-ups', () {
      final ics = IcsService();
      final person = Person(
        id: 'p1',
        dexNumber: 1,
        name: 'Maya Lin',
        birthday: DateTime(2000, 10, 14),
        favoriteCake: 'Matcha Mille Crepe',
        createdAt: DateTime(2026, 1, 1),
      );
      final bdayIcs = ics.buildBirthdayEvent(person);
      expect(bdayIcs, contains('BEGIN:VCALENDAR'));
      expect(bdayIcs, contains('RRULE:FREQ=YEARLY'));
      expect(bdayIcs, contains("Maya Lin's Birthday"));
      expect(bdayIcs, contains('Matcha Mille Crepe'));

      final fu = FollowUpReminder(
        id: 'f1',
        personId: 'p1',
        title: 'Ask about demo day',
        dueDate: DateTime(2026, 12, 15),
      );
      final fuIcs = ics.buildFollowUpEvent(fu, person);
      expect(fuIcs, contains('Ask about demo day (Maya Lin)'));
    });

    test('round-trips local ZIP backup with people, moments, and binary media', () {
      final zip = ZipBackupService();
      final person = Person(
        id: 'p1',
        dexNumber: 1,
        name: 'Maya Lin',
        createdAt: DateTime(2026, 12, 1),
      );
      final moment = Moment(
        id: 'm1',
        personIds: const ['p1'],
        timestamp: DateTime(2026, 12, 13),
        note: 'Iced matcha',
        photoIds: const ['photo_1.jpg'],
      );
      final mediaBytes = Uint8List.fromList([1, 2, 3, 4, 5]);

      final encoded = zip.encodeZip(
        FriendexBackupBundle(
          people: [person],
          moments: [moment],
          followUps: const [],
          media: {'photo_1.jpg': mediaBytes},
        ),
      );
      final decoded = zip.decodeZip(encoded);

      expect(decoded.people.length, 1);
      expect(decoded.people.first.name, 'Maya Lin');
      expect(decoded.moments.first.note, 'Iced matcha');
      expect(decoded.media['photo_1.jpg'], equals(mediaBytes));
    });

    test('starts 100% empty and auto-creates stub Pokédex entry when saving a moment', () async {
      final store = FriendexStore(
        repository: FriendexRepository(db: LocalDbService()),
      );
      await store.initialize();
      expect(store.people, isEmpty);
      expect(store.moments, isEmpty);
      expect(store.followUps, isEmpty);

      await store.saveMoment(
        existingPersonIds: const [],
        newStubNames: const ['Tara Reyes'],
        isInPerson: true,
        note: 'Met at Kissa Coffee',
        location: 'Kissa Coffee',
        attachedPhotoBytes: const [],
      );

      expect(store.people.length, 1);
      final tara = store.people.firstWhere((p) => p.name == 'Tara Reyes');
      expect(tara.dexNumber, 1);
      expect(tara.isStub, isTrue);
      expect(store.meetupCount(tara.id), 1);
      expect(store.currentStreak(tara.id), 1);
    });
  });
}
