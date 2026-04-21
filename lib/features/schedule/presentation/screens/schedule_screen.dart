import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  // Calendar State
  DateTime _currentMonth = DateTime.now();
  
  // Set of dates the user attended (stored as YYYY-MM-DD strings for simplicity)
  final Set<String> _attendedDates = {
    DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 1))),
    DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 2))),
    DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 4))),
  };

  // Weekly Split State
  final List<Map<String, dynamic>> _schedule = [
    {'day': 'Monday', 'title': 'Push Day A', 'time': '07:00 AM', 'completed': true},
    {'day': 'Tuesday', 'title': 'Pull Day A', 'time': '07:00 AM', 'completed': true},
    {'day': 'Wednesday', 'title': 'Rest & Recovery', 'time': 'All Day', 'completed': false},
    {'day': 'Thursday', 'title': 'Leg Day', 'time': '06:30 AM', 'completed': false},
    {'day': 'Friday', 'title': 'Push Day B', 'time': '07:00 AM', 'completed': false},
    {'day': 'Saturday', 'title': 'Pull Day B', 'time': '09:00 AM', 'completed': false},
    {'day': 'Sunday', 'title': 'Active Rest (Cardio)', 'time': '10:00 AM', 'completed': false},
  ];

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
    });
  }

  void _toggleAttendance(DateTime date) {
    if (date.isAfter(DateTime.now())) {
      // Don't allow marking future dates
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot mark future dates!'), duration: Duration(seconds: 1)),
      );
      return;
    }
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    setState(() {
      if (_attendedDates.contains(dateStr)) {
        _attendedDates.remove(dateStr);
      } else {
        _attendedDates.add(dateStr);
      }
    });
  }

  void _toggleScheduleCompetion(int index) {
    setState(() {
      _schedule[index]['completed'] = !(_schedule[index]['completed'] as bool);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080813),
      appBar: AppBar(
        title: const Text('Schedule & Attendance', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── CALENDAR WIDGET ──────────────────────────────────────
              const Text('Monthly Attendance', 
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              _buildPremiumCalendar(),

              const SizedBox(height: 32),

              // ── MY ROUTINE ──────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('My Weekly Split', 
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit_calendar_rounded, size: 16, color: AppColors.primary),
                    label: const Text('Edit Split', style: TextStyle(color: AppColors.primary, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              ..._schedule.asMap().entries.map((e) {
                final i = e.key;
                final session = e.value;
                final isRest = session['title'].contains('Rest');
                final isCompleted = session['completed'] as bool;
                
                return GestureDetector(
                  onTap: () => _toggleScheduleCompetion(i),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isRest ? Colors.white.withOpacity(0.02) : const Color(0xFF141428),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: isRest 
                              ? Colors.transparent 
                              : isCompleted
                                  ? AppColors.primary.withOpacity(0.4)
                                  : AppColors.primary.withOpacity(0.05)),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 45,
                          child: Text(
                            session['day'].substring(0, 3).toUpperCase(),
                            style: TextStyle(
                                color: isRest ? Colors.white30 : (isCompleted ? AppColors.primary : Colors.white70),
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                                letterSpacing: 1),
                          ),
                        ),
                        Container(width: 1, height: 24, color: Colors.white12),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(session['title'],
                                  style: TextStyle(
                                      decoration: isCompleted && !isRest ? TextDecoration.lineThrough : null,
                                      color: isRest 
                                          ? Colors.white54 
                                          : (isCompleted ? Colors.white60 : Colors.white),
                                      fontWeight: FontWeight.bold)),
                              Text(session['time'],
                                  style: const TextStyle(color: Colors.white38, fontSize: 12)),
                            ],
                          ),
                        ),
                        if (!isRest)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: isCompleted ? AppColors.primary : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isCompleted ? AppColors.primary : Colors.white30,
                                width: 2,
                              ),
                            ),
                            child: isCompleted
                                ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                                : null,
                          )
                      ],
                    ),
                  ),
                ).animate(delay: (100 + i * 50).ms).fadeIn(duration: 300.ms).slideX(begin: 0.1, end: 0);
              }),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('AI Schedule builder coming soon!')),
          );
        },
        icon: const Icon(Icons.auto_awesome, color: Colors.white),
        label: const Text('Generate with AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // ── PREMIUM MONTHLY CALENDAR BUiLDER ─────────────────────────────────────
  
  Widget _buildPremiumCalendar() {
    final monthName = DateFormat('MMMM yyyy').format(_currentMonth);
    
    // Calculate days for the grid
    final firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month);
    
    // Weekday of the first day (1=Monday, 7=Sunday).
    // Let's make Monday the first column (index 0).
    int firstWeekDayIndex = firstDayOfMonth.weekday - 1; 

    // Total cells needed (padding empty cells + days in month)
    final totalCells = firstWeekDayIndex + daysInMonth;
    final totalRows = (totalCells / 7).ceil();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141428),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 20,
            spreadRadius: -5,
          )
        ],
      ),
      child: Column(
        children: [
          // Header: <  Month Year  >
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded, color: Colors.white70),
                onPressed: _previousMonth,
              ),
              Text(
                monthName,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded, color: Colors.white70),
                onPressed: _nextMonth,
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Days of week header (Mon, Tue, Wed...)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']
                .map((d) => SizedBox(
                      width: 32,
                      child: Center(
                        child: Text(d, style: const TextStyle(color: Colors.white38, fontSize: 13, fontWeight: FontWeight.bold)),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          
          // Grid
          ...List.generate(totalRows, (row) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(7, (col) {
                  final cellIndex = row * 7 + col;
                  final dayNumber = cellIndex - firstWeekDayIndex + 1;
                  
                  // Empty cell before month starts or after it ends
                  if (dayNumber < 1 || dayNumber > daysInMonth) {
                    return const SizedBox(width: 36, height: 36);
                  }

                  final dateStr = DateFormat('yyyy-MM-dd').format(DateTime(_currentMonth.year, _currentMonth.month, dayNumber));
                  final isAttended = _attendedDates.contains(dateStr);
                  final isToday = dateStr == DateFormat('yyyy-MM-dd').format(DateTime.now());
                  final isFuture = DateTime(_currentMonth.year, _currentMonth.month, dayNumber).isAfter(DateTime.now());
                  
                  return GestureDetector(
                    onTap: () => _toggleAttendance(DateTime(_currentMonth.year, _currentMonth.month, dayNumber)),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isAttended 
                            ? AppColors.primary.withOpacity(0.2) 
                            : isToday 
                                ? Colors.white.withOpacity(0.1) 
                                : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isAttended 
                              ? AppColors.primary
                              : isToday 
                                  ? Colors.white54
                                  : Colors.transparent,
                          width: isToday && !isAttended ? 1 : 2,
                        ),
                        boxShadow: isAttended ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            spreadRadius: -2,
                          )
                        ] : [],
                      ),
                      child: Center(
                        child: isAttended
                            ? const Text('🔥', style: TextStyle(fontSize: 16))
                            : Text(
                                dayNumber.toString(),
                                style: TextStyle(
                                  color: isFuture 
                                      ? Colors.white24 
                                      : isToday ? Colors.white : Colors.white70,
                                  fontWeight: isToday || isAttended ? FontWeight.bold : FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                    ).animate(target: isAttended ? 1 : 0).scale(begin: const Offset(1,1), end: const Offset(1.1, 1.1), duration: 200.ms),
                  );
                }),
              ),
            );
          }),

          const SizedBox(height: 12),
          // Total days badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_fire_department_rounded, color: AppColors.primary, size: 16),
                const SizedBox(width: 6),
                Text(
                  '${_attendedDates.length} Workouts Attended',
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.05, end: 0);
  }
}
