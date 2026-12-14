import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';

import '../../domain/models/friend_group.dart';
import '../../domain/models/moment.dart';
import '../../domain/models/person.dart';

class FriendexBackupBundle {
  const FriendexBackupBundle({
    required this.people,
    required this.moments,
    required this.followUps,
    this.groups = const [],
    required this.media,
  });

  final List<Person> people;
  final List<Moment> moments;
  final List<FollowUpReminder> followUps;
  final List<FriendGroup> groups;
  final Map<String, Uint8List> media;
}

/// Offline Local ZIP export & import for Friendex (JSON database + photos/avatars).
class ZipBackupService {
  static const _dataFileName = 'friendex_data.json';

  Uint8List encodeZip(FriendexBackupBundle bundle) {
    final archive = Archive();

    final payload = jsonEncode({
      'schemaVersion': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'people': bundle.people.map((p) => p.toJson()).toList(),
      'moments': bundle.moments.map((m) => m.toJson()).toList(),
      'followUps': bundle.followUps.map((f) => f.toJson()).toList(),
      'groups': bundle.groups.map((g) => g.toJson()).toList(),
    });
    final payloadBytes = utf8.encode(payload);
    archive.addFile(ArchiveFile(_dataFileName, payloadBytes.length, payloadBytes));

    for (final entry in bundle.media.entries) {
      final path = 'media/${entry.key}';
      archive.addFile(ArchiveFile(path, entry.value.length, entry.value));
    }

    final encoded = ZipEncoder().encode(archive);
    return Uint8List.fromList(encoded ?? const []);
  }

  FriendexBackupBundle decodeZip(Uint8List zipBytes) {
    final archive = ZipDecoder().decodeBytes(zipBytes);
    ArchiveFile? dataFile;
    final media = <String, Uint8List>{};

    for (final file in archive.files) {
      if (!file.isFile) continue;
      if (file.name == _dataFileName) {
        dataFile = file;
      } else if (file.name.startsWith('media/')) {
        final key = file.name.substring('media/'.length);
        final raw = file.content as List<int>;
        media[key] = Uint8List.fromList(raw);
      }
    }

    if (dataFile == null) {
      throw const FormatException('Invalid Friendex backup: missing friendex_data.json');
    }

    final jsonMap = jsonDecode(utf8.decode(dataFile.content as List<int>))
        as Map<String, dynamic>;

    final people = (jsonMap['people'] as List<dynamic>? ?? [])
        .map((e) => Person.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final moments = (jsonMap['moments'] as List<dynamic>? ?? [])
        .map((e) => Moment.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final followUps = (jsonMap['followUps'] as List<dynamic>? ?? [])
        .map((e) => FollowUpReminder.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final groups = (jsonMap['groups'] as List<dynamic>? ?? [])
        .map((e) => FriendGroup.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return FriendexBackupBundle(
      people: people,
      moments: moments,
      followUps: followUps,
      groups: groups,
      media: media,
    );
  }
}
