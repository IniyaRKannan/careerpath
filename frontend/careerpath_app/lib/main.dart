import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'services/api_service.dart';

void main() {
  runApp(const CareerPathApp());
}

class _AppColors {
  static const Color background = Color(0xFF0A1120);
  static const Color surface = Color(0xFF111C33);
  static const Color surfaceBorder = Color(0xFF1E2D4A);
  static const Color accent = Color(0xFF3B82F6);
  static const Color accentLight = Color(0xFF60A5FA);
  static const Color heading = Color(0xFFF8FAFC);
  static const Color mutedText = Color(0xFF94A3B8);
}

class CareerPathApp extends StatelessWidget {
  const CareerPathApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CareerPath AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: _AppColors.accent,
          surface: _AppColors.surface,
          onPrimary: Colors.white,
          onSurface: _AppColors.heading,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _AppColors.accent,
            foregroundColor: Colors.white,
            disabledBackgroundColor: _AppColors.surfaceBorder,
            disabledForegroundColor: _AppColors.mutedText,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      home: const LandingPage(),
    );
  }
}

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  void _showPlaceholderMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: _AppColors.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: _AppColors.surfaceBorder),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 680;
          final double horizontalPadding = isMobile ? 20 : 40;

          return SingleChildScrollView(
            child: Column(
              children: [
                _NavBar(
                  isMobile: isMobile,
                  horizontalPadding: horizontalPadding,
                  onNavTap: (label) => _showPlaceholderMessage(
                    context,
                    '$label page is coming soon.',
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1160),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: Column(
                        children: [
                          SizedBox(height: isMobile ? 48 : 80),
                          _HeroSection(
                            isMobile: isMobile,
                            onGetStarted: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (context) =>
                                      const ResumeUploadPage(),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: isMobile ? 56 : 88),
                          _FeaturesSection(maxWidth: constraints.maxWidth),
                          SizedBox(height: isMobile ? 56 : 88),
                        ],
                      ),
                    ),
                  ),
                ),
                _Footer(horizontalPadding: horizontalPadding),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({
    required this.isMobile,
    required this.horizontalPadding,
    required this.onNavTap,
  });

  final bool isMobile;
  final double horizontalPadding;
  final ValueChanged<String> onNavTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: _AppColors.surfaceBorder, width: 1),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 18,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.explore_outlined,
                      color: _AppColors.accent,
                      size: 28,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'CareerPath AI',
                      style: TextStyle(
                        color: _AppColors.heading,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                if (isMobile)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.menu, color: _AppColors.heading),
                    color: _AppColors.surface,
                    onSelected: onNavTap,
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'Home', child: Text('Home')),
                      PopupMenuItem(value: 'About', child: Text('About')),
                      PopupMenuItem(value: 'Login', child: Text('Login')),
                    ],
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _NavLink(label: 'Home', onTap: () => onNavTap('Home')),
                      const SizedBox(width: 12),
                      _NavLink(label: 'About', onTap: () => onNavTap('About')),
                      const SizedBox(width: 16),
                      OutlinedButton(
                        onPressed: () => onNavTap('Login'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _AppColors.heading,
                          side: const BorderSide(color: _AppColors.accent),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Login',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: _AppColors.mutedText,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.isMobile,
    required this.onGetStarted,
  });

  final bool isMobile;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: _AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _AppColors.surfaceBorder),
            ),
            child: const Text(
              'AI-Powered Career Guidance',
              style: TextStyle(
                color: _AppColors.accentLight,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Your skills today.\nYour dream career tomorrow.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _AppColors.heading,
              fontSize: isMobile ? 34 : 52,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Understand your strengths, discover skill gaps and build a '
            'personalized roadmap to your target career.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _AppColors.mutedText,
              fontSize: isMobile ? 16 : 18,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 36),
          ElevatedButton(
            onPressed: onGetStarted,
            child: const Text('Get Started'),
          ),
        ],
      ),
    );
  }
}

