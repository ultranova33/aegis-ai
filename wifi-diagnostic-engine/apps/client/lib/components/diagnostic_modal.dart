// ignore_for_file: prefer_const_constructors
import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/aegis_theme.dart';
import 'aegis_buttons.dart';

class DiagnosticModal extends StatefulWidget {
  final VoidCallback onComplete;

  const DiagnosticModal({
    super.key,
    required this.onComplete,
  });

  static Future<void> show(BuildContext context, {required VoidCallback onComplete}) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (context) => DiagnosticModal(onComplete: onComplete),
    );
  }

  @override
  State<DiagnosticModal> createState() => _DiagnosticModalState();
}

class _DiagnosticModalState extends State<DiagnosticModal> {
  int _currentStepIndex = 0;
  bool _isFinished = false;

  final List<String> _steps = [
    'Checking local Wi-Fi & gateway connection',
    'Measuring ICMP round-trip latency',
    'Testing DNS resolution & query times',
    'Testing HTTP connectivity & probe rates',
    'Measuring packet loss & jitter distribution',
    'Evaluating bufferbloat & queue pressure',
  ];

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startDiagnosticSequence();
  }

  void _startDiagnosticSequence() {
    _timer = Timer.periodic(const Duration(milliseconds: 600), (timer) {
      if (!mounted) return;
      if (_currentStepIndex < _steps.length - 1) {
        setState(() {
          _currentStepIndex++;
        });
      } else {
        _timer?.cancel();
        setState(() {
          _isFinished = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Container(
        width: 540,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AegisColors.surfaceCard, // #111827
          borderRadius: BorderRadius.circular(8), // 8px rounded-lg
          border: Border.all(color: AegisColors.borderMedium), // #334155
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modal Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AegisColors.cyanGlow,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AegisColors.accentPrimary.withValues(alpha: 0.3)),
                  ),
                  child: const Icon(Icons.bolt, color: AegisColors.accentPrimary, size: 20),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isFinished ? 'DIAGNOSTIC COMPLETE' : 'RUNNING NETWORK DIAGNOSTIC',
                      style: AegisTypography.eyebrow,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _isFinished
                          ? 'All automated probes completed successfully'
                          : 'Aegis telemetry engine active',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AegisColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Step List
            ...List.generate(_steps.length, (index) {
              final isCompleted = index < _currentStepIndex || _isFinished;
              final isCurrent = index == _currentStepIndex && !_isFinished;

              Color stepColor;
              IconData stepIcon;

              if (isCompleted) {
                stepColor = AegisColors.emerald;
                stepIcon = Icons.check_circle;
              } else if (isCurrent) {
                stepColor = AegisColors.accentPrimary;
                stepIcon = Icons.radio_button_checked;
              } else {
                stepColor = AegisColors.textMuted;
                stepIcon = Icons.radio_button_unchecked;
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Text(
                      '0${index + 1}',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: isCompleted || isCurrent ? AegisColors.textPrimary : AegisColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _steps[index],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                          color: isCompleted
                              ? AegisColors.textPrimary
                              : (isCurrent ? AegisColors.accentPrimary : AegisColors.textMuted),
                        ),
                      ),
                    ),
                    Icon(stepIcon, size: 16, color: stepColor),
                  ],
                ),
              );
            }),
            const SizedBox(height: 20),

            // Bottom Action Bar
            if (_isFinished)
              SizedBox(
                width: double.infinity,
                child: AegisButton(
                  label: 'View Diagnostic Results →',
                  variant: AegisButtonVariant.primary,
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onComplete();
                  },
                ),
              )
            else
              Row(
                children: [
                  const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AegisColors.accentPrimary),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Executing deep telemetry probes...',
                    style: AegisTypography.metadata.copyWith(color: AegisColors.accentPrimary),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
