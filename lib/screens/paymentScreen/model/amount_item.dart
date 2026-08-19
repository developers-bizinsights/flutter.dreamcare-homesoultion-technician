class AmountItem {
  final String title;
  final String value;

  const AmountItem({
    this.title = '',
    this.value = '',
  });

  AmountItem copyWith({
    String? title,
    String? value,
  }) {
    return AmountItem(
      title: title ?? this.title,
      value: value ?? this.value,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "title": title,
      "value": int.tryParse(value) ?? 0,
    };
  }
}