class _FeatureData {
  const _FeatureData({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

class _FeaturesSection extends StatelessWidget {
  const _FeaturesSection({required this.maxWidth});

  final double maxWidth;

  static const List<_FeatureData> _features = [
    _FeatureData(
      icon: Icons.description_outlined,
      title: 'Resume Analysis',
      description:
          'Upload your resume to extract and organize your existing technical '
          'and soft skills.',
    ),
    _FeatureData(
      icon: Icons.analytics_outlined,
      title: 'Skill Gap Analysis',
      description:
          'Compare your current profile against your target role to clearly '
          'identify missing skills.',
    ),
    _FeatureData(
      icon: Icons.route_outlined,
      title: 'Personalized Learning Roadmap',
      description:
          'Get a structured, step-by-step learning plan tailored to your '
          'career goals.',
    ),
    _FeatureData(
      icon: Icons.trending_up_outlined,
      title: 'Current Industry Insights',
      description:
          'Stay aligned with up-to-date industry expectations and real-world '
          'role requirements.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final int crossAxisCount = maxWidth >= 1024
        ? 4
        : maxWidth >= 640
            ? 2
            : 1;

    return Column(
      children: [
        const Text(
          'Everything you need to plan your next step',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _AppColors.heading,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Clear, structured guidance from resume review to career readiness.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _AppColors.mutedText,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 36),
        LayoutBuilder(
          builder: (context, constraints) {
            const double spacing = 20;
            final double cardWidth =
                (constraints.maxWidth - (spacing * (crossAxisCount - 1))) /
                    crossAxisCount;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: _features
                  .map(
                    (feature) => SizedBox(
                      width: cardWidth,
                      child: _FeatureCard(feature: feature),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature});

  final _FeatureData feature;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0x263B82F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              feature.icon,
              color: _AppColors.accentLight,
              size: 26,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            feature.title,
            style: const TextStyle(
              color: _AppColors.heading,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            feature.description,
            style: const TextStyle(
              color: _AppColors.mutedText,
              fontSize: 14,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.horizontalPadding});

  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: _AppColors.surfaceBorder, width: 1),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 28,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'CareerPath AI',
                  style: TextStyle(
                    color: _AppColors.heading,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'A RAG-based career guidance platform helping students '
                  'identify skill gaps and build personalized learning roadmaps.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _AppColors.mutedText,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ResumeUploadPage extends StatefulWidget {
  const ResumeUploadPage({super.key});

  @override
  State<ResumeUploadPage> createState() => _ResumeUploadPageState();
}

class _ResumeUploadPageState extends State<ResumeUploadPage> {
  PlatformFile? _selectedFile;
  int? _selectedFileSize;
  String? _errorMessage;
  bool _isPicking = false;
  bool _isUploading = false;

  Future<void> _uploadAndContinue() async {
    final PlatformFile? selectedFile = _selectedFile;
    if (selectedFile == null || _isUploading) return;

    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });

    try {
      final bytes = await selectedFile.readAsBytes();
      final ResumeUploadDto uploaded = await ApiService.uploadResume(
        filename: selectedFile.name,
        bytes: bytes,
      );
      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => CareerSelectionPage(
            resumeFileName: uploaded.filename,
            uploadedResume: uploaded,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Could not upload resume to server at ${ApiService.baseUrl}. '
            'Make sure the FastAPI backend is running.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Future<void> _pickResumeFile() async {
    if (_isPicking) return;

    setState(() {
      _isPicking = true;
      _errorMessage = null;
    });

    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'docx'],
      );

      if (!mounted) return;

      if (file == null) {
        return;
      }

      final String lowerName = file.name.toLowerCase();
      final bool isSupported =
          lowerName.endsWith('.pdf') || lowerName.endsWith('.docx');

      if (!isSupported) {
        setState(() {
          _selectedFile = null;
          _selectedFileSize = null;
          _errorMessage =
              'Unsupported file "${file.name}". Please select a PDF or DOCX file.';
        });
        return;
      }

      final int fileSize = (await file.length()) ?? 0;
      if (!mounted) return;

      setState(() {
        _selectedFile = file;
        _selectedFileSize = fileSize;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not open file picker. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }

  void _removeSelectedFile() {
    setState(() {
      _selectedFile = null;
      _selectedFileSize = null;
      _errorMessage = null;
    });
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final PlatformFile? selectedFile = _selectedFile;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 680;
          final double horizontalPadding = isMobile ? 20 : 40;

          return SingleChildScrollView(
            child: Column(
              children: [
                _PageHeader(horizontalPadding: horizontalPadding),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: isMobile ? 40 : 64,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Upload Your Resume',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _AppColors.heading,
                              fontSize: isMobile ? 28 : 38,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'We use your resume to identify your current skills, '
                            'compare them against industry expectations, and '
                            'highlight any skill gaps for your target role.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _AppColors.mutedText,
                              fontSize: isMobile ? 15 : 16,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 36),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 20 : 40,
                              vertical: isMobile ? 36 : 52,
                            ),
                            decoration: BoxDecoration(
                              color: _AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _AppColors.accent,
                                width: 1.5,
                              ),
                            ),
                            child: selectedFile == null
                                ? Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: const Color(0x263B82F6),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: const Icon(
                                          Icons.cloud_upload_outlined,
                                          color: _AppColors.accentLight,
                                          size: 44,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      const Text(
                                        'Drag and drop your resume here',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: _AppColors.heading,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'or select a file from your device',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: _AppColors.mutedText,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      OutlinedButton.icon(
                                        onPressed:
                                            _isPicking ? null : _pickResumeFile,
                                        icon: const Icon(
                                          Icons.folder_open_outlined,
                                          size: 18,
                                        ),
                                        label: Text(
                                          _isPicking
                                              ? 'Opening...'
                                              : 'Browse Files',
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: _AppColors.heading,
                                          side: const BorderSide(
                                            color: _AppColors.accent,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 24,
                                            vertical: 14,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      const Text(
                                        'Supported formats: PDF, DOCX',
                                        style: TextStyle(
                                          color: _AppColors.mutedText,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: const Color(0x263B82F6),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: const Icon(
                                          Icons.description_outlined,
                                          color: _AppColors.accentLight,
                                          size: 44,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        selectedFile.name,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: _AppColors.heading,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        _formatFileSize(_selectedFileSize ?? 0),
                                        style: const TextStyle(
                                          color: _AppColors.mutedText,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      Wrap(
                                        alignment: WrapAlignment.center,
                                        spacing: 12,
                                        runSpacing: 12,
                                        children: [
                                          OutlinedButton.icon(
                                            onPressed: _isPicking
                                                ? null
                                                : _pickResumeFile,
                                            icon: const Icon(
                                              Icons.swap_horiz,
                                              size: 18,
                                            ),
                                            label: Text(
                                              _isPicking
                                                  ? 'Opening...'
                                                  : 'Replace File',
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor:
                                                  _AppColors.heading,
                                              side: const BorderSide(
                                                color: _AppColors.accent,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 20,
                                                vertical: 12,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                          ),
                                          TextButton.icon(
                                            onPressed: _removeSelectedFile,
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              size: 18,
                                            ),
                                            label: const Text('Remove'),
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  const Color(0xFFF87171),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                          ),
                          if (_errorMessage != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0x1FEF4444),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFEF4444),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    color: Color(0xFFF87171),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: const TextStyle(
                                        color: Color(0xFFFCA5A5),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 32),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              onPressed: (selectedFile == null || _isUploading)
                                  ? null
                                  : _uploadAndContinue,
                              child: Text(
                                _isUploading ? 'Uploading...' : 'Continue',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.horizontalPadding});

  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: _AppColors.surfaceBorder,
            width: 1,
          ),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 16,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Back'),
                  style: TextButton.styleFrom(
                    foregroundColor: _AppColors.heading,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.explore_outlined,
                      color: _AppColors.accent,
                      size: 24,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'CareerPath AI',
                      style: TextStyle(
                        color: _AppColors.heading,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CareerOption {
  const _CareerOption({
    this.id,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String? id;
  final String title;
  final String description;
  final IconData icon;
}

IconData _iconForKey(String key) {
  switch (key) {
    case 'psychology':
      return Icons.psychology_outlined;
    case 'science':
      return Icons.science_outlined;
    case 'bar_chart':
      return Icons.bar_chart_outlined;
    case 'hub':
      return Icons.hub_outlined;
    case 'code':
      return Icons.code_outlined;
    case 'dns':
      return Icons.dns_outlined;
    case 'web':
      return Icons.web_outlined;
    case 'cloud':
      return Icons.cloud_outlined;
    case 'analytics':
      return Icons.analytics_outlined;
    case 'storage':
      return Icons.storage_outlined;
    case 'cloud_queue':
      return Icons.cloud_queue_outlined;
    case 'workspace_premium':
      return Icons.workspace_premium_outlined;
    default:
      return Icons.work_outline;
  }
}

class CareerSelectionPage extends StatefulWidget {
  const CareerSelectionPage({
    super.key,
    required this.resumeFileName,
    this.uploadedResume,
  });

  final String resumeFileName;
  final ResumeUploadDto? uploadedResume;

  @override
  State<CareerSelectionPage> createState() => _CareerSelectionPageState();
}

class _CareerSelectionPageState extends State<CareerSelectionPage> {
  static const List<_CareerOption> _defaultCareers = [
    _CareerOption(
      title: 'AI Engineer',
      description:
          'Build and deploy intelligent systems powered by LLMs, RAG '
          'pipelines, and generative AI.',
      icon: Icons.psychology_outlined,
    ),
    _CareerOption(
      title: 'Data Scientist',
      description:
          'Extract insights from complex datasets using statistical modeling '
          'and predictive analytics.',
      icon: Icons.science_outlined,
    ),
    _CareerOption(
      title: 'Data Analyst',
      description:
          'Transform raw data into clear dashboards, reports, and actionable '
          'business decisions.',
      icon: Icons.bar_chart_outlined,
    ),
    _CareerOption(
      title: 'Machine Learning Engineer',
      description:
          'Design, train, and scale production machine learning models and '
          'automated data pipelines.',
      icon: Icons.hub_outlined,
    ),
    _CareerOption(
      title: 'Software Developer',
      description:
          'Build reliable, maintainable applications across desktop, mobile, '
          'and web platforms.',
      icon: Icons.code_outlined,
    ),
    _CareerOption(
      title: 'Backend Developer',
      description:
          'Architect APIs, databases, and server-side services that power '
          'scalable applications.',
      icon: Icons.dns_outlined,
    ),
    _CareerOption(
      title: 'Frontend Developer',
      description:
          'Craft responsive, accessible, and interactive user interfaces for '
          'modern web applications.',
      icon: Icons.web_outlined,
    ),
    _CareerOption(
      title: 'Cloud Engineer',
      description:
          'Design, automate, and manage resilient cloud infrastructure and '
          'deployment pipelines.',
      icon: Icons.cloud_outlined,
    ),
  ];

  final TextEditingController _searchController = TextEditingController();
  List<_CareerOption> _careers = _defaultCareers;
  String _searchQuery = '';
  String? _selectedCareerTitle;
  String? _selectedCareerId;

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  Future<void> _loadRoles() async {
    try {
      final List<JobRoleDto> roles = await ApiService.fetchRoles();
      if (!mounted || roles.isEmpty) return;
      setState(() {
        _careers = roles
            .map(
              (r) => _CareerOption(
                id: r.id,
                title: r.title,
                description: r.description,
                icon: _iconForKey(r.iconKey),
              ),
            )
            .toList();
      });
    } catch (_) {
      // Keep default seeded career list if backend is unreachable.
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_CareerOption> get _filteredCareers {
    final String query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return _careers;
    }
    return _careers
        .where(
          (career) =>
              career.title.toLowerCase().contains(query) ||
              career.description.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<_CareerOption> filteredCareers = _filteredCareers;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 680;
          final double horizontalPadding = isMobile ? 20 : 40;
          final int crossAxisCount = constraints.maxWidth >= 960
              ? 3
              : constraints.maxWidth >= 640
                  ? 2
                  : 1;

          return SingleChildScrollView(
            child: Column(
              children: [
                _PageHeader(horizontalPadding: horizontalPadding),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: isMobile ? 36 : 56,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Choose Your Target Career',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _AppColors.heading,
                              fontSize: isMobile ? 28 : 38,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Select the career you want to work towards. We'll "
                            'help you understand the skills you need.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _AppColors.mutedText,
                              fontSize: isMobile ? 15 : 16,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 560),
                              child: TextField(
                                controller: _searchController,
                                onChanged: (value) {
                                  setState(() {
                                    _searchQuery = value;
                                  });
                                },
                                style: const TextStyle(
                                  color: _AppColors.heading,
                                ),
                                decoration: InputDecoration(
                                  hintText:
                                      'Search careers (e.g. AI Engineer, Backend, Cloud)...',
                                  hintStyle: const TextStyle(
                                    color: _AppColors.mutedText,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    color: _AppColors.mutedText,
                                  ),
                                  suffixIcon: _searchQuery.isNotEmpty
                                      ? IconButton(
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {
                                              _searchQuery = '';
                                            });
                                          },
                                          icon: const Icon(
                                            Icons.clear,
                                            color: _AppColors.mutedText,
                                          ),
                                        )
                                      : null,
                                  filled: true,
                                  fillColor: _AppColors.surface,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: _AppColors.surfaceBorder,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: _AppColors.accent,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                          if (filteredCareers.isEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 40,
                              ),
                              decoration: BoxDecoration(
                                color: _AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _AppColors.surfaceBorder,
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.search_off_outlined,
                                    color: _AppColors.mutedText,
                                    size: 40,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    'No matching careers found for "$_searchQuery".',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: _AppColors.heading,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Try a different keyword or clear your search.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _AppColors.mutedText,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  OutlinedButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        _searchQuery = '';
                                      });
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: _AppColors.heading,
                                      side: const BorderSide(
                                        color: _AppColors.accent,
                                      ),
                                    ),
                                    child: const Text('Clear Search'),
                                  ),
                                ],
                              ),
                            )
                          else
                            LayoutBuilder(
                              builder: (context, gridConstraints) {
                                const double spacing = 18;
                                final double cardWidth =
                                    (gridConstraints.maxWidth -
                                            (spacing * (crossAxisCount - 1))) /
                                        crossAxisCount;

                                return Wrap(
                                  spacing: spacing,
                                  runSpacing: spacing,
                                  children: filteredCareers
                                      .map(
                                        (career) => SizedBox(
                                          width: cardWidth,
                                          child: _CareerCard(
                                            career: career,
                                            isSelected: _selectedCareerTitle ==
                                                career.title,
                                            onTap: () {
                                              setState(() {
                                                _selectedCareerTitle =
                                                    career.title;
                                                _selectedCareerId = career.id;
                                              });
                                            },
                                          ),
                                        ),
                                      )
                                      .toList(),
                                );
                              },
                            ),
                          const SizedBox(height: 36),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              onPressed: _selectedCareerTitle == null
                                  ? null
                                  : () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (context) =>
                                              ResumeAnalysisPage(
                                            selectedCareer:
                                                _selectedCareerTitle!,
                                            selectedRoleId: _selectedCareerId,
                                            resumeFileName:
                                                widget.resumeFileName,
                                            uploadedResume:
                                                widget.uploadedResume,
                                          ),
                                        ),
                                      );
                                    },
                              child: const Text('Continue'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CareerCard extends StatelessWidget {
  const _CareerCard({
    required this.career,
    required this.isSelected,
    required this.onTap,
  });

  final _CareerOption career;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? const Color(0x1F3B82F6) : _AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  isSelected ? _AppColors.accent : _AppColors.surfaceBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0x263B82F6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      career.icon,
                      color: _AppColors.accentLight,
                      size: 24,
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.check_circle,
                      color: _AppColors.accent,
                      size: 22,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                career.title,
                style: const TextStyle(
                  color: _AppColors.heading,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                career.description,
                style: const TextStyle(
                  color: _AppColors.mutedText,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillCategory {
  const _SkillCategory({
    required this.name,
    required this.icon,
    required this.skills,
  });

  final String name;
  final IconData icon;
  final List<String> skills;
}

class ResumeAnalysisPage extends StatefulWidget {
  const ResumeAnalysisPage({
    super.key,
    required this.selectedCareer,
    required this.resumeFileName,
    this.selectedRoleId,
    this.uploadedResume,
    this.analysis,
  });

  final String selectedCareer;
  final String resumeFileName;
  final String? selectedRoleId;
  final ResumeUploadDto? uploadedResume;
  final AnalysisDto? analysis;

  @override
  State<ResumeAnalysisPage> createState() => _ResumeAnalysisPageState();
}

class _ResumeAnalysisPageState extends State<ResumeAnalysisPage> {
  static const List<_SkillCategory> _sampleSkillCategories = [
    _SkillCategory(
      name: 'Programming Languages',
      icon: Icons.code_outlined,
      skills: ['Python', 'C++', 'Java'],
    ),
    _SkillCategory(
      name: 'Data Analysis',
      icon: Icons.analytics_outlined,
      skills: ['SQL', 'Statistics'],
    ),
    _SkillCategory(
      name: 'Machine Learning',
      icon: Icons.hub_outlined,
      skills: ['Machine Learning'],
    ),
    _SkillCategory(
      name: 'Visualization Tools',
      icon: Icons.bar_chart_outlined,
      skills: ['Power BI'],
    ),
  ];

  AnalysisDto? _analysis;
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _analysis = widget.analysis;
  }

  List<_SkillCategory> get _effectiveCategories {
    final liveCategories = _analysis?.skillCategories ??
        widget.uploadedResume?.skillCategories;
    if (liveCategories != null && liveCategories.isNotEmpty) {
      return liveCategories
          .map(
            (c) => _SkillCategory(
              name: c.name,
              icon: _iconForKey(c.iconKey),
              skills: c.skills,
            ),
          )
          .toList();
    }
    return _sampleSkillCategories;
  }

  ResumeOverviewDto? get _effectiveOverview =>
      _analysis?.overview ?? widget.uploadedResume?.overview;

  Future<void> _runAnalysisAndNavigate() async {
    if (_isAnalyzing) return;

    if (_analysis != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => SkillGapAnalysisPage(
            selectedCareer: widget.selectedCareer,
            resumeFileName: widget.resumeFileName,
            uploadedResume: widget.uploadedResume,
            analysis: _analysis,
          ),
        ),
      );
      return;
    }

    final String? resumeId = widget.uploadedResume?.id;
    if (resumeId == null || resumeId.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please upload your resume first to run live analysis.'),
          ),
        );
      return;
    }

    setState(() {
      _isAnalyzing = true;
    });

    try {
      final AnalysisDto result = await ApiService.analyzeResume(
        resumeId: resumeId,
        targetRole: widget.selectedCareer,
        targetRoleId: widget.selectedRoleId,
      );
      if (!mounted) return;
      setState(() {
        _analysis = result;
      });
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => SkillGapAnalysisPage(
            selectedCareer: widget.selectedCareer,
            resumeFileName: widget.resumeFileName,
            uploadedResume: widget.uploadedResume,
            analysis: result,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Could not reach ${ApiService.baseUrl} for skill gap analysis.',
            ),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ResumeOverviewDto? overview = _effectiveOverview;
    final bool hasLiveData = overview != null;
    final List<_SkillCategory> skillCategories = _effectiveCategories;
    final String selectedCareer = widget.selectedCareer;
    final String resumeFileName = widget.resumeFileName;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 680;
          final double horizontalPadding = isMobile ? 20 : 40;
          final int overviewColumns = constraints.maxWidth >= 720 ? 2 : 1;
          final int skillColumns = constraints.maxWidth >= 820 ? 2 : 1;

          return SingleChildScrollView(
            child: Column(
              children: [
                _PageHeader(horizontalPadding: horizontalPadding),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: isMobile ? 36 : 56,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Resume Analysis',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _AppColors.heading,
                              fontSize: isMobile ? 28 : 38,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _AppColors.surface,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: _AppColors.accent),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.track_changes_outlined,
                                    color: _AppColors.accentLight,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Target Career: $selectedCareer',
                                    style: const TextStyle(
                                      color: _AppColors.accentLight,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 36),
                          Container(
                            padding: EdgeInsets.all(isMobile ? 20 : 28),
                            decoration: BoxDecoration(
                              color: _AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _AppColors.surfaceBorder,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Resume Overview',
                                  style: TextStyle(
                                    color: _AppColors.heading,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                LayoutBuilder(
                                  builder: (context, boxConstraints) {
                                    const double spacing = 16;
                                    final double itemWidth =
                                        (boxConstraints.maxWidth -
                                                (spacing *
                                                    (overviewColumns - 1))) /
                                            overviewColumns;

                                    return Wrap(
                                      spacing: spacing,
                                      runSpacing: spacing,
                                      children: [
                                        SizedBox(
                                          width: itemWidth,
                                          child: _OverviewItem(
                                            icon: Icons.description_outlined,
                                            label: 'Resume File',
                                            value: resumeFileName,
                                          ),
                                        ),
                                        SizedBox(
                                          width: itemWidth,
                                          child: _OverviewItem(
                                            icon: Icons.school_outlined,
                                            label: hasLiveData
                                                ? 'Education'
                                                : 'Education (Sample Data)',
                                            value: overview?.education ??
                                                'B.S. in Computer Science (2025)',
                                          ),
                                        ),
                                        SizedBox(
                                          width: itemWidth,
                                          child: _OverviewItem(
                                            icon: Icons.work_outline,
                                            label: hasLiveData
                                                ? 'Experience'
                                                : 'Experience (Sample Data)',
                                            value: overview?.experience ??
                                                'Data & Software Intern — 6 months',
                                          ),
                                        ),
                                        SizedBox(
                                          width: itemWidth,
                                          child: _OverviewItem(
                                            icon: Icons.folder_copy_outlined,
                                            label: hasLiveData
                                                ? 'Projects'
                                                : 'Projects (Sample Data)',
                                            value: overview?.projects ??
                                                '3 Academic & Personal Projects',
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          const Text(
                            'Extracted Skills',
                            style: TextStyle(
                              color: _AppColors.heading,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          LayoutBuilder(
                            builder: (context, boxConstraints) {
                              const double spacing = 18;
                              final double cardWidth =
                                  (boxConstraints.maxWidth -
                                          (spacing * (skillColumns - 1))) /
                                      skillColumns;

                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: skillCategories
                                    .map(
                                      (category) => SizedBox(
                                        width: cardWidth,
                                        child: _SkillCategoryCard(
                                          category: category,
                                        ),
                                      ),
                                    )
                                    .toList(),
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0x143B82F6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _AppColors.surfaceBorder,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.info_outline,
                                  color: _AppColors.accentLight,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    hasLiveData
                                        ? 'Extracted directly from your uploaded resume. Click below to run RAG skill-gap analysis against industry requirements.'
                                        : 'Note: The overview details and extracted skills shown above are sample data for preview purposes. Actual resume parsing and skill extraction will be connected to the backend later.',
                                    style: const TextStyle(
                                      color: _AppColors.mutedText,
                                      fontSize: 13.5,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 36),
                          Center(
                            child: ElevatedButton.icon(
                              onPressed:
                                  _isAnalyzing ? null : _runAnalysisAndNavigate,
                              icon: const Icon(Icons.analytics_outlined),
                              label: Text(
                                _isAnalyzing
                                    ? 'Analyzing Resume...'
                                    : 'View Skill Gap Analysis',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OverviewItem extends StatelessWidget {
  const _OverviewItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AppColors.surfaceBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0x263B82F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: _AppColors.accentLight,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: _AppColors.mutedText,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: _AppColors.heading,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillCategoryCard extends StatelessWidget {
  const _SkillCategoryCard({required this.category});

  final _SkillCategory category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                category.icon,
                color: _AppColors.accentLight,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                category.name,
                style: const TextStyle(
                  color: _AppColors.heading,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: category.skills
                .map(
                  (skill) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x263B82F6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _AppColors.accent),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(
                        color: _AppColors.heading,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

enum _SkillGapCategory { all, have, improve, missing }

class _SkillGapItem {
  const _SkillGapItem({
    required this.name,
    required this.category,
    required this.currentLevel,
    required this.requiredLevel,
    required this.note,
  });

  final String name;
  final _SkillGapCategory category;
  final double currentLevel; // 0.0 - 1.0
  final double requiredLevel; // 0.0 - 1.0
  final String note;
}

class SkillGapAnalysisPage extends StatefulWidget {
  const SkillGapAnalysisPage({
    super.key,
    required this.selectedCareer,
    required this.resumeFileName,
    this.uploadedResume,
    this.analysis,
  });

  final String selectedCareer;
  final String resumeFileName;
  final ResumeUploadDto? uploadedResume;
  final AnalysisDto? analysis;

  @override
  State<SkillGapAnalysisPage> createState() => _SkillGapAnalysisPageState();
}

class _SkillGapAnalysisPageState extends State<SkillGapAnalysisPage> {
  static const double _sampleMatchScore = 0.62;

  static const List<_SkillGapItem> _items = [
    // Skills You Have
    _SkillGapItem(
      name: 'Python',
      category: _SkillGapCategory.have,
      currentLevel: 0.85,
      requiredLevel: 0.85,
      note: 'Meets target proficiency (Sample Data)',
    ),
    _SkillGapItem(
      name: 'SQL',
      category: _SkillGapCategory.have,
      currentLevel: 0.80,
      requiredLevel: 0.80,
      note: 'Meets target proficiency (Sample Data)',
    ),
    _SkillGapItem(
      name: 'Java',
      category: _SkillGapCategory.have,
      currentLevel: 0.75,
      requiredLevel: 0.70,
      note: 'Above target proficiency (Sample Data)',
    ),
    _SkillGapItem(
      name: 'C++',
      category: _SkillGapCategory.have,
      currentLevel: 0.70,
      requiredLevel: 0.65,
      note: 'Above target proficiency (Sample Data)',
    ),
    // Skills to Improve
    _SkillGapItem(
      name: 'Statistics',
      category: _SkillGapCategory.improve,
      currentLevel: 0.50,
      requiredLevel: 0.80,
      note: 'Needs deeper inferential & probability practice (Sample Data)',
    ),
    _SkillGapItem(
      name: 'Data Structures',
      category: _SkillGapCategory.improve,
      currentLevel: 0.55,
      requiredLevel: 0.85,
      note: 'Strengthen graphs, trees & complexity analysis (Sample Data)',
    ),
    _SkillGapItem(
      name: 'Machine Learning',
      category: _SkillGapCategory.improve,
      currentLevel: 0.45,
      requiredLevel: 0.85,
      note: 'Expand model evaluation & deployment workflows (Sample Data)',
    ),
    // Missing Skills
    _SkillGapItem(
      name: 'Cloud Computing',
      category: _SkillGapCategory.missing,
      currentLevel: 0.0,
      requiredLevel: 0.75,
      note: 'Not present in sample profile — common industry requirement',
    ),
    _SkillGapItem(
      name: 'Docker',
      category: _SkillGapCategory.missing,
      currentLevel: 0.0,
      requiredLevel: 0.70,
      note: 'Not present in sample profile — containerization fundamentals',
    ),
    _SkillGapItem(
      name: 'Kubernetes',
      category: _SkillGapCategory.missing,
      currentLevel: 0.0,
      requiredLevel: 0.65,
      note: 'Not present in sample profile — orchestration basics',
    ),
    _SkillGapItem(
      name: 'System Design',
      category: _SkillGapCategory.missing,
      currentLevel: 0.0,
      requiredLevel: 0.80,
      note: 'Not present in sample profile — scalable architecture patterns',
    ),
  ];

  _SkillGapCategory _selectedFilter = _SkillGapCategory.all;

  _SkillGapCategory _categoryFromString(String raw) {
    switch (raw.toLowerCase()) {
      case 'have':
        return _SkillGapCategory.have;
      case 'improve':
        return _SkillGapCategory.improve;
      default:
        return _SkillGapCategory.missing;
    }
  }

  List<_SkillGapItem> get _effectiveItems {
    final live = widget.analysis?.skillItems;
    if (live != null && live.isNotEmpty) {
      return live
          .map(
            (i) => _SkillGapItem(
              name: i.name,
              category: _categoryFromString(i.category),
              currentLevel: i.currentLevel,
              requiredLevel: i.requiredLevel,
              note: i.note,
            ),
          )
          .toList();
    }
    return _items;
  }

  double get _effectiveMatchScore =>
      widget.analysis?.matchScore ?? _sampleMatchScore;

  List<_SkillGapItem> _itemsFor(_SkillGapCategory category) {
    final source = _effectiveItems;
    if (category == _SkillGapCategory.all) return source;
    return source.where((item) => item.category == category).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<_SkillGapItem> haveSkills = _itemsFor(_SkillGapCategory.have);
    final List<_SkillGapItem> improveSkills =
        _itemsFor(_SkillGapCategory.improve);
    final List<_SkillGapItem> missingSkills =
        _itemsFor(_SkillGapCategory.missing);
    final List<_SkillGapItem> comparisonSkills = _itemsFor(_selectedFilter);

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 680;
          final double horizontalPadding = isMobile ? 20 : 40;
          final int gridColumns = constraints.maxWidth >= 900 ? 2 : 1;

          return SingleChildScrollView(
            child: Column(
              children: [
                _PageHeader(horizontalPadding: horizontalPadding),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: isMobile ? 36 : 56,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Skill Gap Analysis',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _AppColors.heading,
                              fontSize: isMobile ? 28 : 38,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              _SummaryPill(
                                icon: Icons.track_changes_outlined,
                                text:
                                    'Target Career: ${widget.selectedCareer}',
                              ),
                              _SummaryPill(
                                icon: Icons.description_outlined,
                                text: 'Resume: ${widget.resumeFileName}',
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          _SkillMatchOverviewCard(
                            matchScore: _effectiveMatchScore,
                            haveCount: haveSkills.length,
                            improveCount: improveSkills.length,
                            missingCount: missingSkills.length,
                            isMobile: isMobile,
                          ),
                          const SizedBox(height: 28),
                          LayoutBuilder(
                            builder: (context, boxConstraints) {
                              const double spacing = 18;
                              final double cardWidth =
                                  (boxConstraints.maxWidth -
                                          (spacing * (gridColumns - 1))) /
                                      gridColumns;

                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: [
                                  SizedBox(
                                    width: cardWidth,
                                    child: _SkillGroupCard(
                                      title: 'Skills You Have',
                                      subtitle:
                                          'Sample strengths from preview profile',
                                      icon: Icons.check_circle_outline,
                                      accentColor: const Color(0xFF34D399),
                                      items: haveSkills,
                                      showRequired: false,
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: _SkillGroupCard(
                                      title: 'Skills to Improve',
                                      subtitle:
                                          'Current vs. target role proficiency (Sample)',
                                      icon: Icons.trending_up_outlined,
                                      accentColor: const Color(0xFFFBBF24),
                                      items: improveSkills,
                                      showRequired: true,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 18),
                          _MissingSkillsCard(items: missingSkills),
                          const SizedBox(height: 28),
                          Container(
                            padding: EdgeInsets.all(isMobile ? 20 : 28),
                            decoration: BoxDecoration(
                              color: _AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _AppColors.surfaceBorder,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 16,
                                  runSpacing: 12,
                                  children: [
                                    const Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Skill Comparison (Current vs. Required)',
                                          style: TextStyle(
                                            color: _AppColors.heading,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'Illustrative sample comparison for preview purposes.',
                                          style: TextStyle(
                                            color: _AppColors.mutedText,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        _FilterChipButton(
                                          label: 'All',
                                          selected: _selectedFilter ==
                                              _SkillGapCategory.all,
                                          onTap: () => setState(() {
                                            _selectedFilter =
                                                _SkillGapCategory.all;
                                          }),
                                        ),
                                        _FilterChipButton(
                                          label: 'Have',
                                          selected: _selectedFilter ==
                                              _SkillGapCategory.have,
                                          onTap: () => setState(() {
                                            _selectedFilter =
                                                _SkillGapCategory.have;
                                          }),
                                        ),
                                        _FilterChipButton(
                                          label: 'Improve',
                                          selected: _selectedFilter ==
                                              _SkillGapCategory.improve,
                                          onTap: () => setState(() {
                                            _selectedFilter =
                                                _SkillGapCategory.improve;
                                          }),
                                        ),
                                        _FilterChipButton(
                                          label: 'Missing',
                                          selected: _selectedFilter ==
                                              _SkillGapCategory.missing,
                                          onTap: () => setState(() {
                                            _selectedFilter =
                                                _SkillGapCategory.missing;
                                          }),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                const Wrap(
                                  spacing: 20,
                                  runSpacing: 8,
                                  children: [
                                    _LegendDot(
                                      color: _AppColors.accent,
                                      label: 'Current Proficiency',
                                    ),
                                    _LegendDot(
                                      color: _AppColors.accentLight,
                                      label: 'Required Proficiency',
                                      isOutline: true,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                ...comparisonSkills.map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: _SkillComparisonBar(item: item),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0x143B82F6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _AppColors.surfaceBorder,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.info_outline,
                                  color: _AppColors.accentLight,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    widget.analysis != null
                                        ? 'Generated by CareerPath AI RAG pipeline from your uploaded resume and retrieved industry requirements.'
                                        : 'Illustrative Sample Data: Match scores, proficiency levels, and missing skills shown here are sample data for UI preview and are not extracted from your actual resume yet.',
                                    style: const TextStyle(
                                      color: _AppColors.mutedText,
                                      fontSize: 13.5,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 36),
                          Center(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (context) => LearningRoadmapPage(
                                      selectedCareer: widget.selectedCareer,
                                      resumeFileName: widget.resumeFileName,
                                      uploadedResume: widget.uploadedResume,
                                      analysis: widget.analysis,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.route_outlined),
                              label: const Text('Generate My Learning Roadmap'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _AppColors.accent),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: _AppColors.accentLight, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                color: _AppColors.accentLight,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillMatchOverviewCard extends StatelessWidget {
  const _SkillMatchOverviewCard({
    required this.matchScore,
    required this.haveCount,
    required this.improveCount,
    required this.missingCount,
    required this.isMobile,
  });

  final double matchScore;
  final int haveCount;
  final int improveCount;
  final int missingCount;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final int percent = (matchScore * 100).round();

    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _AppColors.surfaceBorder),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 28,
        runSpacing: 20,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 92,
                height: 92,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 92,
                      height: 92,
                      child: CircularProgressIndicator(
                        value: matchScore,
                        strokeWidth: 9,
                        backgroundColor: _AppColors.background,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          _AppColors.accent,
                        ),
                      ),
                    ),
                    Text(
                      '$percent%',
                      style: const TextStyle(
                        color: _AppColors.heading,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 22),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Overall Skill Match',
                    style: TextStyle(
                      color: _AppColors.heading,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Illustrative sample score based on preview data',
                    style: TextStyle(
                      color: _AppColors.mutedText,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatBadge(
                label: 'Skills You Have',
                count: haveCount,
                color: const Color(0xFF34D399),
              ),
              _StatBadge(
                label: 'To Improve',
                count: improveCount,
                color: const Color(0xFFFBBF24),
              ),
              _StatBadge(
                label: 'Missing',
                count: missingCount,
                color: const Color(0xFFF87171),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AppColors.surfaceBorder),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: _AppColors.mutedText,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillGroupCard extends StatelessWidget {
  const _SkillGroupCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.items,
    required this.showRequired,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final List<_SkillGapItem> items;
  final bool showRequired;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: _AppColors.heading,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: _AppColors.mutedText,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _AppColors.surfaceBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                            color: _AppColors.heading,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          showRequired
                              ? '${(item.currentLevel * 100).round()}% / ${(item.requiredLevel * 100).round()}%'
                              : '${(item.currentLevel * 100).round()}%',
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: item.currentLevel,
                        minHeight: 7,
                        backgroundColor: _AppColors.surface,
                        valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.note,
                      style: const TextStyle(
                        color: _AppColors.mutedText,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MissingSkillsCard extends StatelessWidget {
  const _MissingSkillsCard({required this.items});

  final List<_SkillGapItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFF87171),
                size: 22,
              ),
              SizedBox(width: 10),
              Text(
                'Missing Skills',
                style: TextStyle(
                  color: _AppColors.heading,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Sample target role skills not present in the preview profile.',
            style: TextStyle(
              color: _AppColors.mutedText,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: items
                .map(
                  (item) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x1AEF4444),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0x66EF4444)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.add_circle_outline,
                          color: Color(0xFFF87171),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${item.name} (Target ${(item.requiredLevel * 100).round()}%)',
                          style: const TextStyle(
                            color: _AppColors.heading,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor:
            selected ? const Color(0x263B82F6) : _AppColors.background,
        foregroundColor:
            selected ? _AppColors.accentLight : _AppColors.mutedText,
        side: BorderSide(
          color: selected ? _AppColors.accent : _AppColors.surfaceBorder,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    this.isOutline = false,
  });

  final Color color;
  final String label;
  final bool isOutline;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: isOutline ? Colors.transparent : color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: color, width: 2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: _AppColors.mutedText,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class _SkillComparisonBar extends StatelessWidget {
  const _SkillComparisonBar({required this.item});

  final _SkillGapItem item;

  @override
  Widget build(BuildContext context) {
    final int currentPct = (item.currentLevel * 100).round();
    final int requiredPct = (item.requiredLevel * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              item.name,
              style: const TextStyle(
                color: _AppColors.heading,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Current: $currentPct%  •  Required: $requiredPct%',
              style: const TextStyle(
                color: _AppColors.mutedText,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final double maxWidth = constraints.maxWidth;
            final double requiredWidth = maxWidth * item.requiredLevel;
            final double currentWidth = maxWidth * item.currentLevel;

            return Container(
              height: 12,
              width: maxWidth,
              decoration: BoxDecoration(
                color: _AppColors.background,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: _AppColors.surfaceBorder),
              ),
              child: Stack(
                children: [
                  Container(
                    width: requiredWidth,
                    decoration: BoxDecoration(
                      color: const Color(0x3360A5FA),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: _AppColors.accentLight,
                        width: 1,
                      ),
                    ),
                  ),
                  Container(
                    width: currentWidth,
                    decoration: BoxDecoration(
                      color: _AppColors.accent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

enum _TopicStatus { notStarted, inProgress, completed }

class _RoadmapTopic {
  _RoadmapTopic({
    required this.id,
    required this.title,
    required this.description,
    required this.estimatedDuration,
    this.status = _TopicStatus.notStarted,
  });

  final String id;
  final String title;
  final String description;
  final String estimatedDuration;
  _TopicStatus status;
}

class _RoadmapPhase {
  const _RoadmapPhase({
    required this.phaseNumber,
    required this.title,
    required this.icon,
    required this.topics,
  });

  final int phaseNumber;
  final String title;
  final IconData icon;
  final List<_RoadmapTopic> topics;
}

class LearningRoadmapPage extends StatefulWidget {
  const LearningRoadmapPage({
    super.key,
    required this.selectedCareer,
    required this.resumeFileName,
    this.uploadedResume,
    this.analysis,
  });

  final String selectedCareer;
  final String resumeFileName;
  final ResumeUploadDto? uploadedResume;
  final AnalysisDto? analysis;

  @override
  State<LearningRoadmapPage> createState() => _LearningRoadmapPageState();
}

class _LearningRoadmapPageState extends State<LearningRoadmapPage> {
  late final List<_RoadmapPhase> _phases;

  _TopicStatus _topicStatusFromApi(String raw) {
    switch (raw) {
      case 'completed':
        return _TopicStatus.completed;
      case 'in_progress':
        return _TopicStatus.inProgress;
      default:
        return _TopicStatus.notStarted;
    }
  }

  String _apiStatusFromTopic(_TopicStatus status) {
    switch (status) {
      case _TopicStatus.completed:
        return 'completed';
      case _TopicStatus.inProgress:
        return 'in_progress';
      case _TopicStatus.notStarted:
        return 'not_started';
    }
  }

  @override
  void initState() {
    super.initState();
    final livePhases = widget.analysis?.roadmap.phases;
    if (livePhases != null && livePhases.isNotEmpty) {
      _phases = livePhases
          .map(
            (p) => _RoadmapPhase(
              phaseNumber: p.phaseNumber,
              title: p.title,
              icon: _iconForKey(p.iconKey),
              topics: p.milestones
                  .map(
                    (m) => _RoadmapTopic(
                      id: m.id,
                      title: m.title,
                      description: m.description,
                      estimatedDuration: m.estimatedDuration,
                      status: _topicStatusFromApi(m.status),
                    ),
                  )
                  .toList(),
            ),
          )
          .toList();
      return;
    }
    _phases = [
      _RoadmapPhase(
        phaseNumber: 1,
        title: 'Programming Foundations',
        icon: Icons.code_outlined,
        topics: [
          _RoadmapTopic(
            id: 'p1_python',
            title: 'Python fundamentals',
            description:
                'Master syntax, control flow, functions, modules, and clean '
                'coding practices.',
            estimatedDuration: 'Est. 2 weeks',
            status: _TopicStatus.inProgress,
          ),
          _RoadmapTopic(
            id: 'p1_dsa',
            title: 'Data Structures and Algorithms',
            description:
                'Learn arrays, linked lists, trees, graphs, sorting, and time '
                'complexity analysis.',
            estimatedDuration: 'Est. 4 weeks',
          ),
          _RoadmapTopic(
            id: 'p1_oop',
            title: 'Object-Oriented Programming',
            description:
                'Apply classes, inheritance, polymorphism, and modular design '
                'principles.',
            estimatedDuration: 'Est. 2 weeks',
          ),
          _RoadmapTopic(
            id: 'p1_problem_solving',
            title: 'Problem Solving',
            description:
                'Build algorithmic thinking through structured coding '
                'challenges and patterns.',
            estimatedDuration: 'Est. 3 weeks',
          ),
        ],
      ),
      _RoadmapPhase(
        phaseNumber: 2,
        title: 'Core Technical Skills',
        icon: Icons.storage_outlined,
        topics: [
          _RoadmapTopic(
            id: 'p2_sql',
            title: 'SQL and Database Management',
            description:
                'Write complex queries, joins, aggregations, and design '
                'relational schemas.',
            estimatedDuration: 'Est. 2 weeks',
          ),
          _RoadmapTopic(
            id: 'p2_os',
            title: 'Operating Systems',
            description:
                'Understand processes, threads, memory management, and '
                'concurrency basics.',
            estimatedDuration: 'Est. 2 weeks',
          ),
          _RoadmapTopic(
            id: 'p2_networks',
            title: 'Computer Networks',
            description:
                'Learn HTTP/HTTPS, DNS, TCP/IP, and how modern web traffic '
                'flows.',
            estimatedDuration: 'Est. 2 weeks',
          ),
          _RoadmapTopic(
            id: 'p2_git',
            title: 'Git and GitHub',
            description:
                'Collaborate effectively with branching, pull requests, and '
                'version control.',
            estimatedDuration: 'Est. 1 week',
          ),
        ],
      ),
      _RoadmapPhase(
        phaseNumber: 3,
        title: 'Advanced Skills',
        icon: Icons.cloud_queue_outlined,
        topics: [
          _RoadmapTopic(
            id: 'p3_sysdesign',
            title: 'System Design',
            description:
                'Design scalable architectures with caching, load balancing, '
                'and queues.',
            estimatedDuration: 'Est. 3 weeks',
          ),
          _RoadmapTopic(
            id: 'p3_rest',
            title: 'REST APIs',
            description:
                'Build, document, and secure production-ready backend APIs.',
            estimatedDuration: 'Est. 2 weeks',
          ),
          _RoadmapTopic(
            id: 'p3_cloud',
            title: 'Cloud Computing',
            description:
                'Work with cloud compute, storage, IAM, and managed services.',
            estimatedDuration: 'Est. 3 weeks',
          ),
          _RoadmapTopic(
            id: 'p3_docker',
            title: 'Docker and Deployment',
            description:
                'Containerize applications and automate reliable cloud '
                'deployments.',
            estimatedDuration: 'Est. 2 weeks',
          ),
        ],
      ),
      _RoadmapPhase(
        phaseNumber: 4,
        title: 'Practical Experience',
        icon: Icons.workspace_premium_outlined,
        topics: [
          _RoadmapTopic(
            id: 'p4_projects',
            title: 'Build practical projects',
            description:
                'Create end-to-end applications solving real problems in your '
                'target domain.',
            estimatedDuration: 'Est. 4 weeks',
          ),
          _RoadmapTopic(
            id: 'p4_portfolio',
            title: 'Create a GitHub portfolio',
            description:
                'Showcase well-documented repositories, READMEs, and live '
                'demos.',
            estimatedDuration: 'Est. 1 week',
          ),
          _RoadmapTopic(
            id: 'p4_cases',
            title: 'Work on real-world case studies',
            description:
                'Analyze industry scenarios and document architectural '
                'trade-offs.',
            estimatedDuration: 'Est. 3 weeks',
          ),
          _RoadmapTopic(
            id: 'p4_interviews',
            title: 'Prepare for technical interviews',
            description:
                'Practice mock interviews, system walkthroughs, and behavioral '
                'questions.',
            estimatedDuration: 'Est. 3 weeks',
          ),
        ],
      ),
    ];
  }

  List<_RoadmapTopic> get _allTopics =>
      _phases.expand((phase) => phase.topics).toList();

  int get _completedCount =>
      _allTopics.where((t) => t.status == _TopicStatus.completed).length;

  _RoadmapTopic? get _nextRecommendedTopic {
    for (final _RoadmapTopic topic in _allTopics) {
      if (topic.status == _TopicStatus.inProgress) {
        return topic;
      }
    }
    for (final _RoadmapTopic topic in _allTopics) {
      if (topic.status != _TopicStatus.completed) {
        return topic;
      }
    }
    return null;
  }

  Future<void> _persistTopicStatus(
    _RoadmapTopic topic,
    _TopicStatus previous,
  ) async {
    if (widget.analysis == null) return;
    try {
      await ApiService.updateMilestone(
        milestoneId: topic.id,
        status: _apiStatusFromTopic(topic.status),
        isCompleted: topic.status == _TopicStatus.completed,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        topic.status = previous;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not save milestone status to the server.'),
          ),
        );
    }
  }

  void _toggleTopicCompleted(_RoadmapTopic topic, bool? isChecked) {
    final _TopicStatus previous = topic.status;
    setState(() {
      topic.status = (isChecked ?? false)
          ? _TopicStatus.completed
          : _TopicStatus.notStarted;
    });
    _persistTopicStatus(topic, previous);
  }

  void _cycleTopicStatus(_RoadmapTopic topic) {
    final _TopicStatus previous = topic.status;
    setState(() {
      switch (topic.status) {
        case _TopicStatus.notStarted:
          topic.status = _TopicStatus.inProgress;
        case _TopicStatus.inProgress:
          topic.status = _TopicStatus.completed;
        case _TopicStatus.completed:
          topic.status = _TopicStatus.notStarted;
      }
    });
    _persistTopicStatus(topic, previous);
  }

  @override
  Widget build(BuildContext context) {
    final List<_RoadmapTopic> allTopics = _allTopics;
    final int totalTopics = allTopics.length;
    final int completedCount = _completedCount;
    final double progress = totalTopics == 0 ? 0 : completedCount / totalTopics;
    final _RoadmapTopic? nextTopic = _nextRecommendedTopic;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 680;
          final double horizontalPadding = isMobile ? 20 : 40;

          return SingleChildScrollView(
            child: Column(
              children: [
                _PageHeader(horizontalPadding: horizontalPadding),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: isMobile ? 36 : 56,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Your Learning Roadmap',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _AppColors.heading,
                              fontSize: isMobile ? 28 : 38,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              _SummaryPill(
                                icon: Icons.track_changes_outlined,
                                text:
                                    'Target Career: ${widget.selectedCareer}',
                              ),
                              _SummaryPill(
                                icon: Icons.description_outlined,
                                text: 'Resume: ${widget.resumeFileName}',
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          _RoadmapProgressCard(
                            progress: progress,
                            completedCount: completedCount,
                            totalTopics: totalTopics,
                            nextTopic: nextTopic,
                            isMobile: isMobile,
                          ),
                          const SizedBox(height: 32),
                          ..._phases.map(
                            (phase) => Padding(
                              padding: const EdgeInsets.only(bottom: 24),
                              child: _PhaseSectionCard(
                                phase: phase,
                                maxWidth: constraints.maxWidth,
                                onToggleCompleted: _toggleTopicCompleted,
                                onCycleStatus: _cycleTopicStatus,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0x143B82F6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _AppColors.surfaceBorder,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.info_outline,
                                  color: _AppColors.accentLight,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    widget.analysis != null
                                        ? 'Personalized roadmap milestones are saved to PostgreSQL. Check off or tap status badges to persist your progress.'
                                        : 'Note: Learning topics and durations shown here are illustrative sample estimates. Personalized AI-generated roadmaps will be connected to the backend later.',
                                    style: const TextStyle(
                                      color: _AppColors.mutedText,
                                      fontSize: 13.5,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                          Container(
                            padding: EdgeInsets.all(isMobile ? 24 : 36),
                            decoration: BoxDecoration(
                              color: _AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: _AppColors.accent),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.flag_outlined,
                                  color: _AppColors.accentLight,
                                  size: 36,
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'Your Career Journey',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _AppColors.heading,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 620,
                                  ),
                                  child: Text(
                                    'Every completed topic brings you closer '
                                    'to becoming a ${widget.selectedCareer}. '
                                    'Stay consistent, build real projects, and '
                                    'track your progress one step at a time.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: _AppColors.mutedText,
                                      fontSize: 15,
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (context) => DashboardPage(
                                          selectedCareer:
                                              widget.selectedCareer,
                                          resumeFileName:
                                              widget.resumeFileName,
                                          uploadedResume: widget.uploadedResume,
                                          analysis: widget.analysis,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.dashboard_outlined),
                                  label: const Text('Explore Dashboard'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RoadmapProgressCard extends StatelessWidget {
  const _RoadmapProgressCard({
    required this.progress,
    required this.completedCount,
    required this.totalTopics,
    required this.nextTopic,
    required this.isMobile,
  });

  final double progress;
  final int completedCount;
  final int totalTopics;
  final _RoadmapTopic? nextTopic;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final int percent = (progress * 100).round();

    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 24,
            runSpacing: 16,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 80,
                          height: 80,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 8,
                            backgroundColor: _AppColors.background,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              _AppColors.accent,
                            ),
                          ),
                        ),
                        Text(
                          '$percent%',
                          style: const TextStyle(
                            color: _AppColors.heading,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Roadmap Progress',
                        style: TextStyle(
                          color: _AppColors.heading,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$completedCount of $totalTopics topics completed',
                        style: const TextStyle(
                          color: _AppColors.mutedText,
                          fontSize: 14.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _AppColors.surfaceBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.play_circle_outline,
                      color: _AppColors.accentLight,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Next Recommended Topic',
                          style: TextStyle(
                            color: _AppColors.mutedText,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          nextTopic?.title ?? 'All topics completed!',
                          style: const TextStyle(
                            color: _AppColors.heading,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: _AppColors.background,
              valueColor: const AlwaysStoppedAnimation<Color>(
                _AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseSectionCard extends StatelessWidget {
  const _PhaseSectionCard({
    required this.phase,
    required this.maxWidth,
    required this.onToggleCompleted,
    required this.onCycleStatus,
  });

  final _RoadmapPhase phase;
  final double maxWidth;
  final void Function(_RoadmapTopic topic, bool? isChecked) onToggleCompleted;
  final void Function(_RoadmapTopic topic) onCycleStatus;

  @override
  Widget build(BuildContext context) {
    final int completedInPhase = phase.topics
        .where((topic) => topic.status == _TopicStatus.completed)
        .length;
    final int columns = maxWidth >= 820 ? 2 : 1;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x263B82F6),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _AppColors.accent),
                    ),
                    child: Text(
                      'PHASE ${phase.phaseNumber}',
                      style: const TextStyle(
                        color: _AppColors.accentLight,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    phase.icon,
                    color: _AppColors.accentLight,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    phase.title,
                    style: const TextStyle(
                      color: _AppColors.heading,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Text(
                '$completedInPhase / ${phase.topics.length} completed',
                style: const TextStyle(
                  color: _AppColors.mutedText,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, boxConstraints) {
              const double spacing = 16;
              final double cardWidth =
                  (boxConstraints.maxWidth - (spacing * (columns - 1))) /
                      columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: phase.topics
                    .map(
                      (topic) => SizedBox(
                        width: cardWidth,
                        child: _RoadmapTopicCard(
                          topic: topic,
                          onToggleCompleted: (val) =>
                              onToggleCompleted(topic, val),
                          onCycleStatus: () => onCycleStatus(topic),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RoadmapTopicCard extends StatelessWidget {
  const _RoadmapTopicCard({
    required this.topic,
    required this.onToggleCompleted,
    required this.onCycleStatus,
  });

  final _RoadmapTopic topic;
  final ValueChanged<bool?> onToggleCompleted;
  final VoidCallback onCycleStatus;

  String get _statusLabel {
    switch (topic.status) {
      case _TopicStatus.notStarted:
        return 'Not Started';
      case _TopicStatus.inProgress:
        return 'In Progress';
      case _TopicStatus.completed:
        return 'Completed';
    }
  }

  Color get _statusColor {
    switch (topic.status) {
      case _TopicStatus.notStarted:
        return _AppColors.mutedText;
      case _TopicStatus.inProgress:
        return const Color(0xFFFBBF24);
      case _TopicStatus.completed:
        return const Color(0xFF34D399);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = topic.status == _TopicStatus.completed;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCompleted
            ? const Color(0x1434D399)
            : _AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCompleted
              ? const Color(0x6634D399)
              : _AppColors.surfaceBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: isCompleted,
                onChanged: onToggleCompleted,
                activeColor: const Color(0xFF34D399),
                checkColor: _AppColors.background,
                side: const BorderSide(color: _AppColors.mutedText),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.title,
                      style: TextStyle(
                        color: _AppColors.heading,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      topic.description,
                      style: const TextStyle(
                        color: _AppColors.mutedText,
                        fontSize: 13.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.schedule_outlined,
                    color: _AppColors.mutedText,
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    topic.estimatedDuration,
                    style: const TextStyle(
                      color: _AppColors.mutedText,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: onCycleStatus,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _statusColor),
                  ),
                  child: Text(
                    _statusLabel,
                    style: TextStyle(
                      color: _statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    required this.selectedCareer,
    required this.resumeFileName,
    this.uploadedResume,
    this.analysis,
  });

  final String selectedCareer;
  final String resumeFileName;
  final ResumeUploadDto? uploadedResume;
  final AnalysisDto? analysis;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardDto? _dashboard;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final String? roadmapId = widget.analysis?.roadmapId;
    if (roadmapId == null || roadmapId.isEmpty) return;
    try {
      final DashboardDto data = await ApiService.getDashboard(roadmapId);
      if (!mounted) return;
      setState(() {
        _dashboard = data;
      });
    } catch (_) {
      // Fall back to in-memory analysis data if refresh fails.
    }
  }

  @override
  Widget build(BuildContext context) {
    final AnalysisDto? analysis = widget.analysis;
    final DashboardDto? dashboard = _dashboard;
    final bool hasLive = analysis != null || dashboard != null;
    final String selectedCareer = widget.selectedCareer;
    final String resumeFileName = widget.resumeFileName;

    final double skillMatch =
        dashboard?.overallSkillMatch ?? analysis?.matchScore ?? 0.62;
    final int skillMatchPct = (skillMatch * 100).round();

    final List<String> matchedSkills = dashboard?.matchedSkills ??
        analysis?.matchedSkills ??
        const ['Python', 'Java', 'SQL', 'C++'];
    final List<String> improveSkills = dashboard?.improveSkills ??
        analysis?.improveSkills ??
        const ['Statistics', 'Data Structures', 'Machine Learning'];
    final List<String> missingSkills = dashboard?.missingSkills ??
        analysis?.missingSkills ??
        const ['Cloud Computing', 'Docker', 'Kubernetes', 'System Design'];

    final int skillsIdentifiedCount = dashboard?.skillsIdentifiedCount ??
        (hasLive ? matchedSkills.length + improveSkills.length : 7);
    final int skillsToImproveCount = dashboard?.skillsToImproveCount ??
        (hasLive ? improveSkills.length : 3);

    final int completedTopics = dashboard?.completedTopics ??
        analysis?.roadmap.completedCount ??
        4;
    final int totalTopics =
        dashboard?.totalTopics ?? analysis?.roadmap.totalCount ?? 16;
    final double roadmapProgress = dashboard?.roadmapCompletion ??
        analysis?.roadmap.progress ??
        0.25;
    final int roadmapPct = (roadmapProgress * 100).round();
    final int remainingTopics = (totalTopics - completedTopics).clamp(0, totalTopics);

    final String currentPhaseText = dashboard?.currentPhase ??
        analysis?.roadmap.currentPhase ??
        'Phase 1 – Programming Foundations (Sample)';
    final String nextRecommendedText = dashboard?.nextRecommendedTitle ??
        analysis?.roadmap.nextRecommended?.title ??
        (hasLive ? 'All topics completed!' : 'Data Structures and Algorithms');

    final IndustryInsightsDto? insights =
        dashboard?.industryInsights ?? analysis?.industryInsights;
    final String inDemandText = insights != null && insights.inDemandSkills.isNotEmpty
        ? insights.inDemandSkills.join(', ')
        : 'Python, SQL, Cloud, System Design';
    final String popularToolsText = insights != null && insights.popularTools.isNotEmpty
        ? insights.popularTools.join(', ')
        : 'Docker, Kubernetes, FastAPI, Git';
    final String emergingTrendsText = insights != null && insights.emergingTrends.isNotEmpty
        ? insights.emergingTrends.join(', ')
        : 'RAG Pipelines, MLOps, AI Agents';

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 680;
          final double horizontalPadding = isMobile ? 20 : 40;
          final int overviewColumns = constraints.maxWidth >= 980
              ? 4
              : constraints.maxWidth >= 600
                  ? 2
                  : 1;
          final int threeColumns = constraints.maxWidth >= 900 ? 3 : 1;

          return SingleChildScrollView(
            child: Column(
              children: [
                _PageHeader(horizontalPadding: horizontalPadding),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: isMobile ? 32 : 48,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. WELCOME SECTION
                          Container(
                            padding: EdgeInsets.all(isMobile ? 20 : 28),
                            decoration: BoxDecoration(
                              color: _AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _AppColors.surfaceBorder,
                              ),
                            ),
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 20,
                              runSpacing: 18,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Welcome to CareerPath AI',
                                      style: TextStyle(
                                        color: _AppColors.heading,
                                        fontSize: isMobile ? 24 : 30,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.4,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Track your skills, close gaps, and '
                                      'follow your personalized career plan.',
                                      style: TextStyle(
                                        color: _AppColors.mutedText,
                                        fontSize: 14.5,
                                        height: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: [
                                        _SummaryPill(
                                          icon: Icons.track_changes_outlined,
                                          text:
                                              'Target Career: $selectedCareer',
                                        ),
                                        _SummaryPill(
                                          icon: Icons.description_outlined,
                                          text: 'Resume: $resumeFileName',
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (context) =>
                                            const ResumeUploadPage(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.upload_file_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Update Resume'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _AppColors.heading,
                                    side: const BorderSide(
                                      color: _AppColors.accent,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),

                          // 2. CAREER OVERVIEW
                          _SectionHeading(
                            title: 'Career Overview',
                            subtitle: hasLive
                                ? 'Live metrics from your analysis and roadmap'
                                : 'Illustrative sample summary metrics',
                          ),
                          const SizedBox(height: 14),
                          LayoutBuilder(
                            builder: (context, boxConstraints) {
                              const double spacing = 16;
                              final double cardWidth =
                                  (boxConstraints.maxWidth -
                                          (spacing * (overviewColumns - 1))) /
                                      overviewColumns;

                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: [
                                  SizedBox(
                                    width: cardWidth,
                                    child: _DashboardMetricCard(
                                      title: 'Overall Skill Match',
                                      value: '$skillMatchPct%',
                                      subtitle: hasLive
                                          ? 'RAG Match Score'
                                          : 'Sample Data',
                                      icon: Icons.track_changes_outlined,
                                      progress: skillMatch,
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: _DashboardMetricCard(
                                      title: 'Skills Identified',
                                      value: '$skillsIdentifiedCount',
                                      subtitle: hasLive
                                          ? 'Resume Skills Matched'
                                          : 'Sample Resume Skills',
                                      icon: Icons.check_circle_outline,
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: _DashboardMetricCard(
                                      title: 'Skills to Improve',
                                      value: '$skillsToImproveCount',
                                      subtitle: hasLive
                                          ? 'Priority Gap Areas'
                                          : 'Sample Gap Areas',
                                      icon: Icons.trending_up_outlined,
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: _DashboardMetricCard(
                                      title: 'Roadmap Completion',
                                      value: '$roadmapPct%',
                                      subtitle: hasLive
                                          ? '$completedTopics of $totalTopics Topics'
                                          : '4 of 16 Topics (Sample)',
                                      icon: Icons.route_outlined,
                                      progress: roadmapProgress,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 28),

                          // 3. SKILL ANALYSIS
                          _SectionHeading(
                            title: 'Skill Analysis',
                            subtitle: hasLive
                                ? 'Live breakdown against target role expectations'
                                : 'Sample breakdown against target role expectations',
                          ),
                          const SizedBox(height: 14),
                          LayoutBuilder(
                            builder: (context, boxConstraints) {
                              const double spacing = 16;
                              final double cardWidth =
                                  (boxConstraints.maxWidth -
                                          (spacing * (threeColumns - 1))) /
                                      threeColumns;

                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: [
                                  SizedBox(
                                    width: cardWidth,
                                    child: _DashboardSkillCategoryCard(
                                      title: 'Skills You Have',
                                      icon: Icons.check_circle_outline,
                                      accentColor: const Color(0xFF34D399),
                                      skills: matchedSkills,
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: _DashboardSkillCategoryCard(
                                      title: 'Skills to Improve',
                                      icon: Icons.trending_up_outlined,
                                      accentColor: const Color(0xFFFBBF24),
                                      skills: improveSkills,
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: _DashboardSkillCategoryCard(
                                      title: 'Missing Skills',
                                      icon: Icons.add_circle_outline,
                                      accentColor: const Color(0xFFF87171),
                                      skills: missingSkills,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 28),

                          // 4. LEARNING ROADMAP
                          Container(
                            padding: EdgeInsets.all(isMobile ? 20 : 28),
                            decoration: BoxDecoration(
                              color: _AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _AppColors.surfaceBorder,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 16,
                                  runSpacing: 14,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Learning Roadmap',
                                          style: TextStyle(
                                            color: _AppColors.heading,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Current Phase: $currentPhaseText',
                                          style: const TextStyle(
                                            color: _AppColors.accentLight,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (context) =>
                                                LearningRoadmapPage(
                                              selectedCareer: selectedCareer,
                                              resumeFileName: resumeFileName,
                                              uploadedResume:
                                                  widget.uploadedResume,
                                              analysis: widget.analysis,
                                            ),
                                          ),
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.play_arrow_rounded,
                                      ),
                                      label: const Text('Continue Learning'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: roadmapProgress,
                                    minHeight: 8,
                                    backgroundColor: _AppColors.background,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      _AppColors.accent,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  spacing: 16,
                                  runSpacing: 8,
                                  children: [
                                    Text(
                                      '$completedTopics topics completed • $remainingTopics remaining ($roadmapPct%)',
                                      style: const TextStyle(
                                        color: _AppColors.mutedText,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    Text(
                                      'Next Recommended: $nextRecommendedText',
                                      style: const TextStyle(
                                        color: _AppColors.heading,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),

                          // 5. INDUSTRY INSIGHTS
                          Container(
                            padding: EdgeInsets.all(isMobile ? 20 : 28),
                            decoration: BoxDecoration(
                              color: _AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _AppColors.surfaceBorder,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 12,
                                  runSpacing: 8,
                                  children: [
                                    const Text(
                                      'Industry Insights',
                                      style: TextStyle(
                                        color: _AppColors.heading,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _AppColors.background,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: _AppColors.surfaceBorder,
                                        ),
                                      ),
                                      child: Text(
                                        hasLive
                                            ? 'Live RAG Industry Insights'
                                            : 'Sample Data • Not Live',
                                        style: const TextStyle(
                                          color: _AppColors.mutedText,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                LayoutBuilder(
                                  builder: (context, boxConstraints) {
                                    const double spacing = 16;
                                    final double itemWidth =
                                        (boxConstraints.maxWidth -
                                                (spacing *
                                                    (threeColumns - 1))) /
                                            threeColumns;

                                    return Wrap(
                                      spacing: spacing,
                                      runSpacing: spacing,
                                      children: [
                                        SizedBox(
                                          width: itemWidth,
                                          child: _OverviewItem(
                                            icon: Icons.bolt_outlined,
                                            label: 'In-Demand Skills',
                                            value: inDemandText,
                                          ),
                                        ),
                                        SizedBox(
                                          width: itemWidth,
                                          child: _OverviewItem(
                                            icon: Icons.build_outlined,
                                            label: 'Popular Tools & Tech',
                                            value: popularToolsText,
                                          ),
                                        ),
                                        SizedBox(
                                          width: itemWidth,
                                          child: _OverviewItem(
                                            icon: Icons.auto_awesome_outlined,
                                            label: 'Emerging Trends',
                                            value: emergingTrendsText,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),

                          // 6. QUICK NAVIGATION
                          const _SectionHeading(
                            title: 'Quick Navigation',
                            subtitle: 'Jump back to any stage of your analysis',
                          ),
                          const SizedBox(height: 14),
                          LayoutBuilder(
                            builder: (context, boxConstraints) {
                              const double spacing = 16;
                              final double cardWidth =
                                  (boxConstraints.maxWidth -
                                          (spacing * (threeColumns - 1))) /
                                      threeColumns;

                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: [
                                  SizedBox(
                                    width: cardWidth,
                                    child: _QuickNavCard(
                                      icon: Icons.description_outlined,
                                      title: 'Resume Analysis',
                                      description:
                                          'Review overview and extracted skills.',
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (context) =>
                                                ResumeAnalysisPage(
                                              selectedCareer: selectedCareer,
                                              resumeFileName: resumeFileName,
                                              uploadedResume:
                                                  widget.uploadedResume,
                                              analysis: widget.analysis,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: _QuickNavCard(
                                      icon: Icons.analytics_outlined,
                                      title: 'Skill Gap Analysis',
                                      description:
                                          'Compare current vs. target skills.',
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (context) =>
                                                SkillGapAnalysisPage(
                                              selectedCareer: selectedCareer,
                                              resumeFileName: resumeFileName,
                                              uploadedResume:
                                                  widget.uploadedResume,
                                              analysis: widget.analysis,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: _QuickNavCard(
                                      icon: Icons.route_outlined,
                                      title: 'Learning Roadmap',
                                      description:
                                          'Manage phases and topic progress.',
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (context) =>
                                                LearningRoadmapPage(
                                              selectedCareer: selectedCareer,
                                              resumeFileName: resumeFileName,
                                              uploadedResume:
                                                  widget.uploadedResume,
                                              analysis: widget.analysis,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _AppColors.heading,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: _AppColors.mutedText,
            fontSize: 13.5,
          ),
        ),
      ],
    );
  }
}

class _DashboardMetricCard extends StatelessWidget {
  const _DashboardMetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    this.progress,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: _AppColors.mutedText,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(icon, color: _AppColors.accentLight, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: _AppColors.heading,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              color: _AppColors.mutedText,
              fontSize: 12.5,
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: _AppColors.background,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  _AppColors.accent,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DashboardSkillCategoryCard extends StatelessWidget {
  const _DashboardSkillCategoryCard({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.skills,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final List<String> skills;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: _AppColors.heading,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: skills
                .map(
                  (skill) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _AppColors.background,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _AppColors.surfaceBorder),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(
                        color: _AppColors.heading,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _QuickNavCard extends StatelessWidget {
  const _QuickNavCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _AppColors.surfaceBorder),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0x263B82F6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: _AppColors.accentLight, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _AppColors.heading,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: _AppColors.mutedText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: _AppColors.mutedText,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
