import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;

import 'recipe_text_parser.dart';
import '../presentation/widgets/recipe_data.dart';

final recipePageImporterProvider = Provider<RecipePageImporter>((ref) {
  final importer = RecipePageImporter(http.Client());
  ref.onDispose(importer.close);
  return importer;
});

enum RecipeImportStage { fetching, reading, finding, structuring }

class RecipePageImporter {
  RecipePageImporter(this._client);

  final http.Client _client;

  Future<Recipe> importRecipe(
    Uri uri, {
    Future<void>? abortTrigger,
    void Function(RecipeImportStage stage)? onStage,
  }) async {
    onStage?.call(RecipeImportStage.fetching);
    final request =
        http.AbortableRequest('GET', uri, abortTrigger: abortTrigger)
          ..headers.addAll(const {
            'Accept': 'text/html,application/xhtml+xml',
            'User-Agent': 'CraveRecipeImporter/1.0',
          });
    late final http.StreamedResponse streamedResponse;
    late final List<int> bytes;
    try {
      streamedResponse = await _client
          .send(request)
          .timeout(const Duration(seconds: 20));
      bytes = await streamedResponse.stream.toBytes().timeout(
        const Duration(seconds: 20),
      );
    } on Exception catch (error) {
      throw RecipeImportFailure(
        'The page did not load. Check your connection and try again.',
        retryable: true,
        cause: error,
      );
    }
    final response = http.Response.bytes(
      bytes,
      streamedResponse.statusCode,
      headers: streamedResponse.headers,
      request: streamedResponse.request,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const RecipeImportFailure(
        'The page did not load. Check your connection and try again.',
        retryable: true,
      );
    }
    if (response.bodyBytes.length > 5 * 1024 * 1024) {
      throw const RecipeImportFailure(
        'This page is too large to read. You can save the link instead.',
      );
    }

    onStage?.call(RecipeImportStage.reading);
    final document = html_parser.parse(
      utf8.decode(response.bodyBytes, allowMalformed: true),
    );
    onStage?.call(RecipeImportStage.finding);
    for (final script in document.querySelectorAll(
      'script[type="application/ld+json"]',
    )) {
      final source = script.text.trim();
      if (source.isEmpty) continue;
      try {
        final decoded = jsonDecode(source);
        final recipeData = _findRecipe(decoded);
        if (recipeData != null) {
          onStage?.call(RecipeImportStage.structuring);
          return _toRecipe(recipeData, uri);
        }
      } on FormatException {
        continue;
      }
    }
    if (_isYouTube(uri)) {
      final description = _youtubeDescription(document, response.body);
      if (description != null && description.trim().isNotEmpty) {
        onStage?.call(RecipeImportStage.structuring);
        final draft = parseRecipeText(description);
        if (draft.ingredients.isNotEmpty) {
          final title = _youtubeTitle(document) ?? draft.title;
          if (title.isNotEmpty) {
            return Recipe(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              title: title,
              ingredients: draft.ingredients
                  .split('\n')
                  .map((line) => line.trim())
                  .where((line) => line.isNotEmpty)
                  .toList(),
              method: draft.method
                  .split('\n')
                  .map((line) => line.trim())
                  .where((line) => line.isNotEmpty)
                  .toList(),
              sourceUrl: uri.toString(),
            );
          }
        }
      }
    }
    throw const RecipeImportFailure(
      'No recipe was found on this page. You can save the link or write it yourself.',
    );
  }

  bool _isYouTube(Uri uri) =>
      uri.host.toLowerCase().contains('youtube.com') ||
      uri.host.toLowerCase().contains('youtu.be');

  String? _youtubeTitle(dom.Document document) {
    final title = document
        .querySelector('meta[name="title"]')
        ?.attributes['content']
        ?.trim();
    if (title != null && title.isNotEmpty) return title;
    final openGraphTitle = document
        .querySelector('meta[property="og:title"]')
        ?.attributes['content']
        ?.trim();
    if (openGraphTitle == null || openGraphTitle.isEmpty) return null;
    return openGraphTitle.replaceFirst(RegExp(r'\s*-\s*YouTube$'), '').trim();
  }

