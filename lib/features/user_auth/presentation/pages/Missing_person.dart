// lib/features/user_auth/presentation/pages/Missing_person.dart
//
// Replacement Missing Person reporting & details module.
//
// Features:
//  - Multi-step animated form with validation and step indicator
//  - Image picker (mobile + web) with preview & hero fullscreen
//  - Upload image to Firebase Storage, save document to Firestore
//  - Recent reports preview & details viewer (with call/copy/share placeholder actions)
//  - Animated gradient background and confetti painter (no extra packages required)
//  - Clipboard usage fixed by importing services
//  - Uses Firestore collection 'missing_persons' and fields consistent with other pages
//
// Author: ChatGPT (GPT-5 Thinking mini)
// Date: generated for your project (ensure you check Firebase rules)
//
// NOTE: This file is self-contained and designed to replace your Missing_person.dart.
// ------------------------------------------------------------------------------

import 'dart:async';
import 'dart:io' as io;
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show ImageFilter;
import 'package:flutter/services.dart'; // <- required for Clipboard
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

// -----------------------------------------------------------------------------
// Entry page: MissingPersonPage
// -----------------------------------------------------------------------------
class MissingPersonPage extends StatefulWidget {
  const MissingPersonPage({super.key});

  @override
  State<MissingPersonPage> createState() => _MissingPersonPageState();
}

class _MissingPersonPageState extends State<MissingPersonPage> with TickerProviderStateMixin {
  // Page control for steps
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Form controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _lastContactController = TextEditingController();
  final TextEditingController _relationshipController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _complaintContactController = TextEditingController();
  final TextEditingController _reportedByController = TextEditingController();

  // Image
  io.File? _imageFile;
  Uint8List? _webImageData;
  String? _webImageName;

  // Upload & UI state
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  bool _isSubmitting = false;
  String? _lastSavedDocId;

  // Animations
  late final AnimationController _bgController;
  late final AnimationController _confettiController;
  late final AnimationController _shakeController;

  // Image picker
  final ImagePicker _picker = ImagePicker();

  // Firestore collection reference
  final CollectionReference _collection = FirebaseFirestore.instance.collection('missing_persons');

  String? _stepError; // shows validation error message per step

