// ============================================================================
// MissingPersonDetailsPage.dart
// Full replacement (feature-rich, compatible with your 'missing_persons'
// Firestore collection). Long, commented, and self-contained.
// ============================================================================

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart'; // Clipboard
import 'package:url_launcher/url_launcher_string.dart'; // for tel: (make sure url_launcher is in pubspec)

/// ============================================================================
/// NOTE:
/// - Firestore collection expected: 'missing_persons'
/// - Document fields expected:
///   id, name, age, gender, last_contact, relationship, address,
///   complaint_contact, reported_by, image_url, reported_at
///
/// Replace or adapt field names if yours differ. This file tries to be
/// defensive and will display sensible defaults if values are missing.
/// ============================================================================

class MissingPersonDetailsPage extends StatefulWidget {
  const MissingPersonDetailsPage({super.key});

  @override
  State<MissingPersonDetailsPage> createState() => _MissingPersonDetailsPageState();
}

class _MissingPersonDetailsPageState extends State<MissingPersonDetailsPage> with TickerProviderStateMixin {
  // Firestore collection reference
  final CollectionReference _collection = FirebaseFirestore.instance.collection('missing_persons');

  // Controllers
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _listScrollController = ScrollController();

  // UI state
  String _searchQuery = '';
  String _activeFilter = 'All';
  String _sortBy = 'recent'; // 'recent' | 'name' | 'age'
  bool _showOnlyWithImage = false;
  bool _isGrid = false;

  // Animation controllers
  late final AnimationController _bgController;
  late final AnimationController _pulseController;
  late final AnimationController _listFadeController;

  // User info (you mentioned showing user/email/logout/help)
  // Here we show placeholder values if not available — integration with your auth
  // logic can replace these with current user values.
  String _userName = 'Guest User';
  String _userEmail = 'guest@example.com';

  // Misc
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();

    // animated background controller
    _bgController = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();

