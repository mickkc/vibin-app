class TroubleshootingCheck {
  final String id;
  String state;
  final String name;
  String message;

  TroubleshootingCheck({
    required this.id,
    required this.state,
    required this.name,
    required this.message
  });

  factory TroubleshootingCheck.fromJson(Map<String, dynamic> json) {
    return TroubleshootingCheck(
      id: json['id'],
      state: json['state'],
      name: json['name'],
      message: json['message']
    );
  }
}