  String? _youtubeDescription(dom.Document document, String html) {
    final match = RegExp(
      r'"shortDescription"\s*:\s*("(?:\\.|[^"\\])*")',
      dotAll: true,
    ).firstMatch(html);
    if (match != null) {
      try {
        final decoded = jsonDecode(match.group(1)!);
        if (decoded is String && decoded.trim().isNotEmpty) return decoded;
      } on FormatException {
        // Fall through to the page description metadata.
      }
    }
    for (final selector in [
      'meta[itemprop="description"]',
      'meta[name="description"]',
      'meta[property="og:description"]',
    ]) {
      final value = document
          .querySelector(selector)
          ?.attributes['content']
          ?.trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  Map<String, dynamic>? _findRecipe(Object? value) {
    if (value is List) {
      for (final child in value) {
        final found = _findRecipe(child);
        if (found != null) return found;
      }
      return null;
    }
    if (value is! Map) return null;
    final map = value.map((key, value) => MapEntry(key.toString(), value));
    if (_hasRecipeType(map['@type'])) return map;
    final graph = map['@graph'];
    if (graph != null) return _findRecipe(graph);
    return null;
  }

  bool _hasRecipeType(Object? type) {
    final values = type is List ? type : [type];
    return values.any(
      (value) => value.toString().toLowerCase().split('/').last == 'recipe',
    );
  }

  Recipe _toRecipe(Map<String, dynamic> json, Uri source) {
    final title = _string(json['name']);
    if (title.isEmpty) {
      throw const RecipeImportFailure(
        'The page has recipe data but no recipe name. You can save the link instead.',
      );
    }
    final totalTime = _durationMinutes(json['totalTime']);
    final preparationTime = _durationMinutes(json['prepTime']);
    final cookTime = _durationMinutes(json['cookTime']);
    final portions = _yield(json['recipeYield']);
    return Recipe(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      ingredients: _strings(json['recipeIngredient']),
      method: _instructions(json['recipeInstructions']),
      category: _firstString(json['recipeCategory']),
      durationMinutes:
          totalTime ??
          (preparationTime != null && cookTime != null
              ? preparationTime + cookTime
              : null),
      portions: portions,
      yieldUnit: portions == null ? null : 'portions',
      sourceUrl: source.toString(),
      sourceImageUrl: _resolveImageUrl(_imageUrl(json['image']), source),
      sourcePublisher: _authorName(json['author']),
    );
  }

  String? _imageUrl(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is List) {
      for (final item in value) {
        final url = _imageUrl(item);
        if (url != null) return url;
      }
    }
    if (value is Map) {
      final map = value.map((key, value) => MapEntry(key.toString(), value));
      return _imageUrl(map['url'] ?? map['contentUrl']);
    }
    return null;
  }

  String? _resolveImageUrl(String? image, Uri source) {
    if (image == null) return null;
    final imageUri = Uri.tryParse(image);
    return imageUri == null ? null : source.resolveUri(imageUri).toString();
  }

  String? _authorName(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is List) {
      for (final item in value) {
        final author = _authorName(item);
        if (author != null) return author;
      }
    }
    if (value is Map) {
      final map = value.map((key, value) => MapEntry(key.toString(), value));
      final name = _string(map['name']);
      return name.isEmpty ? null : name;
    }
    return null;
  }

  String _string(Object? value) => value is String ? value.trim() : '';

  String? _firstString(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is List) {
      for (final item in value) {
        if (item is String && item.trim().isNotEmpty) return item.trim();
      }
    }
    return null;
  }

  List<String> _strings(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<String>()
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  List<String> _instructions(Object? value) {
    if (value is String) return _splitParagraphs(value);
    if (value is Map) {
      final map = value.map((key, value) => MapEntry(key.toString(), value));
      final text = _string(map['text']);
      if (text.isNotEmpty) return [text];
      return _instructions(map['itemListElement']);
    }
    if (value is! List) return const [];
    final result = <String>[];
    for (final item in value) {
      if (item is String) {
        result.addAll(_splitParagraphs(item));
      } else if (item is Map) {
        final map = item.map((key, value) => MapEntry(key.toString(), value));
        final text = _string(map['text']);
        if (text.isNotEmpty) {
          result.add(text);
        } else if (map['itemListElement'] != null) {
          result.addAll(_instructions(map['itemListElement']));
        }
      }
    }
    return result;
  }

  List<String> _splitParagraphs(String value) => value
      .split(RegExp(r'\n+'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();

  int? _durationMinutes(Object? value) {
    final duration = _string(value);
    final iso = RegExp(
      r'^PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?$',
      caseSensitive: false,
    ).firstMatch(duration);
    if (iso != null) {
      final hours = int.tryParse(iso.group(1) ?? '0') ?? 0;
      final minutes = int.tryParse(iso.group(2) ?? '0') ?? 0;
      final seconds = int.tryParse(iso.group(3) ?? '0') ?? 0;
      final total = hours * 60 + minutes + (seconds > 0 ? 1 : 0);
      return total > 0 ? total : null;
    }
    final match = RegExp(
      r'(\d+)\s*(?:min|minute)',
      caseSensitive: false,
    ).firstMatch(duration);
    return match == null ? null : int.tryParse(match.group(1)!);
  }

  int? _yield(Object? value) {
    final text = _firstString(value);
    if (text == null) return null;
    final match = RegExp(r'\d+').firstMatch(text);
    return match == null ? null : int.tryParse(match.group(0)!);
  }

  void close() => _client.close();
}

class RecipeImportFailure implements Exception {
  const RecipeImportFailure(this.message, {this.retryable = false, this.cause});
  final String message;
  final bool retryable;
  final Object? cause;
}
