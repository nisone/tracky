class DashboardStats {
  final int devicesChargingNow;
  final int devicesCompletedToday;
  final double revenueToday;
  final double revenueThisWeek;
  final List<DailyRevenue> weeklyRevenue;
  final List<HourlyCount> busyHours;

  DashboardStats({
    required this.devicesChargingNow,
    required this.devicesCompletedToday,
    required this.revenueToday,
    required this.revenueThisWeek,
    required this.weeklyRevenue,
    required this.busyHours,
  });
}

class DailyRevenue {
  final DateTime date;
  final double revenue;
  final int count;

  DailyRevenue({
    required this.date,
    required this.revenue,
    required this.count,
  });
}

class HourlyCount {
  final int hour;
  final int count;

  HourlyCount({required this.hour, required this.count});
}
