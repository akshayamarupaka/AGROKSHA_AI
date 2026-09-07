import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/community_models.dart';
import '../models/models.dart';
import '../utils/app_provider.dart';
import '../services/community_service.dart';
import '../services/voice_service.dart';

class CreateCommunityPostScreen extends StatefulWidget {
  final CommunityPost? editPost;

  const CreateCommunityPostScreen({super.key, this.editPost});

  @override
  State<CreateCommunityPostScreen> createState() => _CreateCommunityPostScreenState();
}

class _CreateCommunityPostScreenState extends State<CreateCommunityPostScreen> {
  final _titleCtrl = TextEditingController();
  final _questionCtrl = TextEditingController();
  String _selectedCrop = 'General';
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isRecording = false;
  int _voiceDuration = 0;
  String? _voiceTranscript;
  bool _isSubmitting = false;
  List<String> _existingPhotoUrls = [];

  final List<String> _cropsList = [
    'General',
    'Paddy',
    'Cotton',
    'Chilli',
    'Maize',
    'Tomato',
    'Groundnut',
    'Red Gram',
    'Bengal Gram',
    'Mango',
    'Banana',
    'Turmeric',
    'Vegetables'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.editPost != null) {
      _titleCtrl.text = widget.editPost!.title ?? '';
      _questionCtrl.text = widget.editPost!.questionText;
      _selectedCrop = widget.editPost!.crop ?? 'General';
      _existingPhotoUrls = List.from(widget.editPost!.photoUrls);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _questionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.camera, imageQuality: 70);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  void _toggleVoiceRecording() async {
    final provider = context.read<AppProvider>();
    final voice = VoiceService();

    if (_isRecording) {
      await voice.stopListening();
      setState(() => _isRecording = false);
    } else {
      setState(() {
        _isRecording = true;
        _voiceDuration = 5; // Simulated duration
      });

      voice.startListening(
        onResult: (text) {
          if (mounted) {
            setState(() {
              _voiceTranscript = text;
              if (_questionCtrl.text.isEmpty) {
                _questionCtrl.text = text;
              }
            });
          }
        },
        language: provider.language,
      );
    }
  }

  Future<void> _submitPost() async {
    final title = _titleCtrl.text.trim();
    final text = _questionCtrl.text.trim();

    if (text.isEmpty && _imageFile == null && _voiceTranscript == null && _existingPhotoUrls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please describe your farming query using text, voice, or photo.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final provider = context.read<AppProvider>();
      final user = provider.currentUser;
      if (user == null) throw Exception('User not logged in');

      // 1. Upload image if selected
      List<String> photoUrls = List.from(_existingPhotoUrls);
      if (_imageFile != null) {
        final bytes = await _imageFile!.readAsBytes();
        final filename = 'community_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final url = await CommunityService().uploadCommunityMedia(bytes, filename);
        if (url != null) {
          photoUrls.add(url);
        }
      }

      bool success = false;
      if (widget.editPost != null) {
        // Edit mode
        success = await CommunityService().editPost(
          postId: widget.editPost!.id,
          title: title.isNotEmpty ? title : 'Discussion Query',
          text: text,
          crop: _selectedCrop,
          photoUrls: photoUrls,
        );
      } else {
        // Create mode
        final post = await CommunityService().createPost(
          user: user,
          title: title.isNotEmpty ? title : 'Discussion Query',
          questionText: text.isNotEmpty ? text : (_voiceTranscript ?? 'Farming Query'),
          crop: _selectedCrop,
          photoUrls: photoUrls,
          voiceDuration: _voiceDuration,
          voiceTranscript: _voiceTranscript,
        );
        success = post != null;
      }

      if (mounted && success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.editPost != null ? 'Post updated successfully!' : 'Discussion posted to Rythu Sangam community!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to post: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      appBar: AppBar(
        title: Text(widget.editPost != null ? 'Edit Post' : 'Ask Rythu Sangam', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF1B5E20),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Details card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'What is happening on your farm?',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
                  ),
                  const SizedBox(height: 12),
                  
                  // Title Input
                  TextField(
                    controller: _titleCtrl,
                    decoration: InputDecoration(
                      labelText: 'Title / Subject',
                      hintText: 'e.g. Cotton Leaf disease outbreak',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Crop Dropdown Selection
                  DropdownButtonFormField<String>(
                    value: _selectedCrop,
                    decoration: InputDecoration(
                      labelText: 'Select Crop',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _cropsList.map((crop) {
                      return DropdownMenuItem<String>(
                        value: crop,
                        child: Text(crop),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCrop = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Content Input
                  TextField(
                    controller: _questionCtrl,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: 'Description / Question',
                      hintText: 'e.g. My paddy leaf tips are turning brown and drying...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.all(14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Media attachment buttons (Camera, Voice)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.camera_alt_rounded, color: Colors.white),
                    label: Text(_imageFile == null ? 'Take Photo' : 'Change Photo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E9659),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _toggleVoiceRecording,
                    icon: Icon(_isRecording ? Icons.stop_rounded : Icons.mic_rounded, color: Colors.white),
                    label: Text(_isRecording ? 'Stop Voice' : 'Record Voice'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isRecording ? Colors.red : const Color(0xFF1B5E20),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Previews
            if (_imageFile != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(_imageFile!, height: 180, width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: 16),
            ] else if (_existingPhotoUrls.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(_existingPhotoUrls.first, height: 180, width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: 16),
            ],

            if (_voiceTranscript != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.record_voice_over_rounded, color: Color(0xFF1B5E20)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Voice Recorded: "${_voiceTranscript}"',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1B5E20)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitPost,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isSubmitting
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(widget.editPost != null ? 'Update Post' : 'Post to Community', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