    // small pulsing effect
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);

    // list fade animation
    _listFadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..forward();

    // search field listener (debounced)
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _bgController.dispose();
    _pulseController.dispose();
    _listFadeController.dispose();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _listScrollController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  /// --------------------------
  /// Top user info popup
  /// --------------------------
  void _openUserInfoPopup() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          backgroundColor: Colors.white.withOpacity(0.05),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                padding: const EdgeInsets.all(18),
                color: Colors.black.withOpacity(0.6),
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(child: Icon(Icons.person), radius: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(_userName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                            const SizedBox(height: 4),
                            Text(_userEmail, style: const TextStyle(color: Colors.white70)),
                          ]),
                        ),
                        IconButton(
                          onPressed: () {
                            // logout placeholder — integrate with auth signOut
                            Navigator.of(context).pop();
                            _showSnack('Logout pressed — integrate auth.signOut() here.');
                          },
                          icon: const Icon(Icons.logout, color: Colors.white70),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: Colors.white12),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _showSnack('Help tapped — you can show help items here.');
                            },
                            icon: const Icon(Icons.help_outline),
                            label: const Text('Help / FAQ'),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF646ADA)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: _userEmail));
                              _showSnack('Email copied to clipboard');
                            },
                            icon: const Icon(Icons.copy),
                            label: const Text('Copy Email'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// --------------------------
  /// Search / filter utilities
  /// --------------------------
  bool _matchesQuery(Map<String, dynamic> data) {
    if (_searchQuery.isEmpty) return true;
    final name = (data['name'] ?? '').toString().toLowerCase();
    final gender = (data['gender'] ?? '').toString().toLowerCase();
    final phone = (data['complaint_contact'] ?? '').toString().toLowerCase();
    final address = (data['address'] ?? '').toString().toLowerCase();
    return name.contains(_searchQuery) || gender.contains(_searchQuery) || phone.contains(_searchQuery) || address.contains(_searchQuery);
  }

  bool _matchesFilter(Map<String, dynamic> data) {
    if (_activeFilter == 'All') return true;
    if (_activeFilter == 'With Image') {
      final url = (data['image_url'] ?? '').toString();
      return url.isNotEmpty;
    }
    // filter by gender if set
    final gender = (data['gender'] ?? '').toString();
    return gender.toLowerCase() == _activeFilter.toLowerCase();
  }

  /// --------------------------
  /// Sorting comparator
  /// --------------------------
  int _comparator(QueryDocumentSnapshot a, QueryDocumentSnapshot b) {
    final ma = a.data() as Map<String, dynamic>;
    final mb = b.data() as Map<String, dynamic>;

    if (_sortBy == 'name') {
      final na = (ma['name'] ?? '').toString();
      final nb = (mb['name'] ?? '').toString();
      return na.toLowerCase().compareTo(nb.toLowerCase());
    } else if (_sortBy == 'age') {
      final aa = int.tryParse((ma['age'] ?? '').toString()) ?? 0;
      final ab = int.tryParse((mb['age'] ?? '').toString()) ?? 0;
      return aa.compareTo(ab);
    } else {
      // recent
      final ta = (ma['reported_at'] is Timestamp) ? (ma['reported_at'] as Timestamp).toDate() : DateTime.tryParse((ma['reported_at'] ?? '').toString()) ?? DateTime.fromMillisecondsSinceEpoch(0);
      final tb = (mb['reported_at'] is Timestamp) ? (mb['reported_at'] as Timestamp).toDate() : DateTime.tryParse((mb['reported_at'] ?? '').toString()) ?? DateTime.fromMillisecondsSinceEpoch(0);
      return tb.compareTo(ta);
    }
  }

  /// --------------------------
  /// UI Building
  /// --------------------------
  @override
  Widget build(BuildContext context) {
    // responsive sizes
    final mq = MediaQuery.of(context);
    final isWide = mq.size.width > 720;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Missing Persons'),
        backgroundColor: const Color(0xFF646ADA),
        actions: [
          // user info button (top-right)
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: _openUserInfoPopup,
            tooltip: 'User info',
          ),
        ],
      ),

      // Animated gradient background behind everything
      body: Stack(
        children: [
          Positioned.fill(child: _AnimatedGradient(controller: _bgController)),

          // content
          Positioned.fill(
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  // SEARCH / FILTER BAR
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        // SEARCH FIELD (expands)
                        Expanded(
                          child: _buildSearchField(),
                        ),

                        const SizedBox(width: 10),

                        // FILTER BUTTON (opens menu)
                        _buildFilterMenu(),

                        const SizedBox(width: 8),

                        // SORT MENU
                        _buildSortMenu(),

                        const SizedBox(width: 8),

                        // GRID / LIST toggle
                        IconButton(
                          onPressed: () => setState(() => _isGrid = !_isGrid),
                          icon: Icon(_isGrid ? Icons.view_list : Icons.grid_view),
                          color: Colors.white,
                          tooltip: _isGrid ? 'Switch to list' : 'Switch to grid',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Header summary and legend
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: _buildHeaderSummary(),
                  ),

                  const SizedBox(height: 12),

                  // Main list / grid area - uses Firestore stream
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: StreamBuilder<QuerySnapshot>(
                        stream: _collection.snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return const Center(child: Text('No reports found', style: TextStyle(color: Colors.white70)));
                          }

                          // raw docs
                          final docs = snapshot.data!.docs.toList();

                          // apply sorting
                          docs.sort(_comparator);

                          // apply filter/search locally for responsive UX
                          final filtered = docs.where((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            return _matchesQuery(data) && _matchesFilter(data);
                          }).toList();

                          if (filtered.isEmpty) {
                            return Center(child: Text('No reports found for your filter/search', style: TextStyle(color: Colors.white70)));
                          }

                          // choose layout
                          if (_isGrid) {
                            final crossAxis = isWide ? 3 : (mq.size.width > 600 ? 2 : 1);
                            return GridView.builder(
                              controller: _listScrollController,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxis,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.86,
                              ),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final doc = filtered[index];
                                return _AnimatedReportCard(
                                  doc: doc,
                                  onOpen: () => _openDetailDialog(doc),
                                  pulseController: _pulseController,
                                );
                              },
                            );
                          } else {
                            return ListView.separated(
                              controller: _listScrollController,
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final doc = filtered[index];
                                return _AnimatedReportCard(
                                  doc: doc,
                                  onOpen: () => _openDetailDialog(doc),
                                  pulseController: _pulseController,
                                );
                              },
                            );
                          }
                        },
                      ),
                    ),
                  ),

                  // bottom nav / timeline
                  _buildBottomTimeline(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// --------------------------
  /// Search widget
  /// --------------------------
  Widget _buildSearchField() {
    return Container(
      height: 42,
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.04), borderRadius: BorderRadius.circular(10)),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search by name / gender / phone / address',
          hintStyle: const TextStyle(color: Colors.white54),
          border: InputBorder.none,
          prefixIcon: const Icon(Icons.search, color: Colors.white70),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white70),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  /// --------------------------
  /// Filter menu (gender + with image + all)
  /// --------------------------
  Widget _buildFilterMenu() {
    return PopupMenuButton<String>(
      initialValue: _activeFilter,
      color: Colors.black87,
      tooltip: 'Filter',
      icon: const Icon(Icons.filter_list, color: Colors.white),
      onSelected: (v) {
        setState(() {
          _activeFilter = v;
        });
      },
      itemBuilder: (context) {
        return [
          const PopupMenuItem(value: 'All', child: Text('All')),
          const PopupMenuItem(value: 'Male', child: Text('Male')),
          const PopupMenuItem(value: 'Female', child: Text('Female')),
          const PopupMenuItem(value: 'Other', child: Text('Other')),
          const PopupMenuItem(value: 'With Image', child: Text('With Image')),
        ];
      },
    );
  }

  /// --------------------------
  /// Sort menu
  /// --------------------------
  Widget _buildSortMenu() {
    return PopupMenuButton<String>(
      initialValue: _sortBy,
      color: Colors.black87,
      tooltip: 'Sort',
      icon: const Icon(Icons.sort, color: Colors.white),
      onSelected: (v) => setState(() => _sortBy = v),
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'recent', child: Text('Most recent')),
        const PopupMenuItem(value: 'name', child: Text('Name (A → Z)')),
        const PopupMenuItem(value: 'age', child: Text('Age (asc)')),
      ],
    );
  }

  /// --------------------------
  /// Header summary & legend
  /// --------------------------
  Widget _buildHeaderSummary() {
    return Row(
      children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Reports', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              'Browse verified and community-submitted missing person reports. Tap a card to view details and actions.',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ]),
        ),
        const SizedBox(width: 8),
        // legend: color bubbles for severity or type (simple placeholder)
        Column(
          children: [
            Row(children: [
              _LegendDot(color: Colors.amber, label: 'Recent'),
              const SizedBox(width: 8),
              _LegendDot(color: Colors.greenAccent, label: 'With image'),
            ]),
          ],
        ),
      ],
    );
  }

  /// --------------------------
  /// Bottom timeline / nav
  /// --------------------------
  Widget _buildBottomTimeline() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
      ),
      child: Row(
        children: [
          // mini activity indicator (animated)
          ScaleTransition(
            scale: Tween(begin: 1.0, end: 1.08).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut)),
            child: const Icon(Icons.timeline, color: Colors.white),
          ),
          const SizedBox(width: 8),
          const Expanded(child: Text('Recent activity', style: TextStyle(color: Colors.white70))),
          IconButton(
            onPressed: () => _scrollToTop(),
            icon: const Icon(Icons.arrow_upward, color: Colors.white),
            tooltip: 'Scroll to top',
          ),
        ],
      ),
    );
  }

  void _scrollToTop() {
    _listScrollController.animateTo(0, duration: const Duration(milliseconds: 500), curve: Curves.easeOut);
  }

  /// --------------------------
  /// Open detail dialog
  /// --------------------------
  void _openDetailDialog(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final name = (data['name'] ?? '').toString();
    final age = (data['age'] ?? '').toString();
    final gender = (data['gender'] ?? '').toString();
    final lastContact = (data['last_contact'] ?? '').toString();
    final relationship = (data['relationship'] ?? '').toString();
    final address = (data['address'] ?? '').toString();
    final phone = (data['complaint_contact'] ?? '').toString();
    final reportedBy = (data['reported_by'] ?? '').toString();
    final imageUrl = (data['image_url'] ?? '').toString();
    final reportedAtRaw = data['reported_at'];
    final reportedAt = (reportedAtRaw is Timestamp) ? reportedAtRaw.toDate() : (reportedAtRaw is String ? DateTime.tryParse(reportedAtRaw) : null);

    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
          backgroundColor: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                color: Colors.black87,
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // header
                    Row(
                      children: [
                        Expanded(child: Text(name, style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold))),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // hero image + info row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // image with hero tag using doc.id
                        Hero(
                          tag: 'missing-img-${doc.id}',
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: 160,
                              height: 160,
                              color: Colors.white10,
                              child: imageUrl.isNotEmpty
                                  ? Image.network(
                                      imageUrl,
                                      fit: BoxFit.cover,
                                      loadingBuilder: (c, child, progress) {
                                        if (progress == null) return child;
                                        final value = progress.expectedTotalBytes == null ? null : progress.cumulativeBytesLoaded / (progress.expectedTotalBytes ?? 1);
                                        return Center(child: CircularProgressIndicator(value: value));
                                      },
                                      errorBuilder: (c, e, s) => const Center(child: Icon(Icons.broken_image, color: Colors.white30)),
                                    )
                                  : const Center(child: Icon(Icons.person, size: 48, color: Colors.white30)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // details column
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            _InfoRow(label: 'Age', value: age),
                            _InfoRow(label: 'Gender', value: gender),
                            _InfoRow(label: 'Last seen', value: lastContact),
                            _InfoRow(label: 'Relationship', value: relationship),
                            _InfoRow(label: 'Address', value: address),
                            const SizedBox(height: 6),
                            Text('Reported by: $reportedBy', style: const TextStyle(color: Colors.white70)),
                            if (reportedAt != null) Text('Reported: ${reportedAt.toLocal()}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ]),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // action buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: phone.trim().isEmpty ? null : () => _callNumber(phone),
                            icon: const Icon(Icons.call),
                            label: const Text('Call'),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF646ADA)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: phone.trim().isEmpty ? null : () => _copyPhone(phone),
                          icon: const Icon(Icons.copy),
                          label: const Text('Copy'),
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => _shareReport(data),
                          icon: const Icon(Icons.share),
                          label: const Text('Share'),
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _callNumber(String number) async {
    final uri = 'tel:$number';
    try {
      if (!await launchUrlString(uri)) {
        _showSnack('Cannot launch phone dialer on this device.');
      }
    } catch (e) {
      _showSnack('Failed to place call.');
    }
  }

  void _copyPhone(String phone) {
    Clipboard.setData(ClipboardData(text: phone));
    _showSnack('Phone number copied to clipboard');
  }

  void _shareReport(Map<String, dynamic> data) {
    // fallback share: copy to clipboard and notify user. You can replace with proper share plugin.
    final name = (data['name'] ?? '').toString();
    final phone = (data['complaint_contact'] ?? '').toString();
    final url = (data['image_url'] ?? '').toString();
    final text = 'Missing person: $name\nContact: $phone\n${url.isNotEmpty ? "Image: $url" : ""}';
    Clipboard.setData(ClipboardData(text: text));
    _showSnack('Report copied to clipboard — share it with others.');
  }

  void _showSnack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

/// --------------------------
/// Helper widgets used above
/// --------------------------

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label, Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ]);
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value, Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        SizedBox(width: 98, child: Text('$label:', style: const TextStyle(color: Colors.white70))),
        Expanded(child: Text(value, style: const TextStyle(color: Colors.white))),
      ]),
    );
  }
}

