import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class JobRoleDto {
  const JobRoleDto({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    required this.iconKey,
    this.coreSkills = const [],
  });

  final String id;
  final String slug;
  final String title;
  final String description;
  final String iconKey;
  final List<String> coreSkills;

  factory JobRoleDto.fromJson(Map<String, dynamic> json) {
    return JobRoleDto(
      id: json['id']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      iconKey: json['icon_key']?.toString() ?? 'work',
      coreSkills: _stringList(json['core_skills']),
    );
  }
}

class ResumeOverviewDto {
  const ResumeOverviewDto({
    required this.education,
    required this.experience,
    required this.projects,
  });

  final String education;
  final String experience;
  final String projects;

  factory ResumeOverviewDto.fromJson(Map<String, dynamic> json) {
    return ResumeOverviewDto(
      education: json['education']?.toString() ?? 'Not detected in resume',
      experience: json['experience']?.toString() ?? 'Not detected in resume',
      projects: json['projects']?.toString() ?? 'Not detected in resume',
    );
  }
}

class SkillCategoryDto {
  const SkillCategoryDto({
    required this.name,
    required this.iconKey,
    required this.skills,
  });

  final String name;
  final String iconKey;
  final List<String> skills;

  factory SkillCategoryDto.fromJson(Map<String, dynamic> json) {
    return SkillCategoryDto(
      name: json['name']?.toString() ?? 'Skills',
      iconKey: json['icon_key']?.toString() ?? 'code',
      skills: _stringList(json['skills']),
    );
  }
}

class ResumeUploadDto {
  const ResumeUploadDto({
    required this.id,
    required this.filename,
    required this.fileSizeBytes,
    required this.contentType,
    required this.overview,
    required this.skillCategories,
    required this.skills,
  });

  final String id;
  final String filename;
  final int fileSizeBytes;
  final String contentType;
  final ResumeOverviewDto overview;
  final List<SkillCategoryDto> skillCategories;
  final List<String> skills;

