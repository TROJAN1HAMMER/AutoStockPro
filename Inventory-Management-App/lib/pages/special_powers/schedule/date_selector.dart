part of 'schedule_page.dart';

class DateSelector extends StatefulWidget {
  final String selectedDate;
  final Function(String) onDateChanged;

  const DateSelector({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
  });

  @override
  DateSelectorState createState() => DateSelectorState();
}

class DateSelectorState extends State<DateSelector> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<DateTime> _dates;
  final int _daysBeforeAfter = 50;

  @override
  void initState() {
    super.initState();
    _initDates();
    _tabController = TabController(
      length: _dates.length,
      vsync: this,
      initialIndex: _daysBeforeAfter,
    );
    _tabController.addListener(_handleTabSelection);
    WidgetsBinding.instance.addPostFrameCallback((_) {
    });
  }

  void _initDates() {
    final today = DateTime.now();
    _dates = List.generate(
      _daysBeforeAfter * 2 + 1,
      (index) => today.subtract(Duration(days: _daysBeforeAfter - index)),
    );
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging) {
      final selectedDate = DateFormat('yyyy-MM-dd').format(_dates[_tabController.index]);
      widget.onDateChanged(selectedDate);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildTabBar(),
      ],
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0, duration: 300.ms);
  }

  Widget _buildTabBar() {
    return SizedBox(
      height: 50,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.center,
        tabs: _dates.map((date) {
          return Tab(
            child: Text(
              DateFormat('MMM d').format(date),
              style: TextStyle(
                color: date.isAtSameMomentAs(DateTime.parse(widget.selectedDate))
                    ? Theme.of(context).primaryColor
                    : null,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