  // recent stream
  late final Stream<QuerySnapshot> _recentStream;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(vsync: this, duration: const Duration(seconds: 16))..repeat();
    _confettiController = AnimationController(vsync: this, duration: const Duration(seconds: 3));
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 550));

    _recentStream = _collection.orderBy('reported_at', descending: true).limit(12).snapshots();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _bgController.dispose();
    _confettiController.dispose();
    _shakeController.dispose();

    _nameController.dispose();
    _ageController.dispose();
    _genderController.dispose();
    _lastContactController.dispose();
    _relationshipController.dispose();
    _addressController.dispose();
    _complaintContactController.dispose();
    _reportedByController.dispose();
    super.dispose();
  }

  // -----------------------
  // Validation helpers
  // -----------------------
  bool _validateStep(int step) {
    if (step == 0) {
      if (_nameController.text.trim().isEmpty) {
        _setStepError('Please enter the name.');
        return false;
      }
      final age = int.tryParse(_ageController.text.trim());
      if (age == null || age <= 0) {
        _setStepError('Please enter a valid age (positive number).');
        return false;
      }
      if (_genderController.text.trim().isEmpty) {
        _setStepError('Please enter gender.');
        return false;
      }
    } else if (step == 1) {
      if (_lastContactController.text.trim().isEmpty) {
        _setStepError('Please enter last contact details.');
        return false;
      }
      if (_relationshipController.text.trim().isEmpty) {
        _setStepError('Please enter relationship.');
        return false;
      }
      if (_addressController.text.trim().isEmpty) {
        _setStepError('Please enter an address.');
        return false;
      }
    } else if (step == 2) {
      if (_complaintContactController.text.trim().isEmpty) {
        _setStepError('Please enter a contact number for follow-up.');
        return false;
      }
      if (_reportedByController.text.trim().isEmpty) {
        _setStepError('Please enter your name.');
        return false;
      }
    } else if (step == 3) {
      if (!_hasImage()) {
        _setStepError('Please upload a clear image of the person.');
        return false;
      }
    }

    _setStepError(null);
    return true;
  }

  bool _hasImage() {
    return kIsWeb ? _webImageData != null : _imageFile != null;
  }

  void _setStepError(String? msg) {
    setState(() {
      _stepError = msg;
      if (msg != null) _shakeController.forward(from: 0.0);
    });
  }

  // -----------------------
  // Page navigation
  // -----------------------
  void _goToStep(int step) {
    if (step < 0 || step > 3) return;
    setState(() => _currentStep = step);
    _pageController.animateToPage(step, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
  }

  Future<void> _nextStep() async {
    if (!_validateStep(_currentStep)) return;
    if (_currentStep < 3) {
      _goToStep(_currentStep + 1);
    } else {
      await _submitReport();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) _goToStep(_currentStep - 1);
  }

  // -----------------------
  // Image picking
  // -----------------------
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(source: source, imageQuality: 85, maxWidth: 1600);
      if (file == null) return;
      if (kIsWeb) {
        final bytes = await file.readAsBytes();
        setState(() {
          _webImageData = bytes;
          _webImageName = file.name;
        });
      } else {
        setState(() {
          _imageFile = io.File(file.path);
        });
      }
    } catch (e) {
      _showSnack('Error picking image.');
      debugPrint('pickImage error: $e');
    }
  }

  // -----------------------
  // Upload & submit
  // -----------------------
  Future<void> _submitReport() async {
    // validate all steps
    for (int i = 0; i <= 3; i++) {
      if (!_validateStep(i)) {
        _goToStep(i);
        return;
      }
    }

    setState(() {
      _isSubmitting = true;
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    try {
      // create doc id
      final docId = '${DateTime.now().millisecondsSinceEpoch}_${math.Random().nextInt(99999)}';

      // upload image
      String? imageUrl;
      if (_hasImage()) {
        imageUrl = await _uploadImageAndGetUrl(docId);
      }

      final data = <String, dynamic>{
        'id': docId,
        'name': _nameController.text.trim(),
        'age': int.parse(_ageController.text.trim()),
        'gender': _genderController.text.trim(),
        'last_contact': _lastContactController.text.trim(),
        'relationship': _relationshipController.text.trim(),
        'address': _addressController.text.trim(),
        'complaint_contact': _complaintContactController.text.trim(),
        'reported_by': _reportedByController.text.trim(),
        'image_url': imageUrl ?? '',
        'reported_at': DateTime.now(),
      };

      await _collection.doc(docId).set(data);

      setState(() {
        _lastSavedDocId = docId;
      });

      // confetti celebration (simple animation)
      _confettiController.forward(from: 0.0);

      _showSnack('Report submitted successfully.');

      // clear form (keep recent)
      await Future.delayed(const Duration(milliseconds: 400));
      _clearForm(keepRecent: true);
      _goToStep(0);
    } catch (e) {
      _showSnack('Failed to submit. Try again.');
      debugPrint('submitReport error: $e');
    } finally {
      setState(() {
        _isSubmitting = false;
        _isUploading = false;
        _uploadProgress = 0.0;
      });
    }
  }

  Future<String> _uploadImageAndGetUrl(String docId) async {
    final storage = FirebaseStorage.instance;
    Reference ref;
    if (kIsWeb) {
      final fileName = (_webImageName ?? 'webimg_${DateTime.now().millisecondsSinceEpoch}.jpg');
      ref = storage.ref().child('missing_persons').child(docId).child(fileName);
      final uploadTask = ref.putData(_webImageData!, SettableMetadata(contentType: 'image/jpeg'));
      final completer = Completer<String>();
      uploadTask.snapshotEvents.listen((snap) {
        final bytesTransferred = snap.bytesTransferred;
        final totalBytes = snap.totalBytes ?? 1;
        final progress = bytesTransferred / totalBytes;
        setState(() => _uploadProgress = progress);
      }, onError: (e) {
        completer.completeError(e);
      }, onDone: () async {
        final url = await ref.getDownloadURL();
        completer.complete(url);
      });
      return completer.future;
    } else {
      final ext = _imageFile!.path.split('.').last;
      final fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.$ext';
      ref = storage.ref().child('missing_persons').child(docId).child(fileName);
      final uploadTask = ref.putFile(_imageFile!);
      final completer = Completer<String>();
      uploadTask.snapshotEvents.listen((snap) {
        final bytesTransferred = snap.bytesTransferred;
        final totalBytes = snap.totalBytes ?? 1;
        final progress = bytesTransferred / totalBytes;
        setState(() => _uploadProgress = progress);
      }, onError: (e) {
        completer.completeError(e);
      }, onDone: () async {
        final url = await ref.getDownloadURL();
        completer.complete(url);
      });
      return completer.future;
    }
  }

  // -----------------------
  // Utilities
  // -----------------------
  void _clearForm({bool keepRecent = false}) {
    setState(() {
      _nameController.clear();
      _ageController.clear();
      _genderController.clear();
      _lastContactController.clear();
      _relationshipController.clear();
      _addressController.clear();
      _complaintContactController.clear();
      _reportedByController.clear();
      _imageFile = null;
      _webImageData = null;
      _webImageName = null;
      _stepError = null;
      if (!keepRecent) _lastSavedDocId = null;
    });
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  double _sinShake(double t) {
    return math.sin(t * math.pi * 8) * (1 - t);
  }

  // -----------------------
  // UI build
  // -----------------------
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Report Missing Person', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
        backgroundColor: const Color(0xFF646ADA),
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          Positioned.fill(child: _AnimatedBackground(controller: _bgController)),
          Positioned.fill(
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Text('Create a report', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('Fill details step-by-step. Photos help identification.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                    const SizedBox(height: 12),
                    Row(children: [
                      for (int i = 0; i < 4; i++) _buildStepIndicator(i),
                    ]),

                    const SizedBox(height: 14),
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: width > 900 ? 900 : width),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: Colors.white.withOpacity(0.04),
                            border: Border.all(color: Colors.white.withOpacity(0.07)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: 460,
                                    child: PageView(
                                      controller: _pageController,
                                      physics: const NeverScrollableScrollPhysics(),
                                      children: [
                                        _buildStepPersonal(),
                                        _buildStepLastSeen(),
                                        _buildStepReporter(),
                                        _buildStepPhoto(),
                                      ],
                                    ),
                                  ),
                                  // step error with shake
                                  AnimatedBuilder(
                                    animation: _shakeController,
                                    builder: (context, child) {
                                      final progress = _shakeController.value;
                                      final offset = _sinShake(progress) * 8;
                                      return Transform.translate(
                                        offset: Offset(offset, 0),
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: _stepError != null
                                              ? Text(_stepError!, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))
                                              : const SizedBox.shrink(),
                                        ),
                                      );
                                    },
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    child: Row(
                                      children: [
                                        if (_currentStep > 0)
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: _previousStep,
                                              style: OutlinedButton.styleFrom(
                                                side: BorderSide(color: Colors.white.withOpacity(0.12)),
                                                foregroundColor: Colors.white,
                                              ),
                                              child: const Text('Back'),
                                            ),
                                          ),
                                        if (_currentStep > 0) const SizedBox(width: 10),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: _isSubmitting ? null : _nextStep,
                                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF646ADA)),
                                            child: _isSubmitting
                                                ? Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: const [
                                                      SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                                                      SizedBox(width: 12),
                                                      Text('Processing...')
                                                    ],
                                                  )
                                                : Text(_currentStep < 3 ? 'Continue' : 'Submit Report'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),
                    _buildSubmitRow(),
                    const SizedBox(height: 24),
                    _buildRecentReportsPreview(),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
          // confetti overlay
          Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _ConfettiPainter(progress: _confettiController)))),
        ],
      ),
    );
  }

  // Step indicator widget
  Widget _buildStepIndicator(int index) {
    final active = index == _currentStep;
    final filled = index < _currentStep;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: filled ? const LinearGradient(colors: [Color(0xFF6A5ACD), Color(0xFF00C6FF)]) : null,
            color: (!filled && !active) ? Colors.white12 : null,
            boxShadow: filled ? [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 6, offset: const Offset(0, 4))] : null,
          ),
        ),
      ),
    );
  }

  // Step 0: personal
  Widget _buildStepPersonal() {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 6),
        Text('Personal Information', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _InputRow(icon: Icons.person, label: 'Name', child: _buildTextField(_nameController, hint: 'Full name')),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _InputRow(icon: Icons.calendar_today, label: 'Age', child: _buildTextField(_ageController, hint: 'Age', keyboardType: TextInputType.number))),
          const SizedBox(width: 10),
          Expanded(child: _InputRow(icon: Icons.transgender, label: 'Gender', child: _buildTextField(_genderController, hint: 'Male / Female / Other'))),
        ]),
        const SizedBox(height: 6),
        const Text('Tip: Accurate age and gender speed up matching.', style: TextStyle(color: Colors.white70, fontSize: 12)),
      ]),
    );
  }

  // Step 1: last seen
  Widget _buildStepLastSeen() {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 6),
        Text('Last Seen Details', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _InputRow(icon: Icons.place, label: 'Last Contact', child: _buildTextField(_lastContactController, hint: 'Where / when was the person last seen?')),
        const SizedBox(height: 10),
        _InputRow(icon: Icons.people, label: 'Relationship', child: _buildTextField(_relationshipController, hint: 'Relationship to person')),
        const SizedBox(height: 10),
        _InputRow(icon: Icons.home, label: 'Address', child: _buildTextField(_addressController, hint: 'Full address or landmark')),
        const SizedBox(height: 6),
        const Text('Tip: Provide nearby landmarks for easier locating.', style: TextStyle(color: Colors.white70, fontSize: 12)),
      ]),
    );
  }

  // Step 2: reporter
  Widget _buildStepReporter() {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 6),
        Text('Reporter Details', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _InputRow(icon: Icons.phone, label: 'Complaint Contact', child: _buildTextField(_complaintContactController, hint: 'Phone number for follow-up', keyboardType: TextInputType.phone)),
        const SizedBox(height: 10),
        _InputRow(icon: Icons.person_outline, label: 'Reported By', child: _buildTextField(_reportedByController, hint: 'Your full name')),
        const SizedBox(height: 8),
        const Text('We will only use this to contact you for updates.', style: TextStyle(color: Colors.white70, fontSize: 12)),
      ]),
    );
  }

  // Step 3: photo
  Widget _buildStepPhoto() {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 6),
        Text('Upload Photo', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        const Text('Upload a clear headshot or full-body photo. Photos greatly increase chances of identification.', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 16),
        Center(
          child: GestureDetector(
            onTap: _hasImage() ? () => _openFullImagePreview() : null,
            child: Hero(
              tag: 'missing_person_preview',
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: _buildImagePreviewContent(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButtonCircle(icon: Icons.photo_library, label: 'Gallery', onTap: () => _pickImage(ImageSource.gallery)),
            const SizedBox(width: 12),
            IconButtonCircle(icon: Icons.camera_alt, label: 'Camera', onTap: () => _pickImage(ImageSource.camera)),
            const SizedBox(width: 12),
            IconButtonCircle(icon: Icons.delete_forever, label: 'Clear', onTap: () {
              setState(() {
                _imageFile = null;
                _webImageData = null;
                _webImageName = null;
              });
            }),
          ],
        ),
        const SizedBox(height: 12),
        if (_isUploading)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: LinearProgressIndicator(value: _uploadProgress, minHeight: 8),
          ),
        const SizedBox(height: 8),
      ]),
    );
  }

  Widget _buildImagePreviewContent() {
    if (_hasImage()) {
      if (kIsWeb && _webImageData != null) {
        return ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(_webImageData!, fit: BoxFit.cover, width: 220, height: 220));
      } else if (!kIsWeb && _imageFile != null) {
        return ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(_imageFile!, fit: BoxFit.cover, width: 220, height: 220));
      }
    }
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: const [
        Icon(Icons.photo_camera, color: Colors.white54, size: 42),
        SizedBox(height: 6),
        Text('No image', style: TextStyle(color: Colors.white54))
      ]),
    );
  }

  Future<void> _openFullImagePreview() async {
    if (!_hasImage()) return;
    await Navigator.push(context, PageRouteBuilder(pageBuilder: (_, __, ___) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: Center(
          child: Hero(
            tag: 'missing_person_preview',
            child: kIsWeb && _webImageData != null ? Image.memory(_webImageData!, fit: BoxFit.contain) : Image.file(_imageFile!, fit: BoxFit.contain),
          ),
        ),
      );
    }));
  }

  // Submit row with reset
  Widget _buildSubmitRow() {
    final primary = const Color(0xFF646ADA);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitReport,
                icon: const Icon(Icons.send),
                label: _isSubmitting ? const Text('Submitting...') : const Text('Submit Now'),
                style: ElevatedButton.styleFrom(backgroundColor: primary, padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: _clearForm,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  // Recent reports horizontal preview
  Widget _buildRecentReportsPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent reports', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        SizedBox(
          height: 220,
          child: StreamBuilder<QuerySnapshot>(
            stream: _recentStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 4,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) => _buildRecentPlaceholderCard(),
                );
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(child: Text('No reports yet', style: TextStyle(color: Colors.white70)));
              }
              final docs = snapshot.data!.docs;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final data = doc.data() as Map<String, dynamic>;
                  final name = (data['name'] ?? '').toString();
                  final age = (data['age'] ?? '').toString();
                  final imageUrl = (data['image_url'] ?? '').toString();
                  final id = (data['id'] ?? '').toString();
                  return _RecentReportCard(
                    title: name,
                    subtitle: 'Age: $age',
                    imageUrl: imageUrl,
                    onTap: () => _openReportDetails(doc.id),
                    recent: id == _lastSavedDocId,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecentPlaceholderCard() {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12)),
      child: Column(children: [
        Container(height: 110, width: double.infinity, color: Colors.white10),
        const SizedBox(height: 8),
        Container(height: 14, width: 120, color: Colors.white10),
        const SizedBox(height: 6),
        Container(height: 12, width: 80, color: Colors.white10),
      ]),
    );
  }

  void _openReportDetails(String docId) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const MissingPersonDetailsPageWrapper()));
  }
}

