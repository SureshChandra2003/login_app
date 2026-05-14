import 'package:flutter/material.dart';
import 'profile_screen.dart';
import 'user_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const bg   = Color(0xFF0F0523);
  static const card = Color(0xFF1A0D3D);

  late final PageController _betController;
  int _currentBet = 0;

  static final List<Map<String, dynamic>> _bets = [
    {
      'name': 'Alex Watson',
      'goal': 'Lose Weight',
      'odds': '60%',
      'title': 'Slim Down Thighs',
      'desc':
      "You've challenged yourself to lose 10 pounds this bet month. Based on your fitness data, Coach Sandow AI predicts you have a 70% chance.",
      'tags1': ['1 Month Bet Old', 'Daily Steps 8000', 'Feeling : Great'],
      'tags2': ['Wager : 10c', 'Target Value : 3kg', 'Lose Weight : 10kg Chance'],
    },
    {
      'name': 'Jordan Miles',
      'goal': 'Build Strength',
      'odds': '75%',
      'title': 'Bench Press 100kg',
      'desc':
      "Jordan has set a bold target to hit a 100 kg bench press by end of month. AI analysis shows strong consistency in his recent training logs.",
      'tags1': ['3 Week Bet Old', 'Gym Sessions 5/wk', 'Feeling : Strong'],
      'tags2': ['Wager : 20c', 'Target Value : 100kg', 'Upper Body Focus'],
    },
    {
      'name': 'Sara Lin',
      'goal': 'Cycling',
      'odds': '82%',
      'title': '200km Monthly Ride',
      'desc':
      "Sara is pushing for a 200 km cycling milestone this month. Based on her cadence data, Coach Sandow AI gives her an excellent shot.",
      'tags1': ['2 Week Bet Old', 'Daily Ride 15km', 'Feeling : Energetic'],
      'tags2': ['Wager : 15c', 'Target Value : 200km', 'Endurance Focus'],
    },
  ];

  @override
  void initState() {
    super.initState();
    _betController = PageController(viewportFraction: 0.88)
      ..addListener(() {
        final p = _betController.page?.round() ?? 0;
        if (p != _currentBet) setState(() => _currentBet = p);
      });
    Future.delayed(const Duration(seconds: 1), _startAutoScroll);
  }

  void _startAutoScroll() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) return false;
      final next = (_betController.page!.round() + 1) % _bets.length;
      _betController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      return true;
    });
  }

  @override
  void dispose() {
    _betController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              _greeting(),
              _boostCard(),
              _progressSection(),
              _betsSection(),
              _communitySection(),
              const SizedBox(height: 90),
            ],
          ),
        ),
      ),
      floatingActionButton: _fab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _bottomNav(),
    );
  }

  // ──────────────────────────────────────────
  // HEADER
  // ──────────────────────────────────────────
  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
            child: const CircleAvatar(
                backgroundImage: AssetImage('assets/icons/pp.png'), radius: 20),
          ),
          const Text("Dashboard",
              style: TextStyle(color: Colors.white, fontSize: 18)),
          Row(children: [
            Image.asset("assets/icons/coin.png", width: 20),
            const SizedBox(width: 5),
            const Text("160", style: TextStyle(color: Colors.white)),
            const SizedBox(width: 10),
            Image.asset("assets/icons/bell.png", width: 20),
          ])
        ],
      ),
    );
  }

  // ──────────────────────────────────────────
  // GREETING
  // ──────────────────────────────────────────
  Widget _greeting() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Text(
        "Hey ${UserData.name} 🙌\nReady to Crush Today's Goal?",
        style: const TextStyle(color: Colors.white, fontSize: 18),
      ),
    );
  }

  // ──────────────────────────────────────────
  // BOOST CARD
  // ──────────────────────────────────────────
  Widget _boostCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFFE91E8C), Color(0xFF8E24AA)]),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              Image.asset("assets/icons/gift.png", width: 26),
              const SizedBox(width: 10),
              const Text("Tap To Claim\nToday's Boost!",
                  style: TextStyle(color: Colors.white)),
            ]),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16)
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────
  // PROGRESS
  // ──────────────────────────────────────────
  Widget _progressSection() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Your Progress This Week",
              style: TextStyle(color: Colors.white)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _progressCard("Active Goals", "10", "activegoals.png"),
              _progressCard("Coins Earned", "500", "coinsearned.png"),
              _progressCard("Badges", "10", "badges.png"),
            ],
          )
        ],
      ),
    );
  }

  Widget _progressCard(String title, String value, String icon) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: card, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Image.asset("assets/icons/$icon", width: 24),
        const SizedBox(height: 5),
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 5),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  // ──────────────────────────────────────────
  // BETS SECTION
  // ──────────────────────────────────────────
  Widget _betsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Ongoing Bets",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: card, borderRadius: BorderRadius.circular(20)),
                child: Image.asset('assets/icons/arrow.png',
                    color: Colors.white),
              )
            ],
          ),
        ),

        SizedBox(
          height: 350,
          child: PageView.builder(
            controller: _betController,
            itemCount: _bets.length,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(
                left: index == 0 ? 20 : 8,
                right: index == _bets.length - 1 ? 20 : 8,
              ),
              child: _betCard(_bets[index]),
            ),
          ),
        ),

        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_bets.length, (i) {
            final active = i == _currentBet;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active ? const Color(0xFFE91E8C) : Colors.white24,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _betCard(Map<String, dynamic> bet) {
    final tags1 = List<String>.from(bet['tags1']);
    final tags2 = List<String>.from(bet['tags2']);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration:
      BoxDecoration(color: card, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User row
          Row(children: [
            const CircleAvatar(
                radius: 18,
                backgroundImage: AssetImage('assets/icons/pp.png')),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(bet['name'],
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              Text(bet['goal'],
                  style:
                  const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ]),
          const SizedBox(height: 10),

          // Odds badge
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Colors.pink, Colors.deepPurple]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text("Predicted Success Odds ${bet['odds']}",
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 10),

          // Title
          Text(bet['title'],
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),

          // Description
          Text(bet['desc'],
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 12),

          // Tags
          Wrap(spacing: 8, runSpacing: 6,
              children: tags1.map(_tag).toList()),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 6,
              children: tags2.map(_tag).toList()),

          const Spacer(),

          // ✅ FIXED: Smaller buttons
          Row(children: [
            Expanded(
              child: SizedBox(
                height: 30,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF5722),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {},
                  child: const Text("Place Bet",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 30,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {},
                  child: const Text("Bet Against",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ),
              ),
            ),
          ])
        ],
      ),
    );
  }

  Widget _tag(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFF2A1A55),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(label,
        style: const TextStyle(color: Colors.white70, fontSize: 11)),
  );

  // ──────────────────────────────────────────
  // COMMUNITY — ✅ FIXED: more spacious
  // ──────────────────────────────────────────
  Widget _communitySection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Community",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: card, borderRadius: BorderRadius.circular(20)),
              child: Image.asset('assets/icons/arrow.png',
                  color: Colors.white),
            )
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _communityItem("loseweight.png", "Lose weight"),
            _communityItem("lifting.png", "Lifting"),
            _communityItem("strength.png", "Strength"),
            _communityItem("cycling.png", "Cycling"),
          ],
        ),
      ]),
    );
  }

  Widget _communityItem(String icon, String text) {
    return Column(children: [
      Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
            color: card, borderRadius: BorderRadius.circular(20)),
        child: Center(
          child: Image.asset("assets/icons/$icon", width: 40),
        ),
      ),
      const SizedBox(height: 10),
      Text(text,
          style: const TextStyle(
              color: Colors.white, fontSize: 13)),
    ]);
  }

  // ──────────────────────────────────────────
  // FAB
  // ──────────────────────────────────────────
  Widget _fab() {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [Colors.pink, Colors.deepPurple]),
      ),
      child: FloatingActionButton(
        backgroundColor: Colors.transparent,
        elevation: 0,
        onPressed: () {},
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // ──────────────────────────────────────────
  // BOTTOM NAV
  // ──────────────────────────────────────────
  Widget _bottomNav() {
    return BottomAppBar(
      color: Colors.white,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem("assets/icons/home.png", "Home"),
          _navItem("assets/icons/goals.png", "Goals"),
          const SizedBox(width: 40),
          _navItem("assets/icons/feed.png", "Feed"),
          _navItem("assets/icons/settings.png", "Settings"),
        ],
      ),
    );
  }

  Widget _navItem(String icon, String label) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Image.asset(icon, width: 24),
      const SizedBox(height: 2),
      Text(label,
          style: const TextStyle(color: Colors.deepPurple, fontSize: 10)),
    ]);
  }
}