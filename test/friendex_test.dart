import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:friendex/data/repositories/friendex_repository.dart';
import 'package:friendex/data/services/ics_service.dart';
import 'package:friendex/data/services/local_db_service.dart';
import 'package:friendex/data/services/pixelator_service.dart';
import 'package:friendex/data/services/zip_backup_service.dart';
import 'package:friendex/domain/models/friend_group.dart';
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

    test('generates RFC 5545 .ics calendar events for birthdays and plans', () {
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
      expect(bdayIcs, contains('TRIGGER:-P5D'));
      expect(bdayIcs, contains('TRIGGER:-P1D'));

      final plan = FollowUpReminder(
        id: 'f1',
        personId: 'p1',
        title: 'Ask about demo day',
        dueDate: DateTime(2026, 12, 15),
      );
      final planIcs = ics.buildPlanEvent(plan, person: person);
      expect(planIcs, contains('Ask about demo day (Maya Lin)'));
      expect(planIcs, contains('TRIGGER:-P5D'));
      expect(planIcs, contains('TRIGGER:-P1D'));

      final group = FriendGroup(
        id: 'g1',
        name: 'Coffee Crew',
        memberIds: const ['p1'],
        createdAt: DateTime(2026, 12, 1),
      );
      final groupPlan = FollowUpReminder(
        id: 'f2',
        groupId: 'g1',
        title: 'Saturday Matcha Run',
        dueDate: DateTime(2026, 12, 20),
      );
      final groupIcs = ics.buildPlanEvent(groupPlan, group: group);
      expect(groupIcs, contains('Saturday Matcha Run (Coffee Crew)'));
    });

    test('round-trips local ZIP backup with people, groups, moments, and media', () {
      final zip = ZipBackupService();
      final person = Person(
        id: 'p1',
        dexNumber: 1,
        name: 'Maya Lin',
        createdAt: DateTime(2026, 12, 1),
      );
      final group = FriendGroup(
        id: 'g1',
        name: 'College Barkada',
        memberIds: const ['p1'],
        toneKey: 'cobalt',
        createdAt: DateTime(2026, 12, 2),
      );
      final moment = Moment(
        id: 'm1',
        personIds: const ['p1'],
        groupId: 'g1',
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
          groups: [group],
          media: {'photo_1.jpg': mediaBytes},
        ),
      );
      final decoded = zip.decodeZip(encoded);

      expect(decoded.people.length, 1);
      expect(decoded.people.first.name, 'Maya Lin');
      expect(decoded.groups.length, 1);
      expect(decoded.groups.first.name, 'College Barkada');
      expect(decoded.moments.first.groupId, 'g1');
      expect(decoded.media['photo_1.jpg'], equals(mediaBytes));
    });

    test('starts 100% empty and auto-creates stub entry when saving a moment', () async {
      final store = FriendexStore(
        repository: FriendexRepository(db: LocalDbService()),
      );
      await store.initialize();
      expect(store.people, isEmpty);
      expect(store.moments, isEmpty);
      expect(store.plans, isEmpty);
      expect(store.groups, isEmpty);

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

    test('creates a Friend Circle, sets and deletes Plans, and logs Group Moments', () async {
      final store = FriendexStore(
        repository: FriendexRepository(db: LocalDbService()),
      );
      await store.initialize();

      final p1 = await store.createPerson(name: 'Maya Lin');
      final p2 = await store.createPerson(name: 'Kenji Sato');

      final group = await store.createGroup(
        name: 'Coffee Crew',
        memberIds: [p1.id, p2.id],
        toneKey: 'amber',
      );
      expect(store.groups.length, 1);
      expect(store.groupsForPerson(p1.id).first.id, group.id);

      // Add a Plan for the Friend Circle and then delete it (cancelled)
      await store.addPlan(
        groupId: group.id,
        title: 'Sunday Brunch',
        dueDate: DateTime(2026, 12, 21),
      );
      expect(store.plansForGroup(group.id).length, 1);
      final planId = store.plansForGroup(group.id).first.id;
      await store.deletePlan(planId);
      expect(store.plansForGroup(group.id), isEmpty);
      expect(store.pendingPlans, isEmpty);

      // Add a Moment specifically for the Friend Circle
      await store.saveMoment(
        existingPersonIds: const [],
        newStubNames: const [],
        groupId: group.id,
        isInPerson: true,
        note: 'Caught up over hojicha lattes',
        location: 'Kissa Coffee',
        attachedPhotoBytes: const [],
      );
      expect(store.momentsForGroup(group.id).length, 1);
      expect(store.meetupCount(p1.id), 1);
      expect(store.meetupCount(p2.id), 1);

      // Mark an upcoming birthday done so it hides from Home for this year
      final soon = DateTime.now().add(const Duration(days: 3));
      final bdayPerson = await store.createPerson(
        name: 'Sora Tanaka',
        birthday: DateTime(2000, soon.month, soon.day),
      );
      expect(store.upcomingBirthdays(withinDays: 10).any((p) => p.id == bdayPerson.id), isTrue);
      await store.markBirthdayDone(bdayPerson.id);
      expect(store.upcomingBirthdays(withinDays: 10).any((p) => p.id == bdayPerson.id), isFalse);

      // Remove a person cleanly from Friends and Circles
      await store.deletePerson(p1.id);
      expect(store.personById(p1.id), isNull);
      expect(store.groupById(group.id)!.memberIds, isNot(contains(p1.id)));
    });

    test('Personal tab: personal plans, custom timed .ics, buy list, QRs, and Utang list', () async {
      final ics = IcsService();
      final customIcs = ics.buildCustomTimedEvent(
        uid: 'custom-1',
        title: 'Dentist Appointment',
        description: 'Bring card',
        eventDateTime: DateTime(2026, 12, 25, 14, 30),
        reminderDateTime: DateTime(2026, 12, 25, 12, 30),
      );
      expect(customIcs, contains('DTSTART:20261225T143000'));
      expect(customIcs, contains('TRIGGER:-PT120M'));

      final store = FriendexStore(
        repository: FriendexRepository(db: LocalDbService()),
      );
      await store.initialize();

      // Personal Plan
      final pp = await store.addPersonalPlan(
        title: 'Renew Passport',
        dueDateTime: DateTime(2026, 12, 28, 10, 0),
      );
      expect(store.personalPlans.length, 1);
      await store.togglePersonalPlanDone(pp.id);
      expect(store.personalPlans.first.isDone, isTrue);

      // What to Buy
      final buy = await store.addBuyItem(
        name: 'Matcha Powder',
        estimatedPrice: 350,
        reminderDateTime: DateTime(2026, 12, 24, 17, 0),
      );
      expect(store.buyItems.length, 1);
      await store.toggleBuyItemBought(buy.id);
      expect(store.buyItems.first.isBought, isTrue);

      // Social QR
      final qr = await store.addSocialQr(
        platform: 'Instagram',
        handle: '@adrian',
        qrImageBytes: Uint8List.fromList([9, 8, 7, 6]),
      );
      expect(store.socialQrs.length, 1);
      expect(store.mediaBytesFor(qr.imageId), isNotNull);

      // Utang List + Paid toggle
      final u1 = await store.addUtang(
        personName: 'Maya Lin',
        amount: 200,
        iOweThem: true,
        note: 'Grab fare',
      );
      await store.addUtang(
        personName: 'Kenji Sato',
        amount: 500,
        iOweThem: false,
        note: 'Samgyup',
      );
      expect(store.totalIOwe, 200);
      expect(store.totalOwedToMe, 500);

      await store.toggleUtangPaid(u1.id);
      expect(store.totalIOwe, 0);
      expect(store.utangList.firstWhere((u) => u.id == u1.id).isPaid, isTrue);

      // ZIP Backup round-trip includes all Personal items
      final zip = ZipBackupService();
      final encoded = zip.encodeZip(
        FriendexBackupBundle(
          people: store.people,
          moments: store.moments,
          followUps: store.plans,
          groups: store.groups,
          personalPlans: store.personalPlans,
          buyItems: store.buyItems,
          socialQrs: store.socialQrs,
          utangList: store.utangList,
          media: {qr.imageId: Uint8List.fromList([9, 8, 7, 6])},
        ),
      );
      final decoded = zip.decodeZip(encoded);
      expect(decoded.personalPlans.length, 1);
      expect(decoded.buyItems.length, 1);
      expect(decoded.socialQrs.length, 1);
      expect(decoded.utangList.length, 2);
    });
  });
}
