/// Contacts local data source — reads Android contacts via flutter_contacts.
library;

import 'package:crypto/crypto.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'dart:convert';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';

class ContactLocalDataSource {
  /// Returns a list of {displayName, phoneNumbers, emails, hash} maps.
  Future<List<Map<String, dynamic>>> scanContacts() async {
    try {
      final permission = await FlutterContacts.requestPermission();
      if (!permission) {
        throw UnknownException('Contacts permission not granted');
      }
      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );
      final out = <Map<String, dynamic>>[];
      for (final c in contacts) {
        final displayName = c.displayName;
        final phones = c.phones.map((p) => p.number).toList();
        final emails = c.emails.map((e) => e.address).toList();
        final hash = _hash(displayName, phones, emails);
        out.add({
          'displayName': displayName,
          'phoneNumbers': phones,
          'emails': emails,
          'hash': hash,
        });
      }
      AppLogger.i('ContactLocalDataSource.scanContacts: ${out.length} contacts');
      return out;
    } on Object catch (e, st) {
      AppLogger.w('ContactLocalDataSource.scanContacts failed', e, st);
      throw UnknownException('Contacts scan failed', e);
    }
  }

  String _hash(String name, List<String> phones, List<String> emails) {
    final s = jsonEncode({
      'n': name.toLowerCase().trim(),
      'p': phones..sort(),
      'e': emails..sort(),
    });
    return sha256.convert(utf8.encode(s)).toString();
  }
}