/// Animated report card used in list/grid
class _AnimatedReportCard extends StatefulWidget {
  final QueryDocumentSnapshot doc;
  final VoidCallback onOpen;
  final AnimationController pulseController;
  const _AnimatedReportCard({required this.doc, required this.onOpen, required this.pulseController, Key? key}) : super(key: key);

  @override
  State<_AnimatedReportCard> createState() => _AnimatedReportCardState();
}

class _AnimatedReportCardState extends State<_AnimatedReportCard> with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;
  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  void _onTap() async {
    await _pressCtrl.forward();
    await _pressCtrl.reverse();
    widget.onOpen();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.doc.data() as Map<String, dynamic>;
    final name = (data['name'] ?? '').toString();
    final age = (data['age'] ?? '').toString();
    final imageUrl = (data['image_url'] ?? '').toString();
    final reportedAtRaw = data['reported_at'];
    final reportedAt = (reportedAtRaw is Timestamp) ? reportedAtRaw.toDate() : null;
    final recent = false;

    final scale = 1.0 - (_pressCtrl.value * 0.06);

    return Opacity(
      opacity: 1.0,
      child: Transform.scale(
        scale: scale,
        child: GestureDetector(
          onTap: _onTap,
          onTapDown: (_) => _pressCtrl.forward(),
          onTapUp: (_) => _pressCtrl.reverse(),
          onTapCancel: () => _pressCtrl.reverse(),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white.withOpacity(0.03),
              border: Border.all(color: Colors.white12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 8, offset: const Offset(0, 6))],
            ),
            child: Row(
              children: [
                // image
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
                  child: SizedBox(
                    width: 120,
                    height: 120,
                    child: Hero(
                      tag: 'missing-img-${widget.doc.id}',
                      child: imageUrl.isNotEmpty
                          ? Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                final value = progress.expectedTotalBytes == null ? null : progress.cumulativeBytesLoaded / (progress.expectedTotalBytes ?? 1);
                                return Center(child: CircularProgressIndicator(value: value));
                              },
                              errorBuilder: (c, e, s) => const Center(child: Icon(Icons.broken_image, color: Colors.white30)),
                            )
                          : Container(color: Colors.white10, child: const Center(child: Icon(Icons.person, color: Colors.white30))),
                    ),
                  ),
                ),

                // content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                        if (reportedAt != null)
                          Text(_timeAgo(reportedAt), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                      ]),
                      const SizedBox(height: 6),
                      Text('Age: $age', style: const TextStyle(color: Colors.white70)),
                      const SizedBox(height: 8),
                      Row(children: [
                        ElevatedButton.icon(
                          onPressed: () => _quickCall(data['complaint_contact'] ?? ''),
                          icon: const Icon(Icons.call),
                          label: const Text('Call'),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF646ADA)),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => _copyToClipboard(data['complaint_contact'] ?? ''),
                          child: const Text('Copy'),
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                        ),
                      ]),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _quickCall(dynamic phone) async {
    final p = (phone ?? '').toString();
    if (p.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No phone number provided')));
      return;
    }
    try {
      final uri = 'tel:$p';
      if (!await launchUrlString(uri)) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to launch dialer')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to place call')));
    }
  }

  void _copyToClipboard(dynamic phone) {
    final p = (phone ?? '').toString();
    Clipboard.setData(ClipboardData(text: p));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    if (diff.inMinutes >= 1) return '${diff.inMinutes}m ago';
    return 'just now';
  }
}