  factory ResumeUploadDto.fromJson(Map<String, dynamic> json) {
    return ResumeUploadDto(
      id: json['id']?.toString() ?? '',
      filename: json['filename']?.toString() ?? '',
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt() ?? 0,
      contentType: json['content_type']?.toString() ?? '',
      overview: ResumeOverviewDto.fromJson(
        (json['overview'] as Map<String, dynamic>?) ?? const {},
      ),
      skillCategories: ((json['skill_categories'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SkillCategoryDto.fromJson)
          .toList(),
      skills: _stringList(json['skills']),
    );
  }
}

class SkillGapItemDto {
  const SkillGapItemDto({
    required this.name,
    required this.category,
    required this.currentLevel,
    required this.requiredLevel,
    required this.note,
  });

  final String name;
  final String category; // 'have' | 'improve' | 'missing'
  final double currentLevel;
  final double requiredLevel;
  final String note;

  factory SkillGapItemDto.fromJson(Map<String, dynamic> json) {
    return SkillGapItemDto(
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? 'missing',
      currentLevel: (json['current_level'] as num?)?.toDouble() ?? 0.0,
      requiredLevel: (json['required_level'] as num?)?.toDouble() ?? 0.75,
      note: json['note']?.toString() ?? '',
    );
  }
}

class IndustryInsightsDto {
  const IndustryInsightsDto({
    required this.inDemandSkills,
    required this.popularTools,
    required this.emergingTrends,
  });

  final List<String> inDemandSkills;
  final List<String> popularTools;
  final List<String> emergingTrends;

  factory IndustryInsightsDto.fromJson(Map<String, dynamic> json) {
    return IndustryInsightsDto(
      inDemandSkills: _stringList(json['in_demand_skills']),
      popularTools: _stringList(json['popular_tools']),
      emergingTrends: _stringList(json['emerging_trends']),
    );
  }
}

class MilestoneDto {
  MilestoneDto({
    required this.id,
    required this.roadmapId,
    required this.phaseNumber,
    required this.phaseTitle,
    required this.title,
    required this.description,
    required this.estimatedDuration,
    required this.status,
    required this.isCompleted,
    required this.sortOrder,
  });

  final String id;
  final String roadmapId;
  final int phaseNumber;
  final String phaseTitle;
  final String title;
  final String description;
  final String estimatedDuration;
  String status; // 'not_started' | 'in_progress' | 'completed'
  bool isCompleted;
  final int sortOrder;

  factory MilestoneDto.fromJson(Map<String, dynamic> json) {
    return MilestoneDto(
      id: json['id']?.toString() ?? '',
      roadmapId: json['roadmap_id']?.toString() ?? '',
      phaseNumber: (json['phase_number'] as num?)?.toInt() ?? 1,
      phaseTitle: json['phase_title']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      estimatedDuration:
          json['estimated_duration']?.toString() ?? 'Est. 2 weeks',
      status: json['status']?.toString() ?? 'not_started',
      isCompleted: (json['is_completed'] as bool?) ?? false,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class RoadmapPhaseDto {
  const RoadmapPhaseDto({
    required this.phaseNumber,
    required this.title,
    required this.iconKey,
    required this.milestones,
  });

  final int phaseNumber;
  final String title;
  final String iconKey;
  final List<MilestoneDto> milestones;

  factory RoadmapPhaseDto.fromJson(Map<String, dynamic> json) {
    return RoadmapPhaseDto(
      phaseNumber: (json['phase_number'] as num?)?.toInt() ?? 1,
      title: json['title']?.toString() ?? '',
      iconKey: json['icon_key']?.toString() ?? 'code',
      milestones: ((json['milestones'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(MilestoneDto.fromJson)
          .toList(),
    );
  }
}

class RoadmapDto {
  const RoadmapDto({
    required this.id,
    required this.title,
    required this.completedCount,
    required this.totalCount,
    required this.progress,
    required this.phases,
    this.targetRole,
    this.resumeFilename,
    this.currentPhase,
    this.nextRecommended,
  });

  final String id;
  final String title;
  final String? targetRole;
  final String? resumeFilename;
  final int completedCount;
  final int totalCount;
  final double progress;
  final String? currentPhase;
  final MilestoneDto? nextRecommended;
  final List<RoadmapPhaseDto> phases;

  factory RoadmapDto.fromJson(Map<String, dynamic> json) {
    return RoadmapDto(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      targetRole: json['target_role']?.toString(),
      resumeFilename: json['resume_filename']?.toString(),
      completedCount: (json['completed_count'] as num?)?.toInt() ?? 0,
      totalCount: (json['total_count'] as num?)?.toInt() ?? 0,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      currentPhase: json['current_phase']?.toString(),
      nextRecommended: json['next_recommended'] is Map<String, dynamic>
          ? MilestoneDto.fromJson(
              json['next_recommended'] as Map<String, dynamic>,
            )
          : null,
      phases: ((json['phases'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RoadmapPhaseDto.fromJson)
          .toList(),
    );
  }
}

class AnalysisDto {
  const AnalysisDto({
    required this.analysisId,
    required this.roadmapId,
    required this.resumeId,
    required this.resumeFilename,
    required this.targetRole,
    required this.targetRoleId,
    required this.matchScore,
    required this.matchedSkills,
    required this.improveSkills,
    required this.missingSkills,
    required this.overview,
    required this.skillCategories,
    required this.skillItems,
    required this.industryInsights,
    required this.roadmap,
  });

  final String analysisId;
  final String roadmapId;
  final String resumeId;
  final String resumeFilename;
  final String targetRole;
  final String targetRoleId;
  final double matchScore;
  final List<String> matchedSkills;
  final List<String> improveSkills;
  final List<String> missingSkills;
  final ResumeOverviewDto overview;
  final List<SkillCategoryDto> skillCategories;
  final List<SkillGapItemDto> skillItems;
  final IndustryInsightsDto industryInsights;
  final RoadmapDto roadmap;

  factory AnalysisDto.fromJson(Map<String, dynamic> json) {
    return AnalysisDto(
      analysisId: json['analysis_id']?.toString() ?? '',
      roadmapId: json['roadmap_id']?.toString() ?? '',
      resumeId: json['resume_id']?.toString() ?? '',
      resumeFilename: json['resume_filename']?.toString() ?? '',
      targetRole: json['target_role']?.toString() ?? '',
      targetRoleId: json['target_role_id']?.toString() ?? '',
      matchScore: (json['match_score'] as num?)?.toDouble() ?? 0.0,
      matchedSkills: _stringList(json['matched_skills']),
      improveSkills: _stringList(json['improve_skills']),
      missingSkills: _stringList(json['missing_skills']),
      overview: ResumeOverviewDto.fromJson(
        (json['overview'] as Map<String, dynamic>?) ?? const {},
      ),
      skillCategories: ((json['skill_categories'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SkillCategoryDto.fromJson)
          .toList(),
      skillItems: ((json['skill_items'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SkillGapItemDto.fromJson)
          .toList(),
      industryInsights: IndustryInsightsDto.fromJson(
        (json['industry_insights'] as Map<String, dynamic>?) ?? const {},
      ),
      roadmap: RoadmapDto.fromJson(
        (json['roadmap'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}

class DashboardDto {
  const DashboardDto({
    required this.roadmapId,
    required this.targetRole,
    required this.resumeFilename,
    required this.overallSkillMatch,
    required this.skillsIdentifiedCount,
    required this.skillsToImproveCount,
    required this.missingSkillsCount,
    required this.matchedSkills,
    required this.improveSkills,
    required this.missingSkills,
    required this.completedTopics,
    required this.totalTopics,
    required this.roadmapCompletion,
    required this.industryInsights,
    this.currentPhase,
    this.nextRecommendedTitle,
  });

  final String roadmapId;
  final String targetRole;
  final String resumeFilename;
  final double overallSkillMatch;
  final int skillsIdentifiedCount;
  final int skillsToImproveCount;
  final int missingSkillsCount;
  final List<String> matchedSkills;
  final List<String> improveSkills;
  final List<String> missingSkills;
  final String? currentPhase;
  final int completedTopics;
  final int totalTopics;
  final double roadmapCompletion;
  final String? nextRecommendedTitle;
  final IndustryInsightsDto industryInsights;

  factory DashboardDto.fromJson(Map<String, dynamic> json) {
    return DashboardDto(
      roadmapId: json['roadmap_id']?.toString() ?? '',
      targetRole: json['target_role']?.toString() ?? '',
      resumeFilename: json['resume_filename']?.toString() ?? '',
      overallSkillMatch: (json['overall_skill_match'] as num?)?.toDouble() ?? 0.0,
      skillsIdentifiedCount:
          (json['skills_identified_count'] as num?)?.toInt() ?? 0,
      skillsToImproveCount:
          (json['skills_to_improve_count'] as num?)?.toInt() ?? 0,
      missingSkillsCount: (json['missing_skills_count'] as num?)?.toInt() ?? 0,
      matchedSkills: _stringList(json['matched_skills']),
      improveSkills: _stringList(json['improve_skills']),
      missingSkills: _stringList(json['missing_skills']),
      currentPhase: json['current_phase']?.toString(),
      completedTopics: (json['completed_topics'] as num?)?.toInt() ?? 0,
      totalTopics: (json['total_topics'] as num?)?.toInt() ?? 0,
      roadmapCompletion: (json['roadmap_completion'] as num?)?.toDouble() ?? 0.0,
      nextRecommendedTitle: json['next_recommended_title']?.toString(),
      industryInsights: IndustryInsightsDto.fromJson(
        (json['industry_insights'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}

List<String> _stringList(dynamic raw) {
  if (raw is List) {
    return raw.map((e) => e.toString()).toList();
  }
  return const [];
}

class ApiService {
  ApiService._();

  static const String baseUrl = 'http://127.0.0.1:8000';
  static String? _authToken;

  static void setAuthToken(String? token) {
    _authToken = token;
  }

  static String? get authToken => _authToken;

  static Map<String, String> _headers({bool jsonBody = false}) {
    final headers = <String, String>{};
    if (jsonBody) {
      headers['Content-Type'] = 'application/json';
    }
    if (_authToken != null && _authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  static Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final uri = Uri.parse('$baseUrl$path');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  static dynamic _decodeOrThrow(http.Response response) {
    final bodyText = response.body.trim();
    dynamic decoded;
    if (bodyText.isNotEmpty) {
      try {
        decoded = jsonDecode(bodyText);
      } catch (_) {
        decoded = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    String detail = 'Request failed (${response.statusCode}).';
    if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
      detail = decoded['detail'].toString();
    } else if (bodyText.isNotEmpty) {
      detail = bodyText;
    }
    throw ApiException(detail, statusCode: response.statusCode);
  }

  static Future<List<JobRoleDto>> fetchRoles({String? query}) async {
    final params = <String, String>{};
    if (query != null && query.trim().isNotEmpty) {
      params['q'] = query.trim();
    }
    final response = await http.get(
      _uri('/api/roles', params),
      headers: _headers(),
    );
    final decoded = _decodeOrThrow(response);
    if (decoded is List) {
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(JobRoleDto.fromJson)
          .toList();
    }
    return const [];
  }

  static Future<ResumeUploadDto> uploadResume({
    required String filename,
    required Uint8List bytes,
  }) async {
    final request = http.MultipartRequest('POST', _uri('/api/resumes/upload'));
    request.headers.addAll(_headers());
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: filename,
      ),
    );
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final decoded = _decodeOrThrow(response) as Map<String, dynamic>;
    return ResumeUploadDto.fromJson(decoded);
  }

  static Future<AnalysisDto> analyzeResume({
    required String resumeId,
    String? targetRole,
    String? targetRoleId,
  }) async {
    final payload = <String, dynamic>{
      'resume_id': resumeId,
      if (targetRoleId != null && targetRoleId.isNotEmpty)
        'target_role_id': targetRoleId,
      if (targetRole != null && targetRole.isNotEmpty)
        'target_role': targetRole,
    };
    final response = await http.post(
      _uri('/api/analyze'),
      headers: _headers(jsonBody: true),
      body: jsonEncode(payload),
    );
    final decoded = _decodeOrThrow(response) as Map<String, dynamic>;
    return AnalysisDto.fromJson(decoded);
  }

  static Future<RoadmapDto> getRoadmap(String roadmapId) async {
    final response = await http.get(
      _uri('/api/roadmaps/$roadmapId'),
      headers: _headers(),
    );
    final decoded = _decodeOrThrow(response) as Map<String, dynamic>;
    return RoadmapDto.fromJson(decoded);
  }

  static Future<MilestoneDto> updateMilestone({
    required String milestoneId,
    String? status,
    bool? isCompleted,
  }) async {
    final payload = <String, dynamic>{
      if (status != null) 'status': status,
      if (isCompleted != null) 'is_completed': isCompleted,
    };
    final response = await http.patch(
      _uri('/api/milestones/$milestoneId'),
      headers: _headers(jsonBody: true),
      body: jsonEncode(payload),
    );
    final decoded = _decodeOrThrow(response) as Map<String, dynamic>;
    return MilestoneDto.fromJson(decoded);
  }

  static Future<DashboardDto> getDashboard(String roadmapId) async {
    final response = await http.get(
      _uri('/api/dashboard/$roadmapId'),
      headers: _headers(),
    );
    final decoded = _decodeOrThrow(response) as Map<String, dynamic>;
    return DashboardDto.fromJson(decoded);
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      _uri('/api/auth/login'),
      headers: _headers(jsonBody: true),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final decoded = _decodeOrThrow(response) as Map<String, dynamic>;
    final token = decoded['access_token']?.toString();
    if (token != null && token.isNotEmpty) {
      setAuthToken(token);
    }
    return decoded;
  }

  static Future<Map<String, dynamic>> signup({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final response = await http.post(
      _uri('/api/auth/signup'),
      headers: _headers(jsonBody: true),
      body: jsonEncode({
        'email': email,
        'password': password,
        if (fullName != null && fullName.trim().isNotEmpty)
          'full_name': fullName.trim(),
      }),
    );
    final decoded = _decodeOrThrow(response) as Map<String, dynamic>;
    final token = decoded['access_token']?.toString();
    if (token != null && token.isNotEmpty) {
      setAuthToken(token);
    }
    return decoded;
  }
}
