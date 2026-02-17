import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mubassat_law/config/theme.dart';
import 'package:mubassat_law/config/constants.dart';
import 'package:mubassat_law/providers/chat_provider.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.surface1Dark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildNewChatButton(),
            _buildSearchBar(),
            const Divider(color: AppTheme.borderDark, height: 1),
            Expanded(child: _buildHistory()),
            const Divider(color: AppTheme.borderDark, height: 1),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          // Logo
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryGreen.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.15),
                    ),
                  ),
                ),
                const Icon(
                  Icons.balance_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'مبسط ',
                        style: GoogleFonts.tajawal(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(
                        text: 'LAW',
                        style: GoogleFonts.tajawal(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.primaryGreen,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppConstants.appTagline,
                  style: GoogleFonts.tajawal(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewChatButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            context.read<ChatProvider>().startNewChat();
            Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryGreen.withOpacity(0.12),
                  AppTheme.primaryGreen.withOpacity(0.06),
                ],
              ),
              border: Border.all(
                color: AppTheme.primaryGreen.withOpacity(0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              textDirection: TextDirection.rtl,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: AppTheme.primaryGreen,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'محادثة جديدة',
                  style: GoogleFonts.tajawal(
                    color: AppTheme.primaryGreen,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: AppTheme.surface2Dark,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.borderSubtleDark),
        ),
        child: TextField(
          controller: _searchController,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          style: GoogleFonts.tajawal(
            color: Colors.white.withOpacity(0.8),
            fontSize: 13,
          ),
          decoration: InputDecoration(
            hintText: 'البحث في المحادثات...',
            hintStyle: GoogleFonts.tajawal(
              color: Colors.white.withOpacity(0.15),
              fontSize: 13,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            prefixIcon: Icon(
              Icons.search_rounded,
              size: 18,
              color: Colors.white.withOpacity(0.15),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 36,
              minHeight: 36,
            ),
          ),
          onChanged: (val) {
            setState(() => _searchQuery = val.trim());
          },
        ),
      ),
    );
  }

  Widget _buildHistory() {
    return Consumer<ChatProvider>(
      builder: (context, chat, _) {
        if (chat.history.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppTheme.surface2Dark,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.forum_outlined,
                    color: Colors.white.withOpacity(0.1),
                    size: 28,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'لا توجد محادثات سابقة',
                  style: GoogleFonts.tajawal(
                    color: Colors.white.withOpacity(0.2),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ابدأ محادثة جديدة للاستشارة',
                  style: GoogleFonts.tajawal(
                    color: Colors.white.withOpacity(0.1),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        }

        final filteredHistory = _searchQuery.isEmpty
            ? chat.history
            : chat.history
                .where((s) => s.title.contains(_searchQuery))
                .toList();

        if (filteredHistory.isEmpty) {
          return Center(
            child: Text(
              'لا توجد نتائج',
              style: GoogleFonts.tajawal(
                color: Colors.white.withOpacity(0.2),
                fontSize: 14,
              ),
            ),
          );
        }

        // Group by time
        final today = <dynamic>[];
        final week = <dynamic>[];
        final older = <dynamic>[];
        final now = DateTime.now();

        for (final session in filteredHistory) {
          final diff = now.difference(session.updatedAt ?? session.createdAt);
          if (diff.inDays < 1) {
            today.add(session);
          } else if (diff.inDays < 7) {
            week.add(session);
          } else {
            older.add(session);
          }
        }

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          children: [
            if (today.isNotEmpty) ...[
              _buildSectionLabel('اليوم'),
              ...today.map((s) => _buildHistoryItem(s, chat)),
            ],
            if (week.isNotEmpty) ...[
              _buildSectionLabel('هذا الأسبوع'),
              ...week.map((s) => _buildHistoryItem(s, chat)),
            ],
            if (older.isNotEmpty) ...[
              _buildSectionLabel('أقدم'),
              ...older.map((s) => _buildHistoryItem(s, chat)),
            ],
          ],
        );
      },
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 12, top: 12, bottom: 4),
      child: Text(
        label,
        style: GoogleFonts.tajawal(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white.withOpacity(0.2),
          letterSpacing: 0.5,
        ),
        textDirection: TextDirection.rtl,
      ),
    );
  }

  Widget _buildHistoryItem(dynamic session, ChatProvider chat) {
    final isActive = session.id == chat.currentChatId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: isActive
            ? AppTheme.primaryGreen.withOpacity(0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            chat.loadChat(session.id);
            Navigator.pop(context);
          },
          onLongPress: () => _showDeleteDialog(session, chat),
          borderRadius: BorderRadius.circular(11),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: isActive
                  ? Border.all(
                      color: AppTheme.primaryGreen.withOpacity(0.15),
                    )
                  : null,
            ),
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                Icon(
                  isActive
                      ? Icons.chat_rounded
                      : Icons.chat_bubble_outline_rounded,
                  color: isActive
                      ? AppTheme.primaryGreen
                      : Colors.white.withOpacity(0.2),
                  size: 17,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        session.title,
                        style: GoogleFonts.tajawal(
                          color: isActive
                              ? Colors.white
                              : Colors.white.withOpacity(0.55),
                          fontSize: 13,
                          fontWeight:
                              isActive ? FontWeight.w600 : FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        session.relativeTime,
                        style: GoogleFonts.tajawal(
                          color: Colors.white.withOpacity(0.15),
                          fontSize: 10,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(dynamic session, ChatProvider chat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface2Dark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppTheme.borderDark),
        ),
        title: Text(
          'حذف المحادثة؟',
          style: GoogleFonts.tajawal(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          textDirection: TextDirection.rtl,
        ),
        content: Text(
          'سيتم حذف هذه المحادثة نهائياً.',
          style: GoogleFonts.tajawal(
            color: Colors.white.withOpacity(0.6),
            fontSize: 14,
          ),
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'إلغاء',
              style: GoogleFonts.tajawal(color: Colors.white54),
            ),
          ),
          TextButton(
            onPressed: () {
              chat.deleteChat(session.id);
              Navigator.pop(ctx);
            },
            child: Text(
              'حذف',
              style: GoogleFonts.tajawal(
                color: AppTheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Consumer<ChatProvider>(
      builder: (context, chat, _) {
        final model = chat.currentModelInfo;
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: AppTheme.surface2Dark,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.borderSubtleDark),
                ),
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: AppTheme.primaryGreen.withOpacity(0.5),
                      size: 14,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      model['name'] as String? ?? '',
                      style: GoogleFonts.tajawal(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        model['provider'] as String? ?? '',
                        style: GoogleFonts.tajawal(
                          fontSize: 10,
                          color: AppTheme.primaryGreen.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${AppConstants.appName} v${AppConstants.appVersion}',
                style: GoogleFonts.tajawal(
                  color: Colors.white.withOpacity(0.1),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
