import '../model/civic_guide.dart';

class CivicGuideService {
  const CivicGuideService();

  static const String allCategory = 'All';

  static const List<CivicGuide> _guides = [
    CivicGuide(
      id: 'rti_application',
      title: 'File a Right to Information (RTI) Request',
      category: 'Rights & Law',
      summary:
          'Request official records and public information from Central Government ministries and departments under the RTI Act.',
      estimatedTime: '30 days reply window',
      feeNote: 'Nominal fee (BPL exempt)',
      eligibility: [
        'Must be a citizen of India',
        'Information requested must relate to a Central Government ministry or public authority on this portal',
        'Fee exemption applies to applicants holding a valid Below Poverty Line (BPL) card',
      ],
      documents: [
        'Active email address and mobile number for OTP alerts',
        'Specific details of the ministry or public authority',
        'Clear, concise list of questions or records requested',
        'BPL certificate copy (only if claiming fee exemption)',
      ],
      steps: [
        ProcedureStep(
          title: 'Open the official Central RTI portal',
          detail:
              'Visit rtionline.gov.in and select "Submit Request". Note that state government departments use their own state RTI portals.',
        ),
        ProcedureStep(
          title: 'Accept guidelines and pick the authority',
          detail:
              'Read the terms, choose the correct Ministry or Department, and select the specific Public Authority holding the record.',
        ),
        ProcedureStep(
          title: 'Write a clear RTI request',
          detail:
              'Enter your contact details and write factual, specific questions. Avoid vague requests or asking for opinions.',
        ),
        ProcedureStep(
          title: 'Pay the fee or attach BPL proof',
          detail:
              'Pay the mandatory application fee online via UPI, card, or net banking, or upload valid Below Poverty Line proof for exemption.',
        ),
        ProcedureStep(
          title: 'Save your registration number and track',
          detail:
              'Store the generated registration ID to check reply status online or submit a First Appeal if you receive no response within 30 days.',
        ),
      ],
      references: [
        OfficialReference(
          label: 'RTI Online Portal',
          authority: 'Government of India (Central Ministries & Departments)',
          url: 'https://www.rtionline.gov.in',
          note:
              'Official portal for Indian citizens to file Central RTI requests, pay fees, and track appeals.',
        ),
      ],
      safetyTip:
          'Always verify the domain ends with .gov.in before entering personal details or making a fee payment.',
    ),
    CivicGuide(
      id: 'voter_id_registration',
      title: 'Register or Update Your Voter ID (EPIC)',
      category: 'Identity',
      summary:
          'Apply as a new voter, correct personal details, shift residence, or download your digital e-EPIC card through the ECI portal.',
      estimatedTime: '2–4 weeks verification',
      feeNote: 'Free of charge',
      eligibility: [
        'Must be a citizen of India',
        'Aged 18 years or older (or approaching 18 under advance registration)',
        'Ordinarily resident in the constituency where you are applying (or eligible overseas elector under Form 6A)',
      ],
      documents: [
        'Recent passport-size photograph',
        'Proof of age (Birth certificate, school certificate, PAN, or Passport)',
        'Proof of residence (Aadhaar, utility bill, rent agreement, or bank passbook)',
        'Existing EPIC number (only for updates or shifting via Form 8)',
      ],
      steps: [
        ProcedureStep(
          title: 'Sign in to the Voters\' Services Portal',
          detail:
              'Open voters.eci.gov.in, create an account with your mobile number, and verify via OTP.',
        ),
        ProcedureStep(
          title: 'Choose the right form',
          detail:
              'Select Form 6 for new voter registration (18+), Form 6A for overseas electors, Form 8 for corrections or shifting, or Form 7 for deletion.',
        ),
        ProcedureStep(
          title: 'Fill details and upload supporting documents',
          detail:
              'Enter your name, date of birth, family details, and current address exactly as shown on your supporting documents.',
        ),
        ProcedureStep(
          title: 'Review and submit your application',
          detail:
              'Preview the filled form carefully, submit it online, and record the reference number shown on screen.',
        ),
        ProcedureStep(
          title: 'Track verification and download e-EPIC',
          detail:
              'Use "Track Application Status" on the portal. Once approved by the Electoral Registration Officer, download your digital e-EPIC.',
        ),
      ],
      references: [
        OfficialReference(
          label: 'Voters\' Services Portal',
          authority: 'Election Commission of India (ECI)',
          url: 'https://voters.eci.gov.in',
          note:
              'Official portal for Form 6, 6A, 7, 8, electoral roll search, polling station info, and e-EPIC download.',
        ),
      ],
      safetyTip:
          'Voter registration and correction on the ECI portal are free. Do not pay unauthorized third-party websites.',
    ),
    CivicGuide(
      id: 'passport_application',
      title: 'Apply for or Re-issue an Indian Passport',
      category: 'Travel',
      summary:
          'Submit a fresh or re-issue passport application online, book a PSK/POPSK appointment, and track dispatch status.',
      estimatedTime: '2–5 weeks (Normal)',
      feeNote: 'Varies by booklet & service type',
      eligibility: [
        'Must be a citizen of India',
        'Applicant must hold verifiable proof of present address and date of birth',
        'For re-issue, the applicant must have an existing passport (valid, expired, damaged, or lost)',
      ],
      documents: [
        'Proof of present address (Aadhaar, utility bill, or bank passbook)',
        'Proof of date of birth (Birth certificate, school leaving certificate, or PAN)',
        'Existing passport booklet (required for re-issue applications)',
        'Educational certificate if applicable for Non-ECR category',
      ],
      steps: [
        ProcedureStep(
          title: 'Register on Passport Seva',
          detail:
              'Create an account at passportindia.gov.in and select the nearest Passport Office jurisdiction.',
        ),
        ProcedureStep(
          title: 'Fill the online application form',
          detail:
              'Choose "Fresh Passport" or "Re-issue of Passport", enter your personal and address details, and validate before submitting.',
        ),
        ProcedureStep(
          title: 'Pay fee and book your appointment',
          detail:
              'Check the fee calculator, complete payment online, and schedule a slot at a Passport Seva Kendra (PSK) or POPSK.',
        ),
        ProcedureStep(
          title: 'Attend document verification and biometrics',
          detail:
              'Carry original documents plus self-attested copies to your appointment for verification, photo, and fingerprint capture.',
        ),
        ProcedureStep(
          title: 'Complete police verification and track dispatch',
          detail:
              'Respond promptly to local police verification if required, and track progress on the portal using your File Number and date of birth.',
        ),
      ],
      references: [
        OfficialReference(
          label: 'Passport Seva Portal',
          authority: 'Ministry of External Affairs, Government of India',
          url: 'https://www.passportindia.gov.in',
          note:
              'Official portal for fresh/re-issue applications, fee calculator, appointments, and live status tracking.',
        ),
      ],
      safetyTip:
          'The MEA warns against lookalike sites ending in .org, .in, or .com. Only use www.passportindia.gov.in.',
    ),
    CivicGuide(
      id: 'aadhaar_update',
      title: 'Update Address or Download e-Aadhaar',
      category: 'Identity',
      summary:
          'Download your digital Aadhaar, update your address online, lock biometrics, or track update status via MyAadhaar.',
      estimatedTime: 'Up to 30 days for updates',
      feeNote: 'Free e-Aadhaar; nominal update fee',
      eligibility: [
        'Must already hold a valid 12-digit Aadhaar number',
        'Mobile number must be linked to Aadhaar to receive OTP for online self-service',
        'Must possess an accepted Proof of Address document for online address updates',
      ],
      documents: [
        '12-digit Aadhaar number linked to an active mobile number',
        'Valid Proof of Address (for address updates)',
        'Self-attested scanned PDF/image within the portal size limit',
      ],
      steps: [
        ProcedureStep(
          title: 'Open the MyAadhaar self-service portal',
          detail:
              'Go to myaadhaar.uidai.gov.in and log in using your Aadhaar number, captcha, and the OTP sent to your registered mobile.',
        ),
        ProcedureStep(
          title: 'Select the service you need',
          detail:
              'Choose "Download Aadhaar", "Address Update", "Order Aadhaar PVC Card", or "Lock/Unlock Biometrics".',
        ),
        ProcedureStep(
          title: 'Upload supporting address proof (if updating)',
          detail:
              'Enter your updated address carefully, verify the preview, and upload a legible supporting document from UIDAI\'s accepted list.',
        ),
        ProcedureStep(
          title: 'Confirm fee payment and save SRN',
          detail:
              'Pay the applicable fee online for updates or PVC orders, and record the Service Request Number (SRN).',
        ),
        ProcedureStep(
          title: 'Track status and download updated e-Aadhaar',
          detail:
              'Check completion using the SRN on MyAadhaar. Once approved, download your latest e-Aadhaar PDF.',
        ),
      ],
      references: [
        OfficialReference(
          label: 'MyAadhaar Self-Service Portal',
          authority: 'Unique Identification Authority of India (UIDAI)',
          url: 'https://myaadhaar.uidai.gov.in',
          note:
              'Official portal for OTP-based Aadhaar downloads, address updates, PVC orders, and status tracking.',
        ),
        OfficialReference(
          label: 'UIDAI Official Website',
          authority: 'Unique Identification Authority of India (UIDAI)',
          url: 'https://uidai.gov.in',
          note:
              'Official circulars, accepted document lists, and nearest enrollment centre details.',
        ),
      ],
      safetyTip:
          'Never share your OTP with anyone. Use only uidai.gov.in domains and consider locking biometrics when not needed.',
    ),
    CivicGuide(
      id: 'pan_card_application',
      title: 'Apply for Instant e-PAN or Physical PAN Card',
      category: 'Identity',
      summary:
          'Generate a free Instant e-PAN using Aadhaar on the Income Tax portal, or apply for a new/updated physical PAN card via authorized agencies.',
      estimatedTime: 'Instant (e-PAN) / 2–3 weeks (physical)',
      feeNote: 'Free e-PAN; standard fee for physical card',
      eligibility: [
        'Individuals, Hindu Undivided Families, and entities requiring a tax identity number',
        'For free Instant e-PAN: must have a valid Aadhaar linked to an active mobile number and no previously allotted PAN',
        'Minors and applicants seeking corrections/reprints should use Protean or UTIITSL',
      ],
      documents: [
        'Aadhaar number linked to an active mobile number (for Instant e-PAN)',
        'Proof of identity, address, and date of birth (for physical applications)',
        'Photograph and signature scan (if applying via Protean/UTIITSL)',
      ],
      steps: [
        ProcedureStep(
          title: 'Choose Instant e-PAN or physical PAN',
          detail:
              'For a first-time paperless e-PAN linked to Aadhaar, open incometax.gov.in. For physical cards or corrections, use Protean or UTIITSL.',
        ),
        ProcedureStep(
          title: 'Complete Aadhaar OTP verification',
          detail:
              'Enter your Aadhaar number, confirm details match your ID, and verify using the OTP sent to your registered mobile number.',
        ),
        ProcedureStep(
          title: 'Submit form details and pay fee (physical only)',
          detail:
              'If applying for a physical card or correction, upload required proofs and pay the authorized fee online.',
        ),
        ProcedureStep(
          title: 'Save your acknowledgement number',
          detail:
              'Keep the acknowledgement number to track issuance status online.',
        ),
        ProcedureStep(
          title: 'Download e-PAN and confirm Aadhaar link',
          detail:
              'Download your digitally signed e-PAN once allotted and confirm your PAN-Aadhaar link status on the e-Filing portal.',
        ),
      ],
      references: [
        OfficialReference(
          label: 'Income Tax e-Filing Portal',
          authority: 'Income Tax Department, Government of India',
          url: 'https://www.incometax.gov.in',
          note:
              'Official portal for free Instant e-PAN generation, download, and PAN-Aadhaar linking.',
        ),
        OfficialReference(
          label: 'Protean (formerly NSDL) PAN Services',
          authority: 'Authorized PAN Infrastructure Provider',
          url: 'https://onlineservices.proteantech.in',
          note:
              'Authorized service for physical PAN applications, corrections, and reprints.',
        ),
      ],
      safetyTip:
          'Instant e-PAN is completely free on incometax.gov.in. Check the official Income Tax portal for authorized providers before paying fees.',
    ),
    CivicGuide(
      id: 'cpgrams_grievance',
      title: 'Lodge a Public Grievance (CPGRAMS)',
      category: 'Civic Services',
      summary:
          'File complaints about public service delivery against Central Ministries, Departments, or participating State bodies and track resolution.',
      estimatedTime: 'Acknowledged immediately; tracked online',
      feeNote: 'Free of charge',
      eligibility: [
        'Any citizen or resident facing a public service delivery grievance',
        'Complaint must concern a Central Ministry, Department, or participating State authority',
        'Excludes RTI matters, sub-judice court cases, religious matters, and unresolved internal service disputes',
      ],
      documents: [
        'Active mobile number or email address for registration',
        'Relevant department/ministry name',
        'Brief factual summary with dates and reference numbers',
        'Supporting PDF/document (optional attachment)',
      ],
      steps: [
        ProcedureStep(
          title: 'Register on the CPGRAMS portal',
          detail:
              'Visit pgportal.gov.in, sign up with your mobile number or email, and log in.',
        ),
        ProcedureStep(
          title: 'Select the concerned ministry or department',
          detail:
              'Pick "Lodge Public Grievance" and choose the specific government department or state office involved.',
        ),
        ProcedureStep(
          title: 'Describe the grievance clearly',
          detail:
              'Summarize what happened, include dates and previous application/reference IDs, and attach supporting proof if available.',
        ),
        ProcedureStep(
          title: 'Submit and save your registration ID',
          detail:
              'Upon submission, save the unique registration number sent via SMS/email for tracking.',
        ),
        ProcedureStep(
          title: 'Track status, rate resolution, or appeal',
          detail:
              'Monitor action taken on pgportal.gov.in. If unsatisfied after disposal, submit feedback ("Poor") to unlock the appeal option.',
        ),
      ],
      references: [
        OfficialReference(
          label: 'CPGRAMS Public Grievance Portal',
          authority: 'DARPG, Government of India',
          url: 'https://pgportal.gov.in',
          note:
              'Official 24x7 portal for lodging public grievances, checking status, and submitting appeals.',
        ),
      ],
      safetyTip:
          'CPGRAMS does not handle RTI requests, court/sub-judice cases, or religious matters—use dedicated official channels for those.',
    ),
  ];

