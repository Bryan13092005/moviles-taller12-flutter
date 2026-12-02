import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Registro inmutable de una operación completada en la calculadora.
@immutable
class CalculationHistoryEntry {
  const CalculationHistoryEntry({
    required this.expression,
    required this.result,
  });

  final String expression;
  final String result;
}

/// Panel deslizable (Bottom Sheet) estilizado como registro de instrumento
/// para consultar y reutilizar resultados recientes.
class HistoryBottomSheet extends StatelessWidget {
  const HistoryBottomSheet({
    super.key,
    required this.entries,
    required this.onSelectResult,
    required this.onClearHistory,
  });

  final List<CalculationHistoryEntry> entries;
  final ValueChanged<String> onSelectResult;
  final VoidCallback onClearHistory;

  static Future<void> show(
    BuildContext context, {
    required List<CalculationHistoryEntry> entries,
    required ValueChanged<String> onSelectResult,
    required VoidCallback onClearHistory,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.forestGreenDeep.withValues(alpha: 0.45),
      builder: (sheetContext) {
        return HistoryBottomSheet(
          entries: entries,
          onSelectResult: (value) {
            HapticFeedback.selectionClick();
            Navigator.of(sheetContext).pop();
            onSelectResult(value);
          },
          onClearHistory: () {
            HapticFeedback.lightImpact();
            onClearHistory();
            Navigator.of(sheetContext).pop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.68;
    final hasEntries = entries.isNotEmpty;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight, minHeight: 220),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.offWhite,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppTokens.sheetRadius),
            ),
            border: Border.fromBorderSide(
              BorderSide(
                color: AppColors.forestGreen,
                width: AppTokens.borderPrecision,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              // Tirador geométrico superior
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderCrisp,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.35,
                  child: Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: hasEntries
                                      ? AppColors.sunYellow
                                      : AppColors.borderCrisp,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.forestGreen,
                                    width: 1,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'HISTORIAL // REG',
                                maxLines: 1,
                                style: AppTextStyles.chassisHeader,
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: hasEntries
                                      ? AppColors.sunYellow
                                      : AppColors.secondaryKeySurface,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: AppColors.forestGreen,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  entries.length.toString().padLeft(2, '0'),
                                  style: AppTextStyles.telemetryLabel.copyWith(
                                    color: AppColors.forestGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (hasEntries)
                        TextButton(
                          key: const Key('history_clear_button'),
                          onPressed: onClearHistory,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.forestGreen,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            minimumSize: const Size(40, 36),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'LIMPIAR',
                            style: AppTextStyles.telemetryLabel.copyWith(
                              color: AppColors.forestGreen,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      IconButton(
                        tooltip: 'Cerrar historial',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.forestGreen,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1, color: AppColors.borderSubtle),
              if (!hasEntries)
                const _EmptyHistoryState()
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final regNumber =
                          (entries.length - index).toString().padLeft(2, '0');
                      return _HistoryEntryTile(
                        regNumber: regNumber,
                        entry: entry,
                        onTap: () => onSelectResult(entry.result),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryEntryTile extends StatelessWidget {
  const _HistoryEntryTile({
    required this.regNumber,
    required this.entry,
    required this.onTap,
  });

  final String regNumber;
  final CalculationHistoryEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.secondaryKeySurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.borderSubtle,
              width: AppTokens.borderSubtle,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.offWhite,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppColors.borderSubtle,
                    width: 1,
                  ),
                ),
                child: Text(
                  regNumber,
                  style: AppTextStyles.telemetryLabel.copyWith(
                    color: AppColors.forestGreenSecondary,
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      entry.expression,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: AppTextStyles.historyExpression,
                    ),
                    const SizedBox(height: 2),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          entry.result,
                          maxLines: 1,
                          style: AppTextStyles.historyResult,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.north_west_rounded,
                size: 16,
                color: AppColors.forestGreenSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.secondaryKeySurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.borderSubtle,
                width: AppTokens.borderSubtle,
              ),
            ),
            child: const Icon(
              Icons.history_rounded,
              color: AppColors.forestGreen,
              size: 22,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'SIN REGISTROS RECIENTES',
            textAlign: TextAlign.center,
            style: AppTextStyles.chassisHeader,
          ),
          const SizedBox(height: 6),
          const Text(
            'Pulsa = para guardar operaciones y reutilizar resultados.',
            textAlign: TextAlign.center,
            style: AppTextStyles.historyExpression,
          ),
        ],
      ),
    );
  }
}