// ------------------------- Sub-widgets & utilities -------------------------

class _InputRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget child;
  const _InputRow({required this.icon, required this.label, required this.child, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: Colors.white70),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 6),
          child,
        ]),
      ),
    ]);
  }
}

Widget _buildTextField(TextEditingController controller, {String? hint, TextInputType? keyboardType}) {
  return TextField(
    controller: controller,
    keyboardType: keyboardType,
    style: const TextStyle(color: Colors.white),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38),
      filled: true,
      fillColor: Colors.white.withOpacity(0.03),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
  );
}

class IconButtonCircle extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const IconButtonCircle({required this.icon, required this.label, required this.onTap, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), shape: BoxShape.circle),
          padding: const EdgeInsets.all(14),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
      const SizedBox(height: 6),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ]);
  }
}

class _RecentReportCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageUrl;
  final VoidCallback onTap;
  final bool recent;

  const _RecentReportCard({required this.title, required this.subtitle, required this.imageUrl, required this.onTap, required this.recent, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.white.withOpacity(0.03), border: Border.all(color: recent ? Colors.amber : Colors.white12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: imageUrl.isNotEmpty
                  ? Image.network(imageUrl, fit: BoxFit.cover, width: double.infinity, loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      final p = progress.expectedTotalBytes == null ? 0.0 : progress.cumulativeBytesLoaded / (progress.expectedTotalBytes ?? 1);
                      return Stack(children: [Container(color: Colors.white10), Center(child: CircularProgressIndicator(value: p))]);
                    }, errorBuilder: (_, __, ___) {
                      return Container(color: Colors.white10, child: const Center(child: Icon(Icons.broken_image, color: Colors.white30)));
                    })
                  : Container(color: Colors.white10, child: const Center(child: Icon(Icons.person, color: Colors.white30))),
            ),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ]),
      ),
    );
  }
}

