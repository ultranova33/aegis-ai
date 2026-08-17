class FaultModel {
  final String fault; // LOCAL_WIFI, DNS, BUFFERBLOAT, WAN, INTERNET_REACHABILITY
  final int confidence;
  final bool canRemediateLocally;
  final List<String> evidence;
  final String guidedAction;
  final String actionButton;

  FaultModel({
    required this.fault,
    required this.confidence,
    required this.canRemediateLocally,
    required this.evidence,
    required this.guidedAction,
    required this.actionButton,
  });

  factory FaultModel.fromJson(Map<String, dynamic> json) {
    return FaultModel(
      fault: json['fault'] ?? 'INTERNET_REACHABILITY',
      confidence: json['confidence'] ?? 80,
      canRemediateLocally: json['can_remediate_locally'] ?? false,
      evidence: List<String>.from(json['evidence'] ?? []),
      guidedAction: json['guided_action'] ?? 'Check your connection.',
      actionButton: json['action_button'] ?? 'Verify Connection',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fault': fault,
      'confidence': confidence,
      'can_remediate_locally': canRemediateLocally,
      'evidence': evidence,
      'guided_action': guidedAction,
      'action_button': actionButton,
    };
  }
}
