import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mubassat_law/config/theme.dart';
import 'package:mubassat_law/config/constants.dart';
import 'package:mubassat_law/providers/chat_provider.dart';
import 'package:mubassat_law/models/chat_message.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.surface1Dark,
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildNewChatButton(),
            const SizedBox(height: 8),
            _buildSearch(),
            const SizedBox(height: 4),
            Expanded(child: _buildHistoryList()),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.balance_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          RichText(
            text: TextSpan(children: [
              TextSpan(
                text: 'مبسط ',
                style: GoogleFonts.tajawal(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              TextSpan(
                text: 'LAW',
                style: GoogleFonts.tajawal(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryGreen,
                  letterSpacing: 1.5,
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildNewChatButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () {
          context.read<ChatProvider>().startNewChat();
          Navigator.of(context).pop();
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryGreen.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                'محادثة جديدة',
                style: GoogleFonts.tajawal(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.surface2Dark,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.borderSubtleDark),
        ),
        child: TextField(
          controller: _searchCtrl,
          textDirection: TextDirection.rtl,
          style: GoogleFonts.tajawal(
            fontSize: 13,
            color: Colors.white.withOpacity(0.8),
          ),
          decoration: InputDecoration(
            hintText: 'بحث في المحادثات...',
            hintStyle: GoogleFonts.tajawal(
              fontSize: 13,
              color: Colors.white.withOpacity(0.2),
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              size: 18,
              color: Colors.white.withOpacity(0.2),
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
          ),
          onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    return Consumer<ChatProvider>(
      builder: (context, chat, _) {
        final filtered = _searchQuery.isEmpty
            ? chat.history
            : chat.history
                .where((s) =>
                    s.title.toLowerCase().contains(_searchQuery))
                .toList();

        if (filtered.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 36,
                  color: Colors.white.withOpacity(0.1),
                ),
                const SizedBox(height: 12),
                Text(
                  _searchQuery.isEmpty
                      ? 'لا توجد محادثات بعد'
                      : 'لا توجد نتائج',
                  style: GoogleFonts.tajawal(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.2),
                  ),
                ),
              ],
            ),
          );
        }

        // Group by time
        final grouped = _groupByTime(filtered);

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          itemCount: grouped.length,
          itemBuilder: (_, index) {
            final group = grouped[index];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section header
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Text(
                    group['label'] as String,
                    style: GoogleFonts.tajawal(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withOpacity(0.25),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                // Items
                ...(group['items'] as List<ChatSession>).map(
                  (session) => _HistoryItem(
                    session: session,
                    isActive: session.id == chat.currentChatId,
                    onTap: () {
                      chat.loadChat(session.id);
                      Navigator.of(context).pop();
                    },
                    onDelete: () => chat.deleteChat(session.id),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  List<Map<String, dynamic>> _groupByTime(List<ChatSession> sessions) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final weekAgo = today.subtract(const Duration(days: 7));

    final todayList = <ChatSession>[];
    final yesterdayList = <ChatSession>[];
    final weekList = <ChatSession>[];
    final olderList = <ChatSession>[];

    for (final s in sessions) {
      final d = s.updatedAt ?? s.createdAt;
      if (d.isAfter(today)) {
        todayList.add(s);
      } else if (d.isAfter(yesterday)) {
        yesterdayList.add(s);
      } else if (d.isAfter(weekAgo)) {
        weekList.add(s);
      } else {
        olderList.add(s);
      }
    }

    final groups = <Map<String, dynamic>>[];
    if (todayList.isNotEmpty) {
      groups.add({'label': 'اليوم', 'items': todayList});
    }
    if (yesterdayList.isNotEmpty) {
      groups.add({'label': 'أمس', 'items': yesterdayList});
    }
    if (weekList.isNotEmpty) {
      groups.add({'label': 'هذا الأسبوع', 'items': weekList});
    }
    if (olderList.isNotEmpty) {
      groups.add({'label': 'أقدم', 'items': olderList});
    }

    return groups;
  }

  Widget _buildFooter() {
    return Consumer<ChatProvider>(
      builder: (context, chat, _) {
        final model = chat.currentModelInfo;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: AppTheme.borderDark.withOpacity(0.3),
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryGreen.withOpacity(0.4),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      model['name'] as String,
                      style: GoogleFonts.tajawal(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                    Text(
                      model['provider'] as String,
                      style: GoogleFonts.tajawal(
                        fontSize: 10,
                        color: Colors.white.withOpacity(0.25),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'v${AppConstants.appVersion}',
                style: GoogleFonts.tajawal(
                  fontSize: 10,
                  color: Colors.white.withOpacity(0.15),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── History Item ───────────────────────────────────────────────
class _HistoryItem extends StatefulWidget {
  final ChatSession session;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _HistoryItem({
    required this.session,
    required this.isActive,
    required this.onTap,
    required this.onDelete,
  });

  @override
  State<_HistoryItem> createState() => _HistoryItemState();
}

class _HistoryItemState extends State<_HistoryItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        onLongPress: () => _showDeleteDialog(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(vertical: 1),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: widget.isActive
                ? AppTheme.primaryGreen.withOpacity(0.08)
                : _isHovered
                    ? Colors.white.withOpacity(0.03)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: widget.isActive
                ? Border.all(
                    color: AppTheme.primaryGreen.withOpacity(0.15))
                : null,
          ),
          child: Row(
            children: [
              Icon(
                Icons.chat_bubble_outline_rounded,
                size: 14,
                color: widget.isActive
                    ? AppTheme.primaryGreen.withOpacity(0.6)
                    : Colors.white.withOpacity(0.2),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.session.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.tajawal(
                        fontSize: 13,
                        fontWeight: widget.isActive
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: widget.isActive
                            ? Colors.white.withOpacity(0.85)
                            : Colors.white.withOpacity(0.5),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.session.relativeTime,
                      style: GoogleFonts.tajawal(
                        fontSize: 10,
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                  ],
                ),
              ),
              if (_isHovered || widget.isActive)
                GestureDetector(
                  onTap: () => _showDeleteDialog(),
                  child: Icon(
                    Icons.more_horiz_rounded,
                    size: 16,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: AppTheme.surface2Dark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppTheme.borderDark),
          ),
          title: Text(
            'حذف المحادثة',
            style: GoogleFonts.tajawal(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          content: Text(
            'هل تريد حذف هذه المحادثة؟ لا يمكن التراجع.',
            style: GoogleFonts.tajawal(
              fontSize: 13,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'إلغاء',
                style: GoogleFonts.tajawal(
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                widget.onDelete();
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
      ),
    );
  }
}
