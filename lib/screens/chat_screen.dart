import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mubassat_law/config/theme.dart';
import 'package:mubassat_law/providers/chat_provider.dart';
import 'package:mubassat_law/widgets/chat_input.dart';
import 'package:mubassat_law/widgets/chat_messages.dart';
import 'package:mubassat_law/widgets/greeting_view.dart';
import 'package:mubassat_law/widgets/app_drawer.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _entryController;
  late Animation<double> _entryFade;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();

    _entryFade = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOut,
    );

    // Fetch history on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().fetchHistory();
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppTheme.surfaceDark,
        endDrawer: const AppDrawer(),
        body: FadeTransition(
          opacity: _entryFade,
          child: Stack(
            children: [
              // Background ambient glow
              Positioned(
                top: -120,
                right: -60,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.primaryGreen.withOpacity(0.06),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Main layout
              SafeArea(
                child: Column(
                  children: [
                    _buildGlassAppBar(),
                    Expanded(
                      child: Consumer<ChatProvider>(
                        builder: (context, chat, _) {
                          if (!chat.hasMessages) {
                            return const GreetingView();
                          }
                          return const ChatMessages();
                        },
                      ),
                    ),
                    const ChatInput(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassAppBar() {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark.withOpacity(0.85),
            border: Border(
              bottom: BorderSide(
                color: AppTheme.borderDark.withOpacity(0.4),
              ),
            ),
          ),
          child: Row(
            children: [
              // Drawer toggle
              _buildIconButton(
                icon: Icons.menu_rounded,
                onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                tooltip: 'القائمة',
              ),
              const SizedBox(width: 4),

              // Logo + Title
              Expanded(child: _buildTitleSection()),

              // New chat
              _buildIconButton(
                icon: Icons.edit_note_rounded,
                onTap: () {
                  HapticFeedback.lightImpact();
                  context.read<ChatProvider>().startNewChat();
                },
                tooltip: 'محادثة جديدة',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryGreen.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.balance_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'مبسط ',
                style: GoogleFonts.tajawal(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              TextSpan(
                text: 'LAW',
                style: GoogleFonts.tajawal(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryGreen,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onTap,
    String? tooltip,
  }) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 21, color: Colors.white60),
          ),
        ),
      ),
    );
  }
}
