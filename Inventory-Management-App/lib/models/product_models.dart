class Product {
  final int id;
  final String name;
  final int quantity;
  final String metric;
  int? usage;
  final String usageMetric;
  final List<StockDetail>? stockDetails;

  Product({
    required this.id,
    required this.name,
    required this.quantity,
    required this.metric,
    this.usage,
    required this.usageMetric,
    this.stockDetails,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      quantity: json['quantity'],
      metric: json['quantity_metric'],
      usage: json['usage'],
      usageMetric: json['usage_metric'],
      stockDetails: json['stock_details'] != null
        ? (json['stock_details'] as List)
            .map((item) => StockDetail.fromJson(item))
            .toList()
        : [],
    );
  }
}

class StockDetail {
  final String stage;
  final int count;

  StockDetail({
    required this.stage,
    required this.count,
  });

  factory StockDetail.fromJson(Map<String, dynamic> json) {
    return StockDetail(
      stage: json['stage'],
      count: json['count'],
    );
  }
}