// MissingPersonDetailsPage wrapper to show enhanced details
class MissingPersonDetailsPageWrapper extends StatelessWidget {
  const MissingPersonDetailsPageWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Missing Persons'), backgroundColor: const Color(0xFF646ADA)),
      body: const _MissingPersonDetailsInternal(),
    );
  }
}

class _MissingPersonDetailsInternal extends StatefulWidget {
  const _MissingPersonDetailsInternal({Key? key}) : super(key: key);

  @override
  State<_MissingPersonDetailsInternal> createState() => _MissingPersonDetailsInternalState();
}

class _MissingPersonDetailsInternalState extends State<_MissingPersonDetailsInternal> {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('missing_persons');

  final TextEditingController _searchController = TextEditingController();
  String _filter = '';
  String _sortBy = 'reported_at'; // default sort (descending)

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final name = (data['name'] ?? '').toString();
    final age = (data['age'] ?? '').toString();
    final gender = (data['gender'] ?? '').toString();
    final lastContact = (data['last_contact'] ?? '').toString();
    final imageUrl = (data['image_url'] ?? '').toString();
    final reportedBy = (data['reported_by'] ?? '').toString();
    final complaintContact = (data['complaint_contact'] ?? '').toString();

    return Card(
      color: Colors.white10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 6,
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: InkWell(
        onTap: () => _openDetailDialog(data),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Hero(
              tag: data['id'] ?? doc.id,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageUrl.isNotEmpty
                    ? Image.network(imageUrl, width: 110, height: 110, fit: BoxFit.cover, loadingBuilder: (c, child, progress) {
                        if (progress == null) return child;
                        final p = progress.expectedTotalBytes == null ? 0.0 : progress.cumulativeBytesLoaded / (progress.expectedTotalBytes ?? 1);
                        return Container(width: 110, height: 110, color: Colors.white12, child: Center(child: CircularProgressIndicator(value: p)));
                      }, errorBuilder: (_, __, ___) {
                        return Container(width: 110, height: 110, color: Colors.white12, child: const Center(child: Icon(Icons.broken_image, color: Colors.white30)));
                      })
                    : Container(width: 110, height: 110, color: Colors.white12, child: const Center(child: Icon(Icons.person, color: Colors.white30))),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 7),
                Text('Age: $age • Gender: $gender', style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text('Last seen: $lastContact', style: const TextStyle(color: Color.fromARGB(255, 249, 248, 248))),
                const SizedBox(height: 8),
                Row(children: [
                  ElevatedButton.icon(onPressed: () => _callNumber(complaintContact), icon: const Icon(Icons.call), label: const Text('Call'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF646ADA))),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(onPressed: () => _copyToClipboard(context, complaintContact), icon: const Icon(Icons.copy), label: const Text('Copy')),
                  const SizedBox(width: 8),
                  TextButton(onPressed: () => _openDetailDialog(data), child: const Text('View')),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _callNumber(String number) async {
    if (number.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No contact number available.')));
      return;
    }
    // In real app: use url_launcher to call phone. Placeholder:
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Call $number (placeholder)')));
  }

  Future<void> _copyToClipboard(BuildContext ctx, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
  }

  void _openDetailDialog(Map<String, dynamic> data) {
    showDialog(context: context, builder: (context) {
      final imageUrl = (data['image_url'] ?? '').toString();
      return Dialog(
        backgroundColor: Colors.black87,
        child: SizedBox(
          width: 700,
          height: 520,
          child: Column(children: [
            Expanded(
              child: Hero(
                tag: data['id'] ?? data['name'],
                child: imageUrl.isNotEmpty
                    ? Image.network(imageUrl, fit: BoxFit.contain, width: double.infinity, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image)))
                    : const Center(child: Icon(Icons.person, size: 200, color: Colors.white30)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(children: [
                Text(data['name'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Age: ${data['age'] ?? ''} • Gender: ${data['gender'] ?? ''}', style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text('Last seen: ${data['last_contact'] ?? ''}', style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text('Reported by: ${data['reported_by'] ?? ''}', style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 10),
                ElevatedButton.icon(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close), label: const Text('Close'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF646ADA))),
              ]),
            )
          ]),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _filter = v.toLowerCase()),
                decoration: InputDecoration(hintText: 'Search by name, gender or contact', filled: true, fillColor: Colors.white10, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(onPressed: () => setState(() => _sortBy = 'reported_at'), icon: const Icon(Icons.sort), label: const Text('Sort')), // placeholder sort
          ]),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _collection.orderBy(_sortBy, descending: true).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('No records found', style: TextStyle(color: Colors.white70)));
              }
              final docs = snapshot.data!.docs.where((doc) {
                if (_filter.isEmpty) return true;
                final data = (doc.data() as Map<String, dynamic>);
                final name = (data['name'] ?? '').toString().toLowerCase();
                final gender = (data['gender'] ?? '').toString().toLowerCase();
                final phone = (data['complaint_contact'] ?? '').toString().toLowerCase();
                return name.contains(_filter) || gender.contains(_filter) || phone.contains(_filter);
              }).toList();
              if (docs.isEmpty) {
                return const Center(child: Text('No records found', style: TextStyle(color: Colors.white70)));
              }
              return ListView.builder(itemCount: docs.length, itemBuilder: (context, index) => _buildCard(docs[index]));
            },
          ),
        ),
      ]),
    );
  }
}

