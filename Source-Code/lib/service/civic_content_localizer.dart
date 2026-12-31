import '../model/app_language.dart';
import '../model/civic_guide.dart';
import '../model/daily_challenge.dart';

abstract final class CivicContentLocalizer {
  static CivicGuide localizeGuide(CivicGuide guide, AppLanguage language) {
    if (language == AppLanguage.english) return guide;
    final tr = _tamilGuides[guide.id];
    if (tr == null) return guide;

    return CivicGuide(
      id: guide.id,
      title: tr.title,
      category: guide.category,
      summary: tr.summary,
      estimatedTime: tr.estimatedTime,
      feeNote: tr.feeNote,
      eligibility: tr.eligibility,
      documents: tr.documents,
      steps: tr.steps,
      references: [
        for (var i = 0; i < guide.references.length; i++)
          OfficialReference(
            label: i < tr.referenceLabels.length
                ? tr.referenceLabels[i]
                : guide.references[i].label,
            authority: i < tr.referenceAuthorities.length
                ? tr.referenceAuthorities[i]
                : guide.references[i].authority,
            url: guide.references[i].url,
            note: i < tr.referenceNotes.length
                ? tr.referenceNotes[i]
                : guide.references[i].note,
          ),
      ],
      safetyTip: tr.safetyTip,
    );
  }

  static DailyChallenge localizeDailyChallenge(
    DailyChallenge challenge,
    AppLanguage language,
  ) {
    if (language == AppLanguage.english) return challenge;
    final tr = _tamilDailyChallenges[challenge.id];
    if (tr == null) return challenge;

    return DailyChallenge(
      id: challenge.id,
      topic: tr.topic,
      question: tr.question,
      options: tr.options,
      correctIndex: challenge.correctIndex,
      explanation: tr.explanation,
    );
  }

