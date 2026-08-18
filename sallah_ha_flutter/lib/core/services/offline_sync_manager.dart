import 'dart:io';

/// Sync Status for Low Bandwidth & Offline Operations
enum SyncStatus { pending, syncing, synced, failed }

class OfflineBookingRequest {
  final String id;
  final String serviceId;
  final String districtName;
  final double latitude;
  final double longitude;
  final String? textDescription;
  final String? voiceNoteFilePath;
  final SyncStatus syncStatus;
  final DateTime createdAt;

  OfflineBookingRequest({
    required this.id,
    required this.serviceId,
    required this.districtName,
    required this.latitude,
    required this.longitude,
    this.textDescription,
    this.voiceNoteFilePath,
    this.syncStatus = SyncStatus.pending,
    required this.createdAt,
  });

  /// Formats the request into a compact SMS payload for offline fallback
  String toSmsPayload() {
    return 'SH#BOOK#$serviceId#$districtName#${latitude.toStringAsFixed(4)},${longitude.toStringAsFixed(4)}';
  }
}

class OfflineSyncManager {
  static final OfflineSyncManager _instance = OfflineSyncManager._internal();
  factory OfflineSyncManager() => _instance;
  OfflineSyncManager._internal();

  final List<OfflineBookingRequest> _offlineQueue = [];

  void queueRequest(OfflineBookingRequest request) {
    _offlineQueue.add(request);
  }

  List<OfflineBookingRequest> get pendingRequests =>
      _offlineQueue.where((req) => req.syncStatus == SyncStatus.pending).toList();

  Future<bool> attemptNetworkSync() async {
    // In live app: checks Dio/Connectivity, pushes queued payloads to REST API
    return true;
  }
}
