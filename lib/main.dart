import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const HarleyCallApp());
}

class HarleyCallApp extends StatelessWidget {
  const HarleyCallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HARLEY CALL',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF07080B),
        primaryColor: const Color(0xFF00FF41),
        textTheme: GoogleFonts.shareTechMonoTextTheme(ThemeData.dark().textTheme),
      ),
      home: const HarleyHomeScreen(),
    );
  }
}

class HarleyHomeScreen extends StatefulWidget {
  const HarleyHomeScreen({super.key});

  @override
  State<HarleyHomeScreen> createState() => _HarleyHomeScreenState();
}

class _HarleyHomeScreenState extends State<HarleyHomeScreen> {
  int _currentIndex = 0;
  String _phoneNumber = "";

  final Color neonGreen = const Color(0xFF00FF41);
  final Color neonCyan = const Color(0xFF00F3FF);
  final Color darkBg = const Color(0xFF07080B);

  void _onNumberTap(String digit) {
    setState(() {
      if (_phoneNumber.length < 15) {
        _phoneNumber += digit;
      }
    });
  }

  void _onDeleteTap() {
    setState(() {
      if (_phoneNumber.isNotEmpty) {
        _phoneNumber = _phoneNumber.substring(0, _phoneNumber.length - 1);
      }
    });
  }

  Future<void> _makeDirectCall() async {
    if (_phoneNumber.isNotEmpty) {
      await FlutterPhoneDirectCaller.callNumber(_phoneNumber);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: darkBg,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.terminal, color: neonGreen, size: 22),
            const SizedBox(width: 8),
            Text(
              "HARLEY CALL",
              style: TextStyle(
                color: neonGreen,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                shadows: [Shadow(color: neonGreen, blurRadius: 10)],
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: neonCyan),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text("GSM + NET", style: TextStyle(color: neonCyan, fontSize: 11)),
          )
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildDialerTab(),
          _buildChatAndStoriesTab(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: neonGreen.withOpacity(0.3), width: 1)),
        ),
        child: BottomNavigationBar(
          backgroundColor: const Color(0xFF0B0D12),
          selectedItemColor: neonGreen,
          unselectedItemColor: Colors.grey[600],
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dialpad), label: "HARLEY DIAL [SIM]"),
            BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: "CHAT & STORY"),
          ],
        ),
      ),
    );
  }

  Widget _buildDialerTab() {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['*', '0', '#'],
    ];

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF0D1117),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: neonGreen.withOpacity(0.5)),
            boxShadow: [BoxShadow(color: neonGreen.withOpacity(0.1), blurRadius: 15)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  _phoneNumber.isEmpty ? "HARLEY_TARGET_NUM..." : _phoneNumber,
                  style: TextStyle(
                    fontSize: _phoneNumber.isEmpty ? 18 : 30,
                    color: _phoneNumber.isEmpty ? Colors.grey[700] : neonGreen,
                    letterSpacing: 2,
                    shadows: _phoneNumber.isEmpty ? [] : [Shadow(color: neonGreen, blurRadius: 8)],
                  ),
                ),
              ),
              if (_phoneNumber.isNotEmpty)
                IconButton(
                  icon: Icon(Icons.backspace_outlined, color: neonCyan),
                  onPressed: _onDeleteTap,
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ...keys.map((row) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: row.map((digit) => _buildNeonKey(digit)).toList(),
              ),
            )),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _makeDirectCall,
          child: Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: neonGreen.withOpacity(0.15),
              border: Border.all(color: neonGreen, width: 2),
              boxShadow: [BoxShadow(color: neonGreen.withOpacity(0.5), blurRadius: 20)],
            ),
            child: Icon(Icons.call, color: neonGreen, size: 34),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildNeonKey(String digit) {
    return InkWell(
      onTap: () => _onNumberTap(digit),
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF0E1218),
          border: Border.all(color: neonCyan.withOpacity(0.4), width: 1.2),
          boxShadow: [BoxShadow(color: neonCyan.withOpacity(0.08), blurRadius: 8)],
        ),
        child: Text(
          digit,
          style: TextStyle(
            fontSize: 28,
            color: Colors.white,
            shadows: [Shadow(color: neonCyan, blurRadius: 6)],
          ),
        ),
      ),
    );
  }

  Widget _buildChatAndStoriesTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text("// HARLEY_STORIES (24H)", style: TextStyle(color: neonCyan, fontSize: 13)),
        ),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: 6,
            itemBuilder: (context, index) {
              bool isMe = index == 0;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: isMe ? neonCyan : neonGreen, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: (isMe ? neonCyan : neonGreen).withOpacity(0.4),
                            blurRadius: 10,
                          )
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 26,
                        backgroundColor: const Color(0xFF141923),
                        child: Icon(
                          isMe ? Icons.add : Icons.person,
                          color: isMe ? neonCyan : neonGreen,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      isMe ? "ADD_STORY" : "HARLEY_0$index",
                      style: const TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Divider(color: neonGreen.withOpacity(0.2)),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text("// HARLEY_ENCRYPTED_CHATS", style: TextStyle(color: neonGreen, fontSize: 13)),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: 4,
            itemBuilder: (context, index) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: neonGreen.withOpacity(0.1),
                  child: Icon(Icons.security, color: neonGreen, size: 20),
                ),
                title: Text("HARLEY_NODE_${index + 1}", style: const TextStyle(color: Colors.white)),
                subtitle: Text(
                  "Status: Online // Tap to message...",
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
                trailing: Text("02:1$index AM", style: TextStyle(color: neonCyan, fontSize: 11)),
              );
            },
          ),
        ),
      ],
    );
  }
}
