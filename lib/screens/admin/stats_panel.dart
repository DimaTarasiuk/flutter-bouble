import 'dart:async';

import 'package:flutter/material.dart';
import '../../admin_api_client.dart';
import '../../api_client.dart';
import '../../app_state.dart';
import '../../models_admin.dart';
import '../../presence_service.dart';
import '../../theme/text_styles.dart';
import '../../widgets/neu.dart';

const _platformOrder = [
  ('web', 'web'),
  ('pwa-ios', 'pwa-ios'),
  ('pwa-android', 'pwa-android'),
  ('ios', 'ios'),
  ('android', 'android'),
  ('windows', 'windows'),
  ('mac', 'mac'),
];

class StatsPanel extends StatefulWidget {
  const StatsPanel({super.key, required this.appState});

  final AppState appState;

  @override
  State<StatsPanel> createState() => _StatsPanelState();
}

class _StatsPanelState extends State<StatsPanel> {
  final _admin = AdminApiClient();
  AdminStats? _stats;
  bool _loading = true;
  String? _error;

  String? _openKey;
  List<StatsPerson> _detail = [];
  bool _detailLoading = false;
  String? _detailError;
  StreamSubscription<PresenceEvent>? _presenceSub;
  bool _refreshing = false;
  bool _reloadQueued = false;

  @override
  void initState() {
    super.initState();
    _load();
    _presenceSub = widget.appState.presence.events.listen(_onPresence);
  }

  @override
  void dispose() {
    _presenceSub?.cancel();
    super.dispose();
  }

  int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  void _onPresence(PresenceEvent e) {
    if (!mounted) return;
    switch (e.type) {
      case 'random_stats':
        final waiting = _asInt(e.raw['waiting']);
        final onlineNow = _asInt(e.raw['online_now'] ?? e.raw['total']);
        if (_stats != null && (waiting != null || onlineNow != null)) {
          setState(() {
            _stats = _stats!.copyWith(
              randomWaiting: waiting,
              randomOnlineNow: onlineNow,
            );
          });
        }
        _load(silent: true);
        break;
      case 'presence':
      case 'presence_snapshot':
      case 'online_count':
        final count = _asInt(e.raw['online_count'] ?? e.raw['count']);
        if (_stats != null && count != null) {
          setState(() => _stats = _stats!.copyWith(onlineNow: count));
        }
        if (_openKey == 'online') {
          _loadDetail('online', silent: true);
        }
        break;
    }
  }