  static const Map<String, _TamilGuide> _tamilGuides = {
    'rti_application': _TamilGuide(
      title: 'தகவல் அறியும் உரிமை (RTI) விண்ணப்பம் தாக்கல்',
      summary:
          'மத்திய அரசு அமைச்சகங்கள் மற்றும் துறைகளிடமிருந்து அதிகாரப்பூர்வ பதிவுகள் மற்றும் பொதுத் தகவல்களை RTI சட்டத்தின் கீழ் கோரலாம்.',
      estimatedTime: '30 நாட்கள் பதில் காலம்',
      feeNote: 'சாதாரண கட்டணம் (BPL விலக்கு)',
      eligibility: [
        'இந்தியக் குடிமகனாக இருக்க வேண்டும்',
        'கோரப்படும் தகவல் மத்திய அரசு அமைச்சகம் அல்லது பொது அதிகார அமைப்பைச் சேர்ந்ததாக இருக்க வேண்டும்',
        'செல்லுபடியாகும் வறுமைக் கோட்டிற்குக் கீழ் (BPL) அட்டை வைத்திருப்பவர்களுக்குக் கட்டண விலக்கு உண்டு',
      ],
      documents: [
        'OTP அறிவிப்புகளுக்காகச் செயலில் உள்ள மின்னஞ்சல் & கைபேசி எண்',
        'சம்பந்தப்பட்ட அமைச்சகம் அல்லது பொது அதிகார அமைப்பின் விவரம்',
        'கோரப்படும் கேள்விகள் அல்லது ஆவணங்களின் தெளிவான சுருக்கப் பட்டியல்',
        'BPL சான்றிதழ் நகல் (கட்டண விலக்கு கோரினால் மட்டும்)',
      ],
      steps: [
        ProcedureStep(
          title: 'அதிகாரப்பூர்வ மத்திய RTI தளத்தைத் திறக்கவும்',
          detail:
              'rtionline.gov.in சென்று "Submit Request" என்பதைத் தேர்ந்தெடுக்கவும். மாநில அரசுத் துறைகளுக்குத் தனி மாநில RTI தளங்கள் உள்ளன.',
        ),
        ProcedureStep(
          title: 'விதிகளை ஏற்றுத் துறையைத் தேர்ந்தெடுக்கவும்',
          detail:
              'வழிகாட்டுதல்களைப் படித்து, சரியான அமைச்சகம்/துறை மற்றும் பொது அதிகார அமைப்பைத் தேர்வுசெய்யவும்.',
        ),
        ProcedureStep(
          title: 'தெளிவான RTI விண்ணப்பத்தை எழுதவும்',
          detail:
              'உங்கள் தொடர்பு விவரங்களையும் உண்மை அடிப்படையிலான குறிப்பிட்ட கேள்விகளையும் உள்ளிடவும்.',
        ),
        ProcedureStep(
          title: 'கட்டணம் செலுத்தவும் அல்லது BPL சான்றை இணைக்கவும்',
          detail:
              'UPI, அட்டை அல்லது நெட் பேங்கிங் மூலம் கட்டணம் செலுத்தவும்; BPL என்றால் சான்றிதழைப் பதிவேற்றவும்.',
        ),
        ProcedureStep(
          title: 'பதிவு எண்ணைச் சேமித்து நிலையைக் கண்காணிக்கவும்',
          detail:
              '30 நாட்களுக்குள் பதில் கிடைக்கவில்லை எனில் முதல் மேல்முறையீடு செய்யப் பதிவு எண்ணைப் பாதுகாக்கவும்.',
        ),
      ],
      referenceLabels: ['RTI ஆன்லைன் தளம்'],
      referenceAuthorities: ['இந்திய அரசு (மத்திய அமைச்சகங்கள் & துறைகள்)'],
      referenceNotes: [
        'இந்தியக் குடிமக்கள் மத்திய RTI விண்ணப்பம், கட்டணம் மற்றும் மேல்முறையீட்டைச் செய்ய அதிகாரப்பூர்வ தளம்.',
      ],
      safetyTip:
          'தனிப்பட்ட விவரங்கள் அல்லது கட்டணம் செலுத்தும் முன் இணைய முகவரி .gov.in என முடிகிறதா என்பதை எப்போதும் சரிபார்க்கவும்.',
    ),
    'voter_id_registration': _TamilGuide(
      title: 'வாக்காளர் அடையாள அட்டை (EPIC) பதிவு / திருத்தம்',
      summary:
          'புதிய வாக்காளராகப் பதிவுசெய்யவும், விவரங்களைத் திருத்தவும், முகவரி மாற்றவும் அல்லது e-EPIC பதிவிறக்கம் செய்யவும் ECI தளத்தைப் பயன்படுத்தவும்.',
      estimatedTime: '2–4 வாரங்கள் சரிபார்ப்பு',
      feeNote: 'முற்றிலும் இலவசம்',
      eligibility: [
        'இந்தியக் குடிமகனாக இருக்க வேண்டும்',
        '18 வயது அல்லது அதற்கு மேல் நிரம்பியிருக்க வேண்டும்',
        'விண்ணப்பிக்கும் தொகுதியில் வழக்கமாக வசிப்பவராக இருக்க வேண்டும் (அல்லது Form 6A கீழ் வெளிநாடு வாழ் வாக்காளர்)',
      ],
      documents: [
        'சமீபத்திய பாஸ்போர்ட் அளவு புகைப்படம்',
        'வயதுச் சான்று (பிறப்புச் சான்றிதழ், பள்ளிச் சான்றிதழ், PAN அல்லது பாஸ்போர்ட்)',
        'வசிப்பிடச் சான்று (ஆதார், மின்கட்டண ரசீது, வாடகை ஒப்பந்தம் அல்லது வங்கிப் பாஸ்புக்)',
        'தற்போதுள்ள EPIC எண் (Form 8 திருத்தம்/மாற்றத்திற்கு மட்டும்)',
      ],
      steps: [
        ProcedureStep(
          title: 'வாக்காளர் சேவைத் தளத்தில் உள்நுழையவும்',
          detail:
              'voters.eci.gov.in சென்று கைபேசி எண் மற்றும் OTP மூலம் கணக்கை உருவாக்கவும்.',
        ),
        ProcedureStep(
          title: 'சரியான படிவத்தைத் தேர்ந்தெடுக்கவும்',
          detail:
              'புதிய பதிவிற்கு Form 6, வெளிநாட்டினருக்கு Form 6A, திருத்தம்/இடமாற்றத்திற்கு Form 8, நீக்கத்திற்கு Form 7.',
        ),
        ProcedureStep(
          title: 'விவரங்களையும் ஆவணங்களையும் பதிவேற்றவும்',
          detail:
              'பெயர், பிறந்த தேதி, முகவரி ஆகியவற்றை ஆவணங்களில் உள்ளபடி துல்லியமாக உள்ளிடவும்.',
        ),
        ProcedureStep(
          title: 'சரிபார்த்து விண்ணப்பத்தைச் சமர்ப்பிக்கவும்',
          detail:
              'படிவத்தை முழுமையாகச் சரிபார்த்துச் சமர்ப்பித்த பின் குறிப்பு எண்ணைச் சேமிக்கவும்.',
        ),
        ProcedureStep(
          title: 'நிலையைப் பார்த்து e-EPIC பதிவிறக்கம் செய்க',
          detail:
              'ஒப்புதலுக்குப் பிறகு உங்கள் டிஜிட்டல் வாக்காளர் அடையாள அட்டையை (e-EPIC) பதிவிறக்கம் செய்யலாம்.',
        ),
      ],
      referenceLabels: ['வாக்காளர் சேவைத் தளம்'],
      referenceAuthorities: ['இந்தியத் தேர்தல் ஆணையம் (ECI)'],
      referenceNotes: [
        'Form 6, 6A, 7, 8, வாக்காளர் பட்டியல் தேடல் மற்றும் e-EPIC பதிவிறக்கத்திற்கான அதிகாரப்பூர்வ தளம்.',
      ],
      safetyTip:
          'வாக்காளர் பதிவு மற்றும் திருத்தம் இலவசம். அங்கீகரிக்கப்படாத மூன்றாம் தரப்புத் தளங்களில் பணம் செலுத்த வேண்டாம்.',
    ),
    'passport_application': _TamilGuide(
      title: 'இந்தியப் பாஸ்போர்ட் விண்ணப்பம் / புதுப்பித்தல்',
      summary:
          'புதிய அல்லது மறுவெளியீடு பாஸ்போர்ட் விண்ணப்பம், PSK/POPSK சந்திப்பு முன்பதிவு மற்றும் அனுப்புகை நிலைக் கண்காணிப்பு.',
      estimatedTime: '2–5 வாரங்கள் (சாதாரணம்)',
      feeNote: 'புத்தக வகை & சேவைக்கேற்ப கட்டணம்',
      eligibility: [
        'இந்தியக் குடிமகனாக இருக்க வேண்டும்',
        'தற்போதைய முகவரி மற்றும் பிறந்த தேதிக்கான சரியான சான்றுகள் இருக்க வேண்டும்',
        'மறுவெளியீட்டிற்கு முந்தைய பாஸ்போர்ட் வைத்திருக்க வேண்டும்',
      ],
      documents: [
        'தற்போதைய முகவரிச் சான்று (ஆதார், பயன்பாட்டு ரசீது அல்லது வங்கிப் பாஸ்புக்)',
        'பிறந்த தேதி சான்று (பிறப்புச் சான்றிதழ், பள்ளிச் சான்றிதழ் அல்லது PAN)',
        'பழைய பாஸ்போர்ட் புத்தகம் (மறுவெளியீட்டிற்கு மட்டும்)',
        'Non-ECR வகைக்குப் பொருந்தினால் கல்விச் சான்றிதழ்',
      ],
      steps: [
        ProcedureStep(
          title: 'பாஸ்போர்ட் சேவா தளத்தில் பதிவுசெய்யவும்',
          detail: 'passportindia.gov.in சென்று கணக்கைத் தொடங்கி அருகிலுள்ள அலுவலகத்தைத் தேர்வுசெய்யவும்.',
        ),
        ProcedureStep(
          title: 'ஆன்லைன் விண்ணப்பப் படிவத்தை நிரப்பவும்',
          detail: 'புதிய பாஸ்போர்ட் அல்லது மறுவெளியீடு என்பதைத் தேர்ந்தெடுத்து விவரங்களைச் சமர்ப்பிக்கவும்.',
        ),
        ProcedureStep(
          title: 'கட்டணம் செலுத்தி சந்திப்பை முன்பதிவு செய்க',
          detail: 'கட்டணத்தைச் செலுத்தி அருகிலுள்ள PSK/POPSK மையத்தில் நேரத்தைப் பதிவுசெய்யவும்.',
        ),
        ProcedureStep(
          title: 'ஆவணச் சரிபார்ப்பு & உயிரியல் அடையாளப் பதிவு',
          detail: 'அசல் ஆவணங்களுடன் நேரில் சென்று புகைப்படம் மற்றும் கைரேகைப் பதிவை முடிக்கவும்.',
        ),
        ProcedureStep(
          title: 'காவல்துறை சரிபார்ப்பு & நிலைக் கண்காணிப்பு',
          detail: 'File Number மற்றும் பிறந்த தேதி மூலம் பாஸ்போர்ட் நிலையைக் கண்காணிக்கவும்.',
        ),
      ],
      referenceLabels: ['பாஸ்போர்ட் சேவா தளம்'],
      referenceAuthorities: ['வெளியுறவு அமைச்சகம், இந்திய அரசு'],
      referenceNotes: [
        'புதிய/மறுவெளியீடு விண்ணப்பம், கட்டணக் கணக்கிடுதல் மற்றும் சந்திப்பு முன்பதிவுக்கான அதிகாரப்பூர்வ தளம்.',
      ],
      safetyTip:
          'போலி .org/.in/.com தளங்களைத் தவிர்க்கவும். www.passportindia.gov.in தளத்தை மட்டுமே பயன்படுத்தவும்.',
    ),
    'aadhaar_update': _TamilGuide(
      title: 'ஆதார் முகவரி மாற்றம் / e-Aadhaar பதிவிறக்கம்',
      summary:
          'MyAadhaar தளத்தின் மூலம் டிஜிட்டல் ஆதார் பதிவிறக்கம், முகவரி மாற்றம் மற்றும் பயோமெட்ரிக் பூட்டுதல் சேவைகளைப் பெறுங்கள்.',
      estimatedTime: 'மாற்றங்களுக்கு 30 நாட்கள் வரை',
      feeNote: 'e-Aadhaar இலவசம்; மாற்றத்திற்குச் சிறிய கட்டணம்',
      eligibility: [
        'செல்லுபடியாகும் 12 இலக்க ஆதார் எண் இருக்க வேண்டும்',
        'OTP பெறக் கைபேசி எண் ஆதாருடன் இணைக்கப்பட்டிருக்க வேண்டும்',
        'ஆன்லைன் முகவரி மாற்றத்திற்கு அங்கீகரிக்கப்பட்ட முகவரிச் சான்று இருக்க வேண்டும்',
      ],
      documents: [
        'செயலில் உள்ள கைபேசியுடன் இணைந்த 12 இலக்க ஆதார் எண்',
        'செல்லுபடியாகும் முகவரிச் சான்று (முகவரி மாற்றத்திற்கு)',
        'அளவு வரம்பிற்குட்பட்ட தெளிவான PDF/படம்',
      ],
      steps: [
        ProcedureStep(
          title: 'MyAadhaar தளத்தைத் திறக்கவும்',
          detail: 'myaadhaar.uidai.gov.in சென்று ஆதார் எண் மற்றும் OTP மூலம் உள்நுழையவும்.',
        ),
        ProcedureStep(
          title: 'தேவையான சேவையைத் தேர்ந்தெடுக்கவும்',
          detail: 'Download Aadhaar, Address Update அல்லது Lock/Unlock Biometrics தேர்வுசெய்யவும்.',
        ),
        ProcedureStep(
          title: 'முகவரிச் சான்றைப் பதிவேற்றவும்',
          detail: 'புதிய முகவரியைச் சரிபார்த்து UIDAI ஏற்றுக்கொள்ளும் ஆவணத்தைப் பதிவேற்றவும்.',
        ),
        ProcedureStep(
          title: 'கட்டணம் செலுத்தி SRN எண்ணைச் சேமிக்கவும்',
          detail: 'சேவை கோரிக்கை எண்ணை (SRN) நிலைப் பரிசோதனைக்குச் சேமிக்கவும்.',
        ),
        ProcedureStep(
          title: 'நிலையைக் கண்காணித்து PDF பதிவிறக்கவும்',
          detail: 'ஒப்புதல் கிடைத்ததும் புதுப்பிக்கப்பட்ட e-Aadhaar பதிவிறக்கம் செய்யலாம்.',
        ),
      ],
      referenceLabels: ['MyAadhaar சுயசேவை தளம்', 'UIDAI அதிகாரப்பூர்வ தளம்'],
      referenceAuthorities: [
        'இந்தியத் தனித்துவ அடையாள ஆணையம் (UIDAI)',
        'இந்தியத் தனித்துவ அடையாள ஆணையம் (UIDAI)',
      ],
      referenceNotes: [
        'OTP அடிப்படையிலான பதிவிறக்கம், முகவரி மாற்றம் மற்றும் நிலைக் கண்காணிப்புக்கான தளம்.',
        'அறிவிப்புகள், ஆவணப் பட்டியல்கள் மற்றும் பதிவு மைய விவரங்கள்.',
      ],
      safetyTip:
          'உங்கள் OTP எண்ணை யாருடனும் பகிர வேண்டாம். uidai.gov.in தளங்களை மட்டுமே பயன்படுத்தவும்.',
    ),
    'pan_card_application': _TamilGuide(
      title: 'உடனடி e-PAN / PAN அட்டை விண்ணப்பம்',
      summary:
          'ஆதார் மூலம் இலவச உடனடி e-PAN பெறுவது அல்லது அங்கீகரிக்கப்பட்ட முகவர்கள் மூலம் PAN அட்டை விண்ணப்பிப்பது.',
      estimatedTime: 'உடனடி (e-PAN) / 2–3 வாரங்கள் (அட்டை)',
      feeNote: 'e-PAN இலவசம்; அட்டைக்குச் சாதாரண கட்டணம்',
      eligibility: [
        'வரி அடையாள எண் தேவைப்படும் தனிநபர்கள் மற்றும் நிறுவனங்கள்',
        'இலவச e-PAN பெற: கைபேசியுடன் இணைந்த ஆதார் மற்றும் முந்தைய PAN இல்லாதிருத்தல் அவசியம்',
        'திருத்தங்கள்/மறுஅச்சுக்கு Protean அல்லது UTIITSL பயன்படுத்தலாம்',
      ],
      documents: [
        'கைபேசியுடன் இணைந்த ஆதார் எண் (உடனடி e-PAN பெற)',
        'அடையாள, முகவரி மற்றும் பிறந்த தேதி சான்றுகள் (அட்டை விண்ணப்பத்திற்கு)',
        'புகைப்படம் மற்றும் கையொப்ப நகல்',
      ],
      steps: [
        ProcedureStep(
          title: 'e-PAN அல்லது இயற்பியல் PAN தேர்ந்தெடுக்கவும்',
          detail: 'இலவச உடனடி e-PAN பெற incometax.gov.in தளத்தைத் திறக்கவும்.',
        ),
        ProcedureStep(
          title: 'ஆதார் OTP சரிபார்ப்பை முடிக்கவும்',
          detail: 'ஆதார் எண்ணை உள்ளிட்டுப் பதிவுசெய்யப்பட்ட கைபேசிக்கு வரும் OTP மூலம் உறுதிப்படுத்தவும்.',
        ),
        ProcedureStep(
          title: 'படிவம் & கட்டணம் (அட்டைக்கு மட்டும்)',
          detail: 'அட்டை/திருத்த விண்ணப்பத்திற்கு ஆவணங்களைப் பதிவேற்றி அங்கீகரிக்கப்பட்ட கட்டணத்தைச் செலுத்தவும்.',
        ),
        ProcedureStep(
          title: 'ஒப்புகை எண்ணைச் சேமிக்கவும்',
          detail: 'விண்ணப்ப நிலையைச் சரிபார்க்க ஒப்புகை எண்ணைப் பாதுகாக்கவும்.',
        ),
        ProcedureStep(
          title: 'e-PAN பதிவிறக்கி ஆதார் இணைப்பை உறுதி செய்க',
          detail: 'டிஜிட்டல் கையொப்பமிட்ட e-PAN பதிவிறக்கம் செய்து PAN–ஆதார் இணைப்பைச் சரிபார்க்கவும்.',
        ),
      ],
      referenceLabels: ['வருமான வரி e-Filing தளம்', 'Protean PAN சேவைகள்'],
      referenceAuthorities: [
        'வருமான வரித் துறை, இந்திய அரசு',
        'அங்கீகரிக்கப்பட்ட PAN சேவை நிறுவனம்',
      ],
      referenceNotes: [
        'இலவச உடனடி e-PAN மற்றும் PAN–ஆதார் இணைப்பிற்கான அதிகாரப்பூர்வ தளம்.',
        'புதிய PAN அட்டை, திருத்தம் மற்றும் மறுஅச்சிற்கான அங்கீகரிக்கப்பட்ட தளம்.',
      ],
      safetyTip:
          'உடனடி e-PAN சேவை incometax.gov.in தளத்தில் முற்றிலும் இலவசம்.',
    ),
    'cpgrams_grievance': _TamilGuide(
      title: 'பொதுப் புகார் பதிவு (CPGRAMS)',
      summary:
          'மத்திய அமைச்சகங்கள் மற்றும் பங்கேற்கும் மாநிலத் துறைகளின் பொது சேவை குறைபாடுகள் குறித்து 24x7 புகார் அளித்துக் கண்காணிக்கவும்.',
      estimatedTime: 'உடனடி ஒப்புகை; ஆன்லைன் கண்காணிப்பு',
      feeNote: 'முற்றிலும் இலவசம்',
      eligibility: [
        'பொது சேவை குறைபாட்டை எதிர்கொள்ளும் எந்தவொரு குடிமகனும்',
        'மத்திய அமைச்சகம், துறை அல்லது பங்கேற்கும் மாநில அமைப்பு பற்றிய புகாராக இருக்க வேண்டும்',
        'RTI, நீதிமன்ற வழக்குகள் மற்றும் மத விவகாரங்கள் இதில் அடங்கா',
      ],
      documents: [
        'பதிவுக்காகச் செயலில் உள்ள கைபேசி எண் அல்லது மின்னஞ்சல்',
        'சம்பந்தப்பட்ட துறை/அமைச்சகப் பெயர்',
        'தேதிகள் & குறிப்பு எண்களுடன் சுருக்கமான புகார் விவரம்',
        'ஆதரவு PDF/ஆவணம் (விருப்பத்திற்கு)',
      ],
      steps: [
        ProcedureStep(
          title: 'CPGRAMS தளத்தில் பதிவுசெய்யவும்',
          detail: 'pgportal.gov.in சென்று கைபேசி எண் அல்லது மின்னஞ்சல் மூலம் உள்நுழையவும்.',
        ),
        ProcedureStep(
          title: 'சம்பந்தப்பட்ட துறையைத் தேர்ந்தெடுக்கவும்',
          detail: '"Lodge Public Grievance" என்பதைத் தேர்ந்தெடுத்துத் துறையைக் குறிப்பிடவும்.',
        ),
        ProcedureStep(
          title: 'புகாரைத் தெளிவாக விவரிக்கவும்',
          detail: 'நிகழ்வு, தேதிகள் மற்றும் முந்தைய விண்ணப்ப எண்களை உள்ளிட்டுச் சான்றுகளை இணைக்கவும்.',
        ),
        ProcedureStep(
          title: 'சமர்ப்பித்துப் பதிவு எண்ணைச் சேமிக்கவும்',
          detail: 'SMS/மின்னஞ்சலில் வரும் தனித்துவ பதிவு எண்ணைக் கண்காணிப்புக்குச் சேமிக்கவும்.',
        ),
        ProcedureStep(
          title: 'நிலையைக் கண்காணித்து மேல்முறையீடு செய்யவும்',
          detail: 'தீர்வில் திருப்தி இல்லையென்றால் "Poor" மதிப்பீடு அளித்து மேல்முறையீடு செய்யலாம்.',
        ),
      ],
      referenceLabels: ['CPGRAMS பொதுப் புகார் தளம்'],
      referenceAuthorities: ['DARPG, இந்திய அரசு'],
      referenceNotes: [
        'புகார் பதிவு, நிலைப் பரிசோதனை மற்றும் மேல்முறையீட்டிற்கான அதிகாரப்பூர்வ 24x7 தளம்.',
      ],
      safetyTip:
          'RTI கோரிக்கைகள் மற்றும் நீதிமன்ற வழக்குகளுக்குத் தனி அதிகாரப்பூர்வ வழிமுறைகளைப் பயன்படுத்தவும்.',
    ),
  };

