import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mubassat_law/config/theme.dart';

import 'package:mubassat_law/providers/chat_provider.dart';
import 'package:mubassat_law/widgets/greeting_view.dart';
import 'package:mubassat_law/widgets/chat_messages.dart';
import 'package:mubassat_law/widgets/chat_input.dart';
import 'package:mubassat_law/widgets/app_drawer.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _appBarCtrl;
  late Animation<double> _appBarOpacity;

  @override
  void initState() {
    super.initState();
    _appBarCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
    _appBarOpacity = CurvedAnimation(
      parent: _appBarCtrl,
      curve: Curves.easeOut,
    );

    // Fetch history on first load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().fetchHistory();
    });
  }

  @override
  void dispose() {
    _appBarCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTheme.surfaceDark,
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          // ambient glow (matching Next.js)
          Positioned(
            top: -80,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.primaryGreen.withOpacity(0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          Column(
            children: [
              _buildAppBar(),
              Expanded(child: _buildBody()),
              const ChatInput(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return FadeTransition(
      opacity: _appBarOpacity,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark.withOpacity(0.75),
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.borderDark.withOpacity(0.4),
                ),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 56,
                child: Row(
                  children: [
                    // Menu button
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.menu_rounded, size: 22),
                      color: Colors.white70,
                      onPressed: () =>
                          _scaffoldKey.currentState?.openDrawer(),
                      tooltip: 'القائمة',
                    ),

                    const Spacer(),

                    // Logo + Title
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Icon(
                            Icons.balance_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        RichText(
                          text: TextSpan(children: [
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
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryGreen,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ]),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // New chat
                    IconButton(
                      icon: const Icon(Icons.edit_note_rounded, size: 22),
                      color: Colors.white70,
                      onPressed: () =>
                          context.read<ChatProvider>().startNewChat(),
                      tooltip: 'محادثة جديدة',
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<ChatProvider>(
      builder: (context, chat, _) {
        if (!chat.hasMessages) {
          return const GreetingView();
        }
        return const ChatMessages();
      },
    );
  }
}
