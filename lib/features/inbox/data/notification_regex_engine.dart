import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../../data/db/app_database.dart';
import '../../../data/models/ledger_models.dart';

class DirectionMode {
  DirectionMode._();

  static const keyword = 'keyword';
  static const sign = 'sign';
  static const fixedExpense = 'fixed_expense';
  static const fixedIncome = 'fixed_income';

  static const all = <String>[keyword, sign, fixedExpense, fixedIncome];
}

class RawNotificationEvent {
  const RawNotificationEvent({
    required this.packageName,
    required this.title,
    required this.text,
    required this.receivedAt,
  });

  factory RawNotificationEvent.fromChannelMap(Map<dynamic, dynamic> map) {
    final rawTime = map['receivedAt'];
    final DateTime receivedAt;
    if (rawTime is int) {
      receivedAt = DateTime.fromMillisecondsSinceEpoch(rawTime);
    } else if (rawTime is num) {
      receivedAt = DateTime.fromMillisecondsSinceEpoch(rawTime.toInt());
    } else {
      receivedAt = DateTime.now();
    }

    return RawNotificationEvent(
      packageName: (map['packageName'] ?? '').toString().trim(),
      title: (map['title'] ?? '').toString().trim(),
      text: (map['text'] ?? '').toString().trim(),
      receivedAt: receivedAt,
    );
  }

  final String packageName;
  final String title;
  final String text;
  final DateTime receivedAt;

  String get combinedText {
    if (title.isEmpty) return text;
    if (text.isEmpty) return title;
    if (text.contains(title)) return text;
    return '$title — $text';
  }
}

class ParsedNotificationMatch {
  const ParsedNotificationMatch({
    required this.rule,
    required this.parsedAmount,
    required this.parsedType,
    required this.parsedNote,
    required this.dedupHash,
  });

  final ParserRule rule;
  final int parsedAmount;
  final String parsedType; // expense | income
  final String parsedNote;
  final String dedupHash;
}

class StarterParserTemplate {
  const StarterParserTemplate({
    required this.name,
    required this.packageName,
    required this.regexPattern,
    required this.amountGroup,
    required this.directionMode,
    required this.incomeKeywords,
    required this.expenseKeywords,
    this.noteGroup,
    required this.sampleText,
  });

  final String name;
  final String packageName;
  final String regexPattern;
  final int amountGroup;
  final String directionMode;
  final String incomeKeywords;
  final String expenseKeywords;
  final int? noteGroup;
  final String sampleText;

  static const presets = <StarterParserTemplate>[
    StarterParserTemplate(
      name: 'Vietcombank',
      packageName: 'com.VCB',
      regexPattern: r'([+-]?\s?[\d.,]+)\s*(?:VND|VNĐ|đ)(?:.*?(?:ND|Noi dung|Nội dung)[:\s]+(.+))?',
      amountGroup: 1,
      directionMode: DirectionMode.sign,
      incomeKeywords: '+,nhận,cộng,chuyển đến',
      expenseKeywords: '-,thanh toán,trừ,chuyển đi',
      noteGroup: 2,
      sampleText: 'SD TK 123456 -150.000 VND. ND: GrabFood lunch',
    ),
    StarterParserTemplate(
      name: 'Techcombank',
      packageName: 'vn.com.techcombank.bb.app',
      regexPattern: r'([+-]\s?[\d.,]+)\s*(?:VND|đ)(?:\s*[-.]\s*(.+))?',
      amountGroup: 1,
      directionMode: DirectionMode.sign,
      incomeKeywords: '+,nhận,ghi có',
      expenseKeywords: '-,thanh toán,rút,ghi nợ',
      noteGroup: 2,
      sampleText: 'TK 1903xxx: +5.000.000 VND - Salary December',
    ),
    StarterParserTemplate(
      name: 'MB Bank',
      packageName: 'com.mbmobile',
      regexPattern: r'([+-]\s?[\d.,]+)\s*(?:VND|VNĐ|đ)(?:.*?(?:ND|Nội dung)[:\s]+(.+))?',
      amountGroup: 1,
      directionMode: DirectionMode.sign,
      incomeKeywords: '+,nhận tiền,cộng',
      expenseKeywords: '-,thanh toán,trừ',
      noteGroup: 2,
      sampleText: 'Biến động số dư -65,000 VND. ND: Highlands Coffee',
    ),
    StarterParserTemplate(
      name: 'MoMo',
      packageName: 'com.mservice.momotransfer',
      regexPattern: r'([\d.,]+)\s*(?:đ|₫|VND)(?:.*?(?:cho|tại|từ|lời nhắn[:\s]*)\s+(.+))?',
      amountGroup: 1,
      directionMode: DirectionMode.keyword,
      incomeKeywords: 'nhận tiền,được cộng,hoàn tiền,received',
      expenseKeywords: 'thanh toán,chuyển tiền,trả tiền,paid,sent',
      noteGroup: 2,
      sampleText: 'Bạn đã thanh toán 45.000đ tại Circle K',
    ),
  ];
}

class NotificationRegexEngine {
  NotificationRegexEngine._();