  static const Map<String, _TamilDailyChallenge> _tamilDailyChallenges = {
    'dc_preamble': _TamilDailyChallenge(
      topic: 'அரசியலமைப்பு',
      question:
          'ஒவ்வொரு குடிமகனுக்கும் நிலை மற்றும் வாய்ப்பில் சமத்துவத்தைக் குறிக்கும் முகவுரைச் சொல் எது?',
      options: ['நீதி', 'சமத்துவம்', 'சகோதரத்துவம்', 'இறையாண்மை'],
      explanation:
          'சமத்துவம் எந்தப் பாகுபாடுமின்றி சமமான நிலையையும் வாய்ப்பையும் உறுதிசெய்கிறது.',
    ),
    'dc_rights': _TamilDailyChallenge(
      topic: 'அடிப்படை உரிமைகள்',
      question: 'பேச்சு மற்றும் கருத்துச் சுதந்திரத்தைப் பாதுகாக்கும் பிரிவு எது?',
      options: ['பிரிவு 14', 'பிரிவு 19(1)(a)', 'பிரிவு 21A', 'பிரிவு 32'],
      explanation:
          'பிரிவு 19(1)(a) நியாயமான கட்டுப்பாடுகளுக்கு உட்பட்டு பேச்சு சுதந்திரத்தை வழங்குகிறது.',
    ),
    'dc_duties': _TamilDailyChallenge(
      topic: 'அடிப்படை கடமைகள்',
      question: 'பிரிவு 51A கீழ் அடிப்படை கடமைகளை அறிமுகப்படுத்திய திருத்தம் எது?',
      options: ['42வது திருத்தம்', '44வது திருத்தம்', '73வது திருத்தம்', '86வது திருத்தம்'],
      explanation:
          '1976-ஆம் ஆண்டின் 42வது திருத்தம் அடிப்படை கடமைகள் கொண்ட பகுதி IV-A ஐச் சேர்த்தது.',
    ),
    'dc_local_gov': _TamilDailyChallenge(
      topic: 'உள்ளாட்சி ஆட்சி',
      question: 'பஞ்சாயத்து ராஜ் அமைப்புகளுக்கு அரசியலமைப்பு அந்தஸ்து அளித்த திருத்தம் எது?',
      options: ['52வது திருத்தம்', '61வது திருத்தம்', '73வது திருத்தம்', '74வது திருத்தம்'],
      explanation:
          '73வது திருத்தம் மூன்று அடுக்கு பஞ்சாயத்து ராஜ் முறையை நிறுவியது.',
    ),
    'dc_parliament': _TamilDailyChallenge(
      topic: 'நாடாளுமன்றம்',
      question: 'மாநிலங்கள் அவை என அழைக்கப்படும் நாடாளுமன்ற அவை எது?',
      options: ['மக்களவை (Lok Sabha)', 'மாநிலங்களவை (Rajya Sabha)', 'சட்டமன்றம்', 'கிராம சபை'],
      explanation:
          'மாநிலங்களவை (Rajya Sabha) மாநிலங்கள் மற்றும் யூனியன் பிரதேசங்களைப் பிரதிநிதித்துவப்படுத்துகிறது.',
    ),
    'dc_elections': _TamilDailyChallenge(
      topic: 'தேர்தல்கள்',
      question: 'இந்திய பொதுத் தேர்தல்களில் வாக்களிக்கக் குறைந்தபட்ச வயது என்ன?',
      options: ['16 வயது', '18 வயது', '21 வயது', '25 வயது'],
      explanation:
          '61வது அரசியலமைப்புத் திருத்தம் வாக்களிக்கும் வயதை 21 லிருந்து 18 ஆகக் குறைத்தது.',
    ),
    'dc_judiciary': _TamilDailyChallenge(
      topic: 'நீதித்துறை',
      question: 'சட்டவிரோதக் காவலிலிருந்து ஒருவரைப் பாதுகாக்க நீதிமன்றம் பிறப்பிக்கும் நீதிப்பேராணை எது?',
      options: ['மாண்டமஸ்', 'ஆட்கொணர்வு நீதிப்பேராணை (Habeas Corpus)', 'செர்டியோரரி', 'குவோ வாரன்டோ'],
      explanation:
          'ஆட்கொணர்வு நீதிப்பேராணை தடுத்து வைக்கப்பட்ட நபரை நீதிமன்றத்தில் ஆஜர்படுத்த உத்தரவிடுகிறது.',
    ),
  };
}

class _TamilGuide {
  const _TamilGuide({
    required this.title,
    required this.summary,
    required this.estimatedTime,
    required this.feeNote,
    required this.eligibility,
    required this.documents,
    required this.steps,
    required this.referenceLabels,
    required this.referenceAuthorities,
    required this.referenceNotes,
    required this.safetyTip,
  });

  final String title;
  final String summary;
  final String estimatedTime;
  final String feeNote;
  final List<String> eligibility;
  final List<String> documents;
  final List<ProcedureStep> steps;
  final List<String> referenceLabels;
  final List<String> referenceAuthorities;
  final List<String> referenceNotes;
  final String safetyTip;
}

class _TamilDailyChallenge {
  const _TamilDailyChallenge({
    required this.topic,
    required this.question,
    required this.options,
    required this.explanation,
  });

  final String topic;
  final String question;
  final List<String> options;
  final String explanation;
}
