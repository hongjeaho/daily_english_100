import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:daily_english_100/services/statistics_service.dart';

/// 학습 통계 화면
///
/// 사용자의 학습 통계를 시각적으로 보여주는 화면
/// - 주간 학습 진도 차트
/// - 전체 학습 통계
/// - 퀴즈 성능 분석
/// - 학습 연속 일수
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  bool _isLoading = true;
  LearningStats? _learningStats;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  /// 통계 데이터 로드
  Future<void> _loadStatistics() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final statisticsService = context.read<StatisticsService>();
      final stats = await statisticsService.getLearningStats();

      if (mounted) {
        setState(() {
          _learningStats = stats;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = '통계 데이터를 불러오는데 실패했습니다: $e';
          _isLoading = false;
        });
      }
    }
  }

  /// 새로고침
  Future<void> _refresh() async {
    await _loadStatistics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '학습 통계',
          style: GoogleFonts.notoSansKr(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
            tooltip: '새로고침',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.notoSansKr(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _refresh,
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      );
    }

    if (_learningStats == null) {
      return Center(
        child: Text(
          '통계 데이터가 없습니다',
          style: GoogleFonts.notoSansKr(fontSize: 16),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOverviewCards(),
                const SizedBox(height: 24),
                _buildWeeklyProgressChart(),
                const SizedBox(height: 24),
                _buildQuizPerformanceChart(),
                const SizedBox(height: 24),
                _buildDetailedStats(),
              ],
            );
          },
        ),
      ),
    );
  }

  /// 개요 카드 위젯
  Widget _buildOverviewCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '학습 요약',
          style: GoogleFonts.notoSansKr(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                '암기 단어',
                '${_learningStats!.totalMemorized}/100',
                Icons.book,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                '연속 일수',
                '${_learningStats!.streakDays}일',
                Icons.local_fire_department,
                Colors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                '주간 학습',
                '${_learningStats!.weeklyTotal}단어',
                Icons.calendar_today,
                Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                '퀴즈 평균',
                '${_learningStats!.averageQuizScore.toStringAsFixed(1)}%',
                Icons.quiz,
                Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 통계 카드 위젯
  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.notoSansKr(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.notoSansKr(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// 주간 학습 진도 차트
  Widget _buildWeeklyProgressChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '주간 학습 현황',
          style: GoogleFonts.notoSansKr(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SizedBox(
            height: 180,
            child: _buildWeeklyBarChart(),
          ),
        ),
      ],
    );
  }

  /// 주간 막대 차트
  Widget _buildWeeklyBarChart() {
    final weeklyData = _learningStats!.weeklyProgress;
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayNames = ['월', '화', '수', '목', '금', '토', '일'];

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: weeklyData.values.isEmpty
            ? 10
            : (weeklyData.values.reduce((a, b) => a > b ? a : b) * 1.2).ceil().toDouble(),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => Colors.blueGrey,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final day = days[group.x.toInt()];
              final value = weeklyData[day] ?? 0;
              return BarTooltipItem(
                '$value단어',
                GoogleFonts.notoSansKr(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: const AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: _bottomTitleWidget,
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: _leftTitleWidget,
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        barGroups: days.asMap().entries.map((entry) {
          final index = entry.key;
          final day = entry.value;
          final value = weeklyData[day]?.toDouble() ?? 0.0;

          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: value,
                color: Colors.blue,
                width: 16,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  static Widget _bottomTitleWidget(double value, TitleMeta meta) {
    const style = TextStyle(fontSize: 12, color: Colors.grey);
    final dayNames = ['월', '화', '수', '목', '금', '토', '일'];
    final index = value.toInt();

    if (index >= 0 && index < dayNames.length) {
      return Text(dayNames[index], style: style);
    }
    return const Text('');
  }

  static Widget _leftTitleWidget(double value, TitleMeta meta) {
    const style = TextStyle(fontSize: 10, color: Colors.grey);
    return Text(value.toInt().toString(), style: style);
  }

  /// 퀴즈 성능 차트
  Widget _buildQuizPerformanceChart() {
    if (_learningStats!.totalQuizzes == 0) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '퀴즈 성능 분석',
          style: GoogleFonts.notoSansKr(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildPerformanceItem('완벽', _learningStats!.perfectQuizzes, Colors.green),
                  _buildPerformanceItem('좋음', _learningStats!.goodQuizzes, Colors.blue),
                  _buildPerformanceItem('보통', _learningStats!.averageQuizzes, Colors.orange),
                  _buildPerformanceItem('부족', _learningStats!.poorQuizzes, Colors.red),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 180,
                child: _buildPerformancePieChart(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 성능 항목 위젯
  Widget _buildPerformanceItem(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.notoSansKr(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          count.toString(),
          style: GoogleFonts.notoSansKr(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  /// 성능 파이 차트
  Widget _buildPerformancePieChart() {
    final data = [
      {'label': '완벽', 'value': _learningStats!.perfectQuizzes, 'color': Colors.green},
      {'label': '좋음', 'value': _learningStats!.goodQuizzes, 'color': Colors.blue},
      {'label': '보통', 'value': _learningStats!.averageQuizzes, 'color': Colors.orange},
      {'label': '부족', 'value': _learningStats!.poorQuizzes, 'color': Colors.red},
    ];

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 60,
        sections: data
            .where((item) => (item['value'] as int) > 0)
            .map((item) {
          final value = item['value'] as int;
          final color = item['color'] as Color;
          final label = item['label'] as String;

          return PieChartSectionData(
            color: color,
            value: value.toDouble(),
            title: '$label\n$value',
            radius: 50,
            titleStyle: GoogleFonts.notoSansKr(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 상세 통계
  Widget _buildDetailedStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '상세 통계',
          style: GoogleFonts.notoSansKr(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildDetailedStatRow('전체 진도율', '${_learningStats!.progressPercentage.toStringAsFixed(1)}%'),
              const Divider(height: 24),
              _buildDetailedStatRow('총 퀴즈 횟수', '${_learningStats!.totalQuizzes}회'),
              const Divider(height: 24),
              _buildDetailedStatRow('최고 점수', '${_learningStats!.bestQuizScore}점'),
              _buildDetailedStatRow('최저 점수', '${_learningStats!.worstQuizScore}점'),
              const Divider(height: 24),
              _buildDetailedStatRow('평균 퀴즈 시간', '${_learningStats!.averageQuizTime}초'),
            ],
          ),
        ),
      ],
    );
  }

  /// 상세 통계 행
  Widget _buildDetailedStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.notoSansKr(
              fontSize: 16,
              color: Colors.grey[700],
            ),
          ),
          Text(
            value,
            style: GoogleFonts.notoSansKr(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}