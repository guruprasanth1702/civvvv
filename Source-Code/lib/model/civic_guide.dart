class OfficialReference {
  const OfficialReference({
    required this.label,
    required this.authority,
    required this.url,
    required this.note,
  });

  final String label;
  final String authority;
  final String url;
  final String note;
}

class ProcedureStep {
  const ProcedureStep({
    required this.title,
    required this.detail,
  });

  final String title;
  final String detail;
}

class CivicGuide {
  const CivicGuide({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.estimatedTime,
    required this.feeNote,
    required this.eligibility,
    required this.documents,
    required this.steps,
    required this.references,
    required this.safetyTip,
  });

  final String id;
  final String title;
  final String category;
  final String summary;
  final String estimatedTime;
  final String feeNote;
  final List<String> eligibility;
  final List<String> documents;
  final List<ProcedureStep> steps;
  final List<OfficialReference> references;
  final String safetyTip;
}