// ----------------------- Decorative/Animated Widgets -----------------------

// Confetti painter (simple)
class _ConfettiPainter extends CustomPainter {
  final Animation<double> progress;
  _ConfettiPainter({required AnimationController progress}) : progress = progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0) return;
    final rnd = math.Random(123456);
    final count = 60;
    for (int i = 0; i < count; i++) {
      final px = rnd.nextDouble();
      final x = size.width * px;
      final y = size.height * ((1.0 - t) + rnd.nextDouble() * t);
      final w = 4 + rnd.nextDouble() * 8;
      final color = Colors.primaries[i % Colors.primaries.length].withOpacity(0.9 * (1.0 - t));
      final paint = Paint()..color = color;
      final rect = Rect.fromCenter(center: Offset(x, y), width: w, height: w * 0.6);
      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.rotate(rnd.nextDouble() * 2 * math.pi + t * math.pi);
      canvas.translate(-rect.center.dx, -rect.center.dy);
      canvas.drawRect(rect, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => oldDelegate.progress.value != progress.value;
}

// Animated gradient background + subtle particles
class _AnimatedBackground extends StatelessWidget {
  final AnimationController controller;
  const _AnimatedBackground({required this.controller, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(animation: controller, builder: (context, child) {
      final t = controller.value;
      final c1 = Color.lerp(const Color(0xFF1E1F52), const Color(0xFF2A2F72), (0.5 + 0.5 * math.sin(t * math.pi)))!;
      final c2 = Color.lerp(const Color(0xFF0B84FF), const Color(0xFF00C6FF), (0.5 + 0.5 * math.cos(t * math.pi)))!;
      return Container(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c1, c2])),
        child: CustomPaint(painter: _ParticlePainter(progress: t)),
      );
    });
  }
}

class _ParticlePainter extends CustomPainter {
  final double progress;
  _ParticlePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final rnd = math.Random(42);
    for (int i = 0; i < 40; i++) {
      final x = (rnd.nextDouble() * size.width + (progress * 200 * math.sin(i))).clamp(0.0, size.width);
      final y = (rnd.nextDouble() * size.height);
      final r = 1.5 + rnd.nextDouble() * 2.5;
      paint.color = Colors.white.withOpacity(0.02 + 0.03 * math.sin(progress * 2 * math.pi + i));
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => oldDelegate.progress != progress;
}