  List<String> get categories {
    final unique = <String>{allCategory};
    for (final guide in _guides) {
      unique.add(guide.category);
    }
    return unique.toList(growable: false);
  }

  List<CivicGuide> getGuides({
    String category = allCategory,
    String query = '',
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final wordStartPattern = normalizedQuery.isEmpty
        ? null
        : RegExp('\\b${RegExp.escape(normalizedQuery)}');

    return _guides.where((guide) {
      final matchesCategory =
          category == allCategory || guide.category == category;
      if (!matchesCategory) return false;
      if (wordStartPattern == null) return true;

      return wordStartPattern.hasMatch(guide.title.toLowerCase()) ||
          wordStartPattern.hasMatch(guide.category.toLowerCase()) ||
          wordStartPattern.hasMatch(guide.summary.toLowerCase()) ||
          guide.documents.any(
            (doc) => wordStartPattern.hasMatch(doc.toLowerCase()),
          ) ||
          guide.steps.any(
            (step) => wordStartPattern.hasMatch(step.title.toLowerCase()),
          ) ||
          guide.references.any(
            (ref) =>
                wordStartPattern.hasMatch(ref.label.toLowerCase()) ||
                wordStartPattern.hasMatch(ref.authority.toLowerCase()),
          );
    }).toList(growable: false);
  }
}
