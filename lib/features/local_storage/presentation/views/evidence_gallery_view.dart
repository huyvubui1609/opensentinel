import 'package:flutter/material.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/sentinel_theme.dart';
import '../../domain/entities/evidence_log.dart';
import '../../domain/repositories/evidence_repository.dart';

/// Tactical HUD Evidence Gallery for reviewing captured surveillance media (Task 3.3).
/// Utilizes reactive streams (watchEvidenceLogs) powered by Drift ORM (Task 3.3 ADR).
class EvidenceGalleryView extends StatefulWidget {
  final IStorageRepository? storageRepository;

  const EvidenceGalleryView({super.key, this.storageRepository});

  @override
  State<EvidenceGalleryView> createState() => _EvidenceGalleryViewState();
}

class _EvidenceGalleryViewState extends State<EvidenceGalleryView> {
  late final IStorageRepository _storageRepository =
      widget.storageRepository ?? getIt<IStorageRepository>();
  String _selectedFilter = 'ALL'; // 'ALL' | 'SNAPSHOT' | 'VIDEO'

  Future<void> _deleteLog(String id) async {
    await _storageRepository.deleteEvidence(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SentinelTheme.background,
      appBar: AppBar(
        backgroundColor: SentinelTheme.surface,
        title: Row(
          children: [
            const Icon(Icons.perm_media_outlined, color: SentinelTheme.primary, size: 20),
            const SizedBox(width: 8),
            const Text(
              'EVIDENCE REPOSITORY',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 15,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: SentinelTheme.textPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: SentinelTheme.primary.withAlpha(30),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: SentinelTheme.primary.withAlpha(80)),
              ),
              child: const Text(
                'DRIFT REACTIVE',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: SentinelTheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Filter toolbar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: SentinelTheme.surface.withAlpha(120),
            child: Row(
              children: [
                _buildFilterChip('ALL', Icons.all_inclusive),
                const SizedBox(width: 8),
                _buildFilterChip('SNAPSHOT', Icons.camera_alt_outlined),
                const SizedBox(width: 8),
                _buildFilterChip('VIDEO', Icons.videocam_outlined),
                const Spacer(),
                const Text(
                  'SQLITE NATIVE ENGINE (DRIFT ORM)',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10,
                    color: SentinelTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Reactive stream content
          Expanded(
            child: StreamBuilder<List<EvidenceLog>>(
              stream: _storageRepository.watchEvidenceLogs(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: SentinelTheme.primary),
                  );
                }

                final allLogs = snapshot.data ?? [];
                final filteredLogs = _filterLogs(allLogs);

                if (filteredLogs.isEmpty) {
                  return _buildEmptyState();
                }

                return _buildEvidenceList(filteredLogs);
              },
            ),
          ),
        ],
      ),
    );
  }

  List<EvidenceLog> _filterLogs(List<EvidenceLog> logs) {
    if (_selectedFilter == 'ALL') return logs;
    return logs.where((l) => l.mediaType.toUpperCase() == _selectedFilter).toList();
  }

  Widget _buildFilterChip(String label, IconData icon) {
    final isSelected = _selectedFilter == label;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = label),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? SentinelTheme.primary.withAlpha(40)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? SentinelTheme.primary : SentinelTheme.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? SentinelTheme.primary : SentinelTheme.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? SentinelTheme.primary : SentinelTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shield_outlined,
            size: 64,
            color: SentinelTheme.textSecondary.withAlpha(80),
          ),
          const SizedBox(height: 16),
          const Text(
            'NO SURVEILLANCE EVIDENCE FOUND',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
              color: SentinelTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Capture snapshots or record MP4 feeds from the Command Center HUD.',
            style: TextStyle(
              fontSize: 12,
              color: SentinelTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEvidenceList(List<EvidenceLog> logs) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];
        final isSnapshot = log.mediaType.toUpperCase() == 'SNAPSHOT';
        final sizeKb = (log.fileSize / 1024).toStringAsFixed(1);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          color: SentinelTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: SentinelTheme.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Icon preview
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: SentinelTheme.background,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSnapshot
                          ? SentinelTheme.secondary.withAlpha(100)
                          : SentinelTheme.error.withAlpha(100),
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      isSnapshot ? Icons.image_outlined : Icons.movie_creation_outlined,
                      color: isSnapshot ? SentinelTheme.secondary : SentinelTheme.error,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Metadata
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isSnapshot
                                  ? SentinelTheme.secondary.withAlpha(30)
                                  : SentinelTheme.error.withAlpha(30),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              log.mediaType.toUpperCase(),
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isSnapshot
                                    ? SentinelTheme.secondary
                                    : SentinelTheme.error,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            log.nodeId,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: SentinelTheme.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _formatTimestamp(log.timestamp),
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: SentinelTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        log.filePath,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: SentinelTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            'SIZE: ${sizeKb}KB',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 10,
                              color: SentinelTheme.textSecondary,
                            ),
                          ),
                          if (log.sha256Hash != null) ...[
                            const SizedBox(width: 12),
                            Text(
                              'SHA256: ${log.sha256Hash!.substring(0, 8)}...',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                color: SentinelTheme.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Action: Delete
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: SentinelTheme.error,
                    size: 20,
                  ),
                  tooltip: 'Delete Evidence',
                  onPressed: () => _deleteLog(log.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatTimestamp(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final mo = dt.month.toString().padLeft(2, '0');
    return '$d/$mo $h:$m:$s';
  }
}