/// --------------------------
/// Animated gradient background widget
/// --------------------------
class _AnimatedGradient extends StatelessWidget {
  final AnimationController controller;
  const _AnimatedGradient({required this.controller, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final t = controller.value;
        final c1 = Color.lerp(const Color(0xFF101026), const Color(0xFF2A2F72), (0.5 + 0.5 * math.sin(t * 2 * math.pi)))!;
        final c2 = Color.lerp(const Color(0xFF0B84FF), const Color(0xFF00C6FF), (0.5 + 0.5 * math.cos(t * 2 * math.pi)))!;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-0.8 + 1.6 * math.cos(t * 2 * math.pi), -1),
              end: Alignment(0.8 * math.sin(t * 2 * math.pi), 1),
              colors: [c1, c2],
            ),
          ),
          child: CustomPaint(
            painter: _BackgroundParticlePainter(t),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}

/// --------------------------
/// Decorative particle painter used by the background
/// --------------------------
class _BackgroundParticlePainter extends CustomPainter {
  final double t;
  _BackgroundParticlePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final rnd = math.Random(42);
    for (int i = 0; i < 40; i++) {
      final x = (rnd.nextDouble() * size.width + (t * 120 * math.sin(i))).clamp(0.0, size.width);
      final y = (rnd.nextDouble() * size.height * 0.9);
      final r = 1.0 + rnd.nextDouble() * 3.0;
      paint.color = Colors.white.withOpacity(0.01 + 0.02 * (0.5 + 0.5 * math.sin(t * math.pi + i)));
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BackgroundParticlePainter oldDelegate) => oldDelegate.t != t;
}

/// ============================================================================
/// End of file
/// ============================================================================

