import 'package:flutter/material.dart';

class SyncStatusWidget extends StatelessWidget {
  final bool isFromCache;
  final bool hasPendingWrites;

  const SyncStatusWidget({
    super.key,
    required this.isFromCache,
    required this.hasPendingWrites,
  });

  @override
  Widget build(BuildContext context) {
    final message = hasPendingWrites
        ? 'Changes waiting to sync'
        : isFromCache
            ? 'Showing cached data'
            : 'Data synced';

    final color = isFromCache || hasPendingWrites
        ? Colors.orange
        : Colors.green;

    return Card(
      color: const Color(0xFF1C1C27),
      child: ListTile(
        leading: Icon(
          hasPendingWrites
              ? Icons.cloud_upload
              : isFromCache
                  ? Icons.cloud_off
                  : Icons.cloud_done,
          color: color,
        ),
        title: Text(
          message,
          style: TextStyle(color: color),
        ),
      ),
    );
  }
}