  Future<void> _load({bool silent = false}) async {
    if (_refreshing) {
      if (silent) _reloadQueued = true;
      return;
    }
    _refreshing = true;
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final stats = await _admin.stats();
      if (mounted) {
        setState(() {
          _stats = stats;
          _error = null;
        });
        if (_openKey != null) await _loadDetail(_openKey!, silent: silent);
      }
    } on ApiException catch (e) {
      if (mounted && !silent) setState(() => _error = e.userMessage);
    } finally {
      _refreshing = false;
      if (mounted && !silent) setState(() => _loading = false);
      if (_reloadQueued) {
        _reloadQueued = false;
        if (mounted) unawaited(_load(silent: true));
      }
    }
  }

  Future<void> _loadDetail(String key, {bool silent = false}) async {
    final parts = key.split('|');
    final kind = parts.first;
    final platform = parts.length > 1 ? parts[1] : null;
    if (!silent) {
      setState(() {
        _detailLoading = true;
        _detailError = null;
        _detail = [];
      });
    }
    try {
      final list = await _admin.statsDetail(kind, platform: platform);
      if (mounted && _openKey == key) {
        setState(() {
          _detail = list;
          _detailLoading = false;
          _detailError = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted && _openKey == key && !silent) {
        setState(() {
          _detailError = e.userMessage;
          _detailLoading = false;
        });
      }
    }
  }

  void _toggle(String key) {
    if (_openKey == key) {
      setState(() {
        _openKey = null;
        _detail = [];
        _detailError = null;
        _detailLoading = false;
      });
      return;
    }
    setState(() => _openKey = key);
    _loadDetail(key);
  }

  String _genderSign(String g) {
    if (g == 'female') return '♀';
    if (g == 'male') return '♂';
    return '?';
  }

  String _seekSign(String g) {
    if (g == 'female') return '♀';
    if (g == 'male') return '♂';
    return '∗';
  }

  String _label(StatsPerson p, String kind) {
    if (kind.startsWith('random_')) {
      final me = '${_genderSign(p.gender)} ${p.age ?? ''}'.trim();
      final seek = '${_seekSign(p.seekGender ?? '')} ${p.seekAge ?? ''}'.trim();
      return '$me → $seek';
    }
    return p.username.isEmpty ? '—' : p.username;
  }

  String _meta(StatsPerson p, String kind) {
    if (kind == 'random_online' || kind == 'random_total') return p.status ?? '';
    if (kind.startsWith('messages')) return '${p.messages} пов.';
    if (kind == 'logins_platform' || kind == 'logins_total') {
      final bits = <String>[];
      if (p.today || p.status == 'today') bits.add('today');
      if (p.platform?.isNotEmpty ?? false) bits.add(p.platform!);
      return bits.join(' · ');
    }
    if (kind.startsWith('opens')) {
      final bits = <String>[];
      if (p.platform?.isNotEmpty ?? false) bits.add(p.platform!);
      if (p.createdAt?.isNotEmpty ?? false) bits.add(p.createdAt!);
      return bits.join(' · ');
    }
    if (kind == 'logins_today' && (p.platform?.isNotEmpty ?? false)) {
      return p.platform!;
    }
    if (p.createdAt != null && p.createdAt!.isNotEmpty) return p.createdAt!;
    if (p.lastSeen != null && p.lastSeen!.isNotEmpty) return p.lastSeen!;
    return '';
  }

  Color _genderDot(String gender) {
    if (gender == 'male') return const Color(0xEE1F83FF);
    if (gender == 'female') return const Color(0xFFF9A8D4);
    return const Color(0xFF26B55A);
  }

  Widget _detailBody(String kind) {
    if (_detailLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text('Завантаження...', style: AppText.mutedSmall),
      );
    }
    if (_detailError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(_detailError!, style: AppText.error),
      );
    }
    if (_detail.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text('Порожньо', style: AppText.mutedSmall),
      );
    }
    // Fixed row height + bounded height avoids shrinkWrap measure cost while scrolling.
    const rowExtent = 32.0;
    final height = (_detail.length * rowExtent).clamp(rowExtent, 280.0).toDouble();
    return SizedBox(
      height: height,
      child: ListView.builder(
        itemExtent: rowExtent,
        itemCount: _detail.length,
        padding: EdgeInsets.zero,
        physics: const ClampingScrollPhysics(),
        itemBuilder: (context, i) {
          final p = _detail[i];
          final meta = _meta(p, kind);
          return Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _genderDot(p.gender),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _label(p, kind),
                  style: AppText.bodyBold.copyWith(fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (meta.isNotEmpty) Text(meta, style: AppText.mutedSmall),
            ],
          );
        },
      ),
    );
  }

  String _formatAvg(double n) {
    if (n == n.roundToDouble()) return n.toInt().toString();
    return n.toStringAsFixed(1);
  }

  String _formatBytes(int b) {
    if (b < 0) return '—';
    if (b < 1024) return '$b B';
    if (b < 1024 * 1024) {
      final kb = b / 1024;
      return '${kb < 10 ? kb.toStringAsFixed(1) : kb.toStringAsFixed(0)} KB';
    }
    if (b < 1024 * 1024 * 1024) {
      final mb = b / (1024 * 1024);
      return '${mb < 10 ? mb.toStringAsFixed(2) : mb.toStringAsFixed(1)} MB';
    }
    return '${(b / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Widget _metricRow({
    required String label,
    required String value,
    String? metricKey,
  }) {
    final expandable = metricKey != null;
    final open = expandable && _openKey == metricKey;
    final kind = metricKey?.split('|').first ?? '';
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppText.bodyBold.copyWith(fontSize: 13))),
          Text(
            value,
            style: AppText.h3.copyWith(fontSize: 18, color: kAccentBlue),
          ),
          const SizedBox(width: 8),
          if (expandable)
            AnimatedRotation(
              turns: open ? 0.25 : 0,
              duration: const Duration(milliseconds: 150),
              child: Icon(Icons.chevron_right, size: 18, color: kTextMuted),
            )
          else
            const SizedBox(width: 18),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (expandable)
          InkWell(
            onTap: () => _toggle(metricKey),
            borderRadius: BorderRadius.circular(12),
            child: row,
          )
        else
          row,
        if (open) ...[
          _detailBody(kind),
          const SizedBox(height: 4),
        ],
        Container(height: 1, color: kDivider),
      ],
    );
  }

  Widget _section({String? title, required List<Widget> children}) {
    // Lighter shadow + repaint boundary: NeuCard blur 18×4 tanks scroll FPS.
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
        decoration: neuBox(d: 4, b: 8, radius: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
                child: Text(
                  title.toUpperCase(),
                  style: AppText.mutedSmall.copyWith(
                    fontWeight: FontWeight.w800,
                    color: kAccentBlue,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _stats == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _stats == null) {
      return Center(child: Text(_error!, style: AppText.error));
    }
    final s = _stats;
    if (s == null) return const SizedBox.shrink();

    final random = _section(
      title: 'RANDOM',
      children: [
        _metricRow(
          label: 'random waiting',
          value: '${s.randomWaiting}',
          metricKey: 'random_waiting',
        ),
        _metricRow(
          label: 'random online now',
          value: '${s.randomOnlineNow}',
          metricKey: 'random_online',
        ),
      ],
    );
    final registered = _section(
      title: 'REGISTERED',
      children: [
        _metricRow(label: 'online', value: '${s.onlineNow}', metricKey: 'online'),
        _metricRow(
          label: 'registered today',
          value: '${s.regToday}',
          metricKey: 'registrations_today',
        ),
        _metricRow(
          label: 'registered total',
          value: '${s.regTotal}',
          metricKey: 'registrations_total',
        ),
        _metricRow(
          label: 'opens today',
          value: '${s.opensToday}',
          metricKey: 'opens_today',
        ),
        _metricRow(
          label: 'opens total',
          value: '${s.opensTotal}',
          metricKey: 'opens_total',
        ),
      ],
    );
    final messages = _section(
      title: 'MESSAGES',
      children: [
        _metricRow(
          label: 'messages today',
          value: '${s.msgToday}',
          metricKey: 'messages_today',
        ),
        _metricRow(
          label: 'messages total',
          value: '${s.msgTotal}',
          metricKey: 'messages_total',
        ),
        _metricRow(
          label: 'messages avg/day',
          value: _formatAvg(s.msgAvgDay),
        ),
        _metricRow(
          label: 'messages avg/month',
          value: _formatAvg(s.msgAvgMonth),
        ),
        _metricRow(
          label: 'messages size today',
          value: _formatBytes(s.msgBytesToday),
        ),
        _metricRow(
          label: 'messages size total',
          value: _formatBytes(s.msgBytesTotal),
        ),
      ],
    );
    final platforms = _section(
      title: 'PLATFORMS (SINCE TRACKING / TODAY)',
      children: [
        for (final p in _platformOrder)
          _metricRow(
            label: p.$2,
            value: '${s.loginsTotal[p.$1] ?? 0} / ${s.loginsToday[p.$1] ?? 0}',
            metricKey: 'logins_platform|${p.$1}',
          ),
      ],
    );

    return RefreshIndicator(
      onRefresh: () => _load(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        addAutomaticKeepAlives: false,
        children: [
          random,
          const SizedBox(height: 22),
          registered,
          const SizedBox(height: 22),
          messages,
          const SizedBox(height: 22),
          platforms,
        ],
      ),
    );
  }
}