  /// Normalizes Vietnamese/international currency strings into a positive integer VND amount.
  /// Returns `null` if invalid or non-positive.
  static int? parseVndAmount(String raw) {
    var text = raw.trim();
    if (text.isEmpty) return null;

    text = text
        .replaceAll(RegExp(r'(vnd|vnđ|đ|₫)', caseSensitive: false), '')
        .replaceAll(RegExp(r'[\s+\-]'), '');
    if (text.isEmpty) return null;
    if (!RegExp(r'^[\d.,]+$').hasMatch(text)) {
      return null;
    }

    final hasDot = text.contains('.');
    final hasComma = text.contains(',');
    int? parsed;

    if (hasDot && hasComma) {
      final lastDot = text.lastIndexOf('.');
      final lastComma = text.lastIndexOf(',');
      if (lastComma > lastDot) {
        final decimalLen = text.length - lastComma - 1;
        final integerPart =
            decimalLen <= 2 ? text.substring(0, lastComma) : text;
        parsed = int.tryParse(integerPart.replaceAll(RegExp(r'[.,]'), ''));
      } else {
        final decimalLen = text.length - lastDot - 1;
        final integerPart =
            decimalLen <= 2 ? text.substring(0, lastDot) : text;
        parsed = int.tryParse(integerPart.replaceAll(RegExp(r'[.,]'), ''));
      }
    } else if (hasDot || hasComma) {
      final sep = hasDot ? '.' : ',';
      final parts = text.split(sep);
      if (parts.length == 2 && parts[1].length <= 2 && parts[0].isNotEmpty) {
        parsed = int.tryParse(parts[0]);
      } else {
        parsed = int.tryParse(text.replaceAll(sep, ''));
      }
    } else {
      parsed = int.tryParse(text);
    }

    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  /// Computes a deterministic SHA-256 deduplication hash using a 60-second time bucket.
  static String computeDedupHash({
    required String packageName,
    required int parsedAmount,
    required String rawText,
    required DateTime receivedAt,
  }) {
    final bucketMinute = receivedAt.toUtc().millisecondsSinceEpoch ~/ 60000;
    final normalizedText =
        rawText.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final key =
        'notif_v1|$bucketMinute|${packageName.trim().toLowerCase()}|$parsedAmount|$normalizedText';
    return sha256.convert(utf8.encode(key)).toString();
  }

  static ParsedNotificationMatch? matchRule({
    required ParserRule rule,
    required RawNotificationEvent event,
  }) {
    if (!rule.isEnabled) return null;

    final rulePkg = rule.packageName.trim();
    if (rulePkg != '*' &&
        !rulePkg.toLowerCase().contains(event.packageName.trim().toLowerCase()) &&
        rulePkg.toLowerCase() != event.packageName.trim().toLowerCase()) {
      return null;
    }

    final RegExp regex;
    try {
      regex = RegExp(rule.regexPattern, caseSensitive: false, dotAll: true);
    } on FormatException {
      return null;
    }

    final target = event.combinedText;
    final match = regex.firstMatch(target);
    if (match == null) return null;

    if (rule.amountGroup < 0 || rule.amountGroup > match.groupCount) {
      return null;
    }
    final amountCapture = match.group(rule.amountGroup);
    if (amountCapture == null || amountCapture.trim().isEmpty) {
      return null;
    }
    final amount = parseVndAmount(amountCapture);
    if (amount == null || amount <= 0) {
      return null;
    }

    final parsedType = _resolveDirection(
      rule: rule,
      amountCapture: amountCapture,
      fullText: target,
    );

    var note = '';
    final noteGroup = rule.noteGroup;
    if (noteGroup != null && noteGroup >= 0 && noteGroup <= match.groupCount) {
      note = (match.group(noteGroup) ?? '').trim();
    }
    if (note.isEmpty) {
      note = event.text.isNotEmpty ? event.text : event.title;
    }

    final dedupHash = computeDedupHash(
      packageName: event.packageName,
      parsedAmount: amount,
      rawText: event.combinedText,
      receivedAt: event.receivedAt,
    );

    return ParsedNotificationMatch(
      rule: rule,
      parsedAmount: amount,
      parsedType: parsedType,
      parsedNote: note,
      dedupHash: dedupHash,
    );
  }

  static ParsedNotificationMatch? matchFirst({
    required List<ParserRule> rules,
    required RawNotificationEvent event,
  }) {
    for (final rule in rules) {
      final matched = matchRule(rule: rule, event: event);
      if (matched != null) return matched;
    }
    return null;
  }

  static String _resolveDirection({
    required ParserRule rule,
    required String amountCapture,
    required String fullText,
  }) {
    switch (rule.directionMode) {
      case DirectionMode.fixedExpense:
        return TransactionType.expense;
      case DirectionMode.fixedIncome:
        return TransactionType.income;
      case DirectionMode.sign:
        final trimmed = amountCapture.trim();
        if (trimmed.startsWith('+')) return TransactionType.income;
        if (trimmed.startsWith('-')) return TransactionType.expense;
        return _resolveByKeyword(rule, fullText);
      case DirectionMode.keyword:
      default:
        return _resolveByKeyword(rule, fullText);
    }
  }

  static String _resolveByKeyword(ParserRule rule, String fullText) {
    final lower = fullText.toLowerCase();
    final incomeTokens = _splitKeywords(rule.incomeKeywords);
    final expenseTokens = _splitKeywords(rule.expenseKeywords);

    for (final token in incomeTokens) {
      if (lower.contains(token)) {
        return TransactionType.income;
      }
    }
    for (final token in expenseTokens) {
      if (lower.contains(token)) {
        return TransactionType.expense;
      }
    }
    return TransactionType.expense;
  }

  static List<String> _splitKeywords(String csvKeywords) {
    return csvKeywords
        .split(',')
        .map((s) => s.trim().toLowerCase())
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
