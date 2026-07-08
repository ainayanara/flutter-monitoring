import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/kalender.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import 'kalender_form.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/page_label.dart';
import '../../widgets/bottom_nav_wrapper.dart';

class KalenderScreen extends StatefulWidget {
  final bool showBack;
  const KalenderScreen({super.key, required this.showBack});

  @override
  State<KalenderScreen> createState() => _KalenderScreenState();
}

class _KalenderScreenState extends State<KalenderScreen> {
  final ApiService api = ApiService();

  DateTime _focusedMonth = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  Map<DateTime, List<KalenderModel>> _events = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  DateTime _dKey(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final raw = await api.getKalenderFiltered(
        bulan: _focusedMonth.month,
        tahun: _focusedMonth.year,
      );
      final list =
          raw
              .map((e) => KalenderModel.fromJson(e as Map<String, dynamic>))
              .toList();

      final Map<DateTime, List<KalenderModel>> map = {};
      for (final k in list) {
        for (final day in k.rentangTanggal) {
          final key = _dKey(day);
          map.putIfAbsent(key, () => []).add(k);
        }
      }

      setState(() {
        _events = map;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  List<KalenderModel> _eventsForDay(DateTime day) => _events[_dKey(day)] ?? [];

  // ✅ PAKAI APPCONSTANTS
  Color _colorFor(KalenderModel k) =>
      k.isKelompok ? AppConstants.greenDark : AppConstants.greenPale;

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _eventsForDay(_selectedDay)
      ..sort((a, b) => a.namaKegiatan.compareTo(b.namaKegiatan));

    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(
        title: 'Kalender Budidaya',
        showBack: widget.showBack,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const KalenderForm()),
          );
          if (added == true) _load();
        },
        backgroundColor: AppConstants.greenMain,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          const PageLabel(title: 'Kalender Budidaya'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const Text(
              '📅 Selalu periksa tanggal untuk monitor budidaya',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppConstants.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          Expanded(
            child:
                _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? Center(child: Text('Error: $_error'))
                    : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(AppConstants.paddingPage),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppConstants.greenMain,
                                  AppConstants.greenDark,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusCard,
                              ),
                            ),
                            child: TableCalendar<KalenderModel>(
                              firstDay: DateTime(2023, 1, 1),
                              lastDay: DateTime(2030, 12, 31),
                              focusedDay: _focusedMonth,
                              selectedDayPredicate:
                                  (d) => isSameDay(d, _selectedDay),
                              eventLoader: _eventsForDay,
                              onDaySelected: (selected, focused) {
                                setState(() {
                                  _selectedDay = selected;
                                  _focusedMonth = focused;
                                });
                              },
                              onPageChanged: (focused) {
                                _focusedMonth = focused;
                                _load();
                              },
                              calendarFormat: CalendarFormat.month,
                              headerStyle: const HeaderStyle(
                                formatButtonVisible: false,
                                titleCentered: true,
                                titleTextStyle: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                                leftChevronIcon: Icon(
                                  Icons.chevron_left,
                                  color: Colors.white,
                                ),
                                rightChevronIcon: Icon(
                                  Icons.chevron_right,
                                  color: Colors.white,
                                ),
                              ),
                              daysOfWeekStyle: const DaysOfWeekStyle(
                                weekdayStyle: TextStyle(color: Colors.white70),
                                weekendStyle: TextStyle(color: Colors.white70),
                              ),
                              calendarStyle: const CalendarStyle(
                                defaultTextStyle: TextStyle(
                                  color: Colors.white,
                                ),
                                weekendTextStyle: TextStyle(
                                  color: Colors.white,
                                ),
                                outsideTextStyle: TextStyle(
                                  color: Colors.white38,
                                ),
                                todayDecoration: BoxDecoration(
                                  color: Colors.white24,
                                  shape: BoxShape.circle,
                                ),
                                selectedDecoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                selectedTextStyle: TextStyle(
                                  color: AppConstants.greenDark,
                                ),
                              ),
                              calendarBuilders: CalendarBuilders(
                                markerBuilder: (context, day, events) {
                                  if (events.isEmpty) return null;
                                  final hasKelompok = events.any(
                                    (e) => e.isKelompok,
                                  );
                                  final hasIndividu = events.any(
                                    (e) => !e.isKelompok,
                                  );
                                  return Positioned(
                                    bottom: 2,
                                    child: Row(
                                      children: [
                                        if (hasKelompok)
                                          _dot(AppConstants.greenDark),
                                        if (hasIndividu)
                                          _dot(AppConstants.greenPale),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _legend(),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(
                              AppConstants.paddingCard,
                            ),
                            decoration: BoxDecoration(
                              color: AppConstants.greenAccent.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusCard,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Center(
                                  child: Text(
                                    '📋 Detail Jadwal',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppConstants.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                if (selectedEvents.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    child: Center(
                                      child: Text(
                                        'Tidak ada jadwal di tanggal ini',
                                        style: TextStyle(
                                          color: AppConstants.textSecondary,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  ...selectedEvents.map(
                                    (k) => _jadwalCard(k, _selectedDay),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
          ),
        ],
      ),
      // bottomNavigationBar: const BottomNavWrapper(currentIndex: 1),
    );
  }

  Widget _dot(Color c) => Container(
    width: 6,
    height: 6,
    margin: const EdgeInsets.symmetric(horizontal: 1),
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );

  Widget _legend() => Row(
    children: [
      _dot(AppConstants.greenDark),
      const SizedBox(width: 4),
      const Text('Lahan Kelompok', style: TextStyle(fontSize: 12)),
      const SizedBox(width: 16),
      _dot(AppConstants.greenPale),
      const SizedBox(width: 4),
      const Text('Lahan Individu', style: TextStyle(fontSize: 12)),
    ],
  );

  Widget _jadwalCard(KalenderModel k, DateTime tanggal) {
    final status = k.statusUntukTanggal(tanggal);
    final color = _colorFor(k);

    // ✅ PAKAI APPCONSTANTS
    String statusLabel;
    Color statusColor;
    switch (status) {
      case 'berjalan':
        statusLabel = '🟢 Berjalan';
        statusColor = AppConstants.successGreen;
        break;
      case 'selesai':
        statusLabel = '✅ Selesai';
        statusColor = AppConstants.textSecondary;
        break;
      default:
        statusLabel = '⏳ Akan Datang';
        statusColor = AppConstants.yellow;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('📌 ${k.namaKegiatan} • Status: $status'),
                backgroundColor: AppConstants.greenMain,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        k.namaKegiatan,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tahapan: ${k.namaTahapan}\n'
                        'Komoditas: ${k.komoditas ?? '-'}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${tanggal.day}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _bulanSingkat(tanggal),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _bulanSingkat(DateTime d) {
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${bulan[d.month - 1]} ${d.year}';
  }
}
