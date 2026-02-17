import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mubassat_law/config/theme.dart';
import 'package:mubassat_law/config/api_config.dart';
import 'package:mubassat_law/providers/chat_provider.dart';

class ModelSelector extends StatelessWidget {
  const ModelSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chat, _) {
        final model = chat.currentModelInfo;
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            _showModelPicker(context, chat);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.surface2Dark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderDark),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: AppTheme.primaryGreen.withOpacity(0.7),
                  size: 13,
                ),
                const SizedBox(width: 5),
                Text(
                  model['name'] as String? ?? 'GPT-5.2',
                  style: GoogleFonts.tajawal(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 3),
                Icon(
                  Icons.unfold_more_rounded,
                  color: Colors.white.withOpacity(0.2),
                  size: 14,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showModelPicker(BuildContext context, ChatProvider chat) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: AppTheme.surface1Dark,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
            border: Border.all(color: AppTheme.borderDark),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(top: 12, bottom: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Title
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.smart_toy_outlined,
                      color: AppTheme.primaryGreen,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'اختر النموذج',
                      style: GoogleFonts.tajawal(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(color: AppTheme.borderDark.withOpacity(0.5), height: 1),
              const SizedBox(height: 8),
              // Models
              ...ApiConfig.models.map((model) {
                final isSelected = model['id'] == chat.selectedModel;
                final tier = model['tier'] as String? ?? 'standard';
                final tierColor = AppTheme.tierColor(tier);

                return Material(
                  color: isSelected
                      ? AppTheme.primaryGreen.withOpacity(0.06)
                      : Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      chat.setModel(model['id'] as String);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          // Model icon
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primaryGreen.withOpacity(0.12)
                                  : AppTheme.surface2Dark,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.primaryGreen.withOpacity(0.25)
                                    : AppTheme.borderDark,
                              ),
                            ),
                            child: Icon(
                              _getModelIcon(
                                  model['icon'] as String? ?? 'auto_awesome'),
                              color: isSelected
                                  ? AppTheme.primaryGreen
                                  : Colors.white.withOpacity(0.35),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 14),
                          // Model info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    // Tier badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: tierColor.withOpacity(0.12),
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        AppTheme.tierLabel(tier),
                                        style: GoogleFonts.tajawal(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: tierColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      model['name'] as String,
                                      style: GoogleFonts.tajawal(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.white.withOpacity(0.7),
                                        fontSize: 15,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  model['description'] as String? ?? '',
                                  style: GoogleFonts.tajawal(
                                    color: Colors.white.withOpacity(0.3),
                                    fontSize: 12,
                                    height: 1.3,
                                  ),
                                  textDirection: TextDirection.rtl,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          if (isSelected) ...[
                            const SizedBox(width: 12),
                            Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: AppTheme.primaryGreen,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  IconData _getModelIcon(String name) {
    switch (name) {
      case 'auto_awesome':
        return Icons.auto_awesome_rounded;
      case 'psychology':
        return Icons.psychology_rounded;
      case 'bolt':
        return Icons.bolt_rounded;
      case 'stars':
        return Icons.stars_rounded;
      case 'speed':
        return Icons.speed_rounded;
      default:
        return Icons.smart_toy_rounded;
    }
  }
}
