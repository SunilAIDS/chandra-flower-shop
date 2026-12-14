class AdminStats {
  final int totalSales;
  final double totalRevenue;
  final int pendingOrders;

  AdminStats({
    required this.totalSales,
    required this.totalRevenue,
    this.pendingOrders = 0,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      totalSales: (json['totalSales'] ?? json['total_sales'] ?? 0).toInt(),
      totalRevenue: (json['totalRevenue'] ?? json['total_revenue'] ?? 0).toDouble(),
      pendingOrders: (json['pendingOrders'] ?? json['pending_orders'] ?? 0).toInt(),
    );
  }
}
