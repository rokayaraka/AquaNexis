import 'package:flutter/foundation.dart';

import '../../../../app/urls.dart';
import '../../../../core/service/network_caller/network_caller.dart';
import '../../../../core/storage/auth_storage.dart';
import '../../data/model/food_level_history_model.dart';

class FoodLevelHistoryProvider extends ChangeNotifier {
  FoodLevelHistoryProvider({NetworkCaller? networkCaller})
    : _networkCaller =
          networkCaller ??
          NetworkCaller(
            headers: () {
              final token = AuthStorage.userData?.token;
              return {
                'Content-Type': 'application/json',
                if (token != null && token.isNotEmpty)
                  'Authorization': 'Token $token',
              };
            },
          );

  final NetworkCaller _networkCaller;

  List<FoodLevelHistoryModel> _history = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<FoodLevelHistoryModel> get history => _history;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadHistory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final token = AuthStorage.userData?.token;
    if (token == null || token.isEmpty) {
      _setError('Please sign in to view food level history.');
      return;
    }

    final response = await _networkCaller.getRequest(Urls.weightHistoryUrl);
    if (!response.isSuccess) {
      _setError(response.errorMessage ?? 'Unable to load food level history.');
      return;
    }

    try {
      _history = _parseHistory(response.body);
      _isLoading = false;
      notifyListeners();
    } on FormatException catch (error) {
      _setError('Invalid food level history data: ${error.message}');
    }
  }

  List<FoodLevelHistoryModel> _parseHistory(dynamic body) {
    final rawItems = body is List
        ? body
        : body is Map && body['results'] is List
        ? body['results'] as List
        : body is Map && body['data'] is List
        ? body['data'] as List
        : const [];

    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final minuteBuckets = <int, List<double>>{};

    for (final item in rawItems.whereType<Map>()) {
      final reading = FoodLevelHistoryModel.fromJson(
        Map<String, dynamic>.from(item),
      );
      final recordedAt = reading.recordedAt?.toLocal();
      if (recordedAt == null || recordedAt.isBefore(cutoff)) {
        continue;
      }

      final minute =
          DateTime(
            recordedAt.year,
            recordedAt.month,
            recordedAt.day,
            recordedAt.hour,
            recordedAt.minute,
          ).millisecondsSinceEpoch ~/
          Duration.millisecondsPerMinute;
      minuteBuckets.putIfAbsent(minute, () => []).add(reading.weight);
    }

    return minuteBuckets.entries.map((entry) {
      final weights = entry.value;
      final average =
          weights.reduce((value, next) => value + next) / weights.length;
      return FoodLevelHistoryModel(
        weight: average,
        recordedAt: DateTime.fromMillisecondsSinceEpoch(
          entry.key * Duration.millisecondsPerMinute,
          isUtc: false,
        ),
      );
    }).toList()..sort((a, b) => a.recordedAt!.compareTo(b.recordedAt!));
  }

  void _setError(String message) {
    _isLoading = false;
    _errorMessage = message;
    notifyListeners();
  }
}
