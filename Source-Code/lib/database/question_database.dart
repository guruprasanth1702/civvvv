import '../model/quiz_pack.dart';

abstract final class QuestionDatabase {
  static const List<QuizQuestion> questions = [
    ..._constitutionQuestions,
    ..._rightsAndLawQuestions,
    ..._governanceQuestions,
    ..._civicServicesQuestions,
  ];

  static const List<QuizQuestion> _constitutionQuestions = [
    // Constitution — Easy (9)
    QuizQuestion(
      id: 'c01',
      category: 'Constitution',
      difficulty: QuizDifficulty.easy,
      question: 'When did the Constitution of India come into effect?',
      options: [
        '15 August 1947',
        '26 November 1949',
        '26 January 1950',
        '2 October 1950',
      ],
      correctIndex: 2,
      explanation:
          'Adopted on 26 November 1949, the Constitution came into force on 26 January 1950 (Republic Day).',
    ),
    QuizQuestion(
      id: 'c02',
      category: 'Constitution',
      difficulty: QuizDifficulty.easy,
      question: 'Which body drafted the Constitution of India?',
      options: [
        'Parliament of India',
        'Constituent Assembly',
        'Supreme Court Bench',
        'Planning Commission',
      ],
      correctIndex: 1,
      explanation:
          'The Constituent Assembly drafted the Constitution with Dr. B. R. Ambedkar chairing the Drafting Committee.',
    ),
    QuizQuestion(
      id: 'c03',
      category: 'Constitution',
      difficulty: QuizDifficulty.easy,
      question: 'Who is the constitutional head of the Union Executive?',
      options: [
        'Prime Minister',
        'Chief Justice of India',
        'President of India',
        'Speaker of Lok Sabha',
      ],
      correctIndex: 2,
      explanation:
          'Article 53 vests the executive power of the Union in the President of India.',
    ),
    QuizQuestion(
      id: 'c04',
      category: 'Constitution',
      difficulty: QuizDifficulty.easy,
      question: 'Who was the Chairman of the Drafting Committee of the Indian Constitution?',
      options: [
        'Dr. Rajendra Prasad',
        'Dr. B. R. Ambedkar',
        'Jawaharlal Nehru',
        'Sardar Vallabhbhai Patel',
      ],
      correctIndex: 1,
      explanation:
          'Dr. B. R. Ambedkar chaired the seven-member Drafting Committee formed in August 1947.',
    ),
    QuizQuestion(
      id: 'c05',
      category: 'Constitution',
      difficulty: QuizDifficulty.easy,
      question: 'On which date is Constitution Day (Samvidhan Divas) observed in India?',
      options: [
        '26 January',
        '15 August',
        '26 November',
        '2 October',
      ],
      correctIndex: 2,
      explanation:
          'Constitution Day marks the adoption of the Constitution by the Constituent Assembly on 26 November 1949.',
    ),
    QuizQuestion(
      id: 'c06',
      category: 'Constitution',
      difficulty: QuizDifficulty.easy,
      question: 'What is the introductory statement at the beginning of the Constitution called?',
      options: [
        'Appendix',
        'Preamble',
        'Directive Note',
        'Schedule One',
      ],
      correctIndex: 1,
      explanation:
          'The Preamble sets out the core ideals, objectives, and source of authority of the Constitution.',
    ),
    QuizQuestion(
      id: 'c07',
      category: 'Constitution',
      difficulty: QuizDifficulty.easy,
      question: 'Who was the permanent President of the Constituent Assembly?',
      options: [
        'Dr. Sachchidananda Sinha',
        'Dr. Rajendra Prasad',
        'B. N. Rau',
        'H. C. Mukherjee',
      ],
      correctIndex: 1,
      explanation:
          'Dr. Rajendra Prasad was elected permanent President of the Constituent Assembly on 11 December 1946.',
    ),
    QuizQuestion(
      id: 'c08',
      category: 'Constitution',
      difficulty: QuizDifficulty.easy,
      question: 'With which words does the Preamble of the Constitution of India begin?',
      options: [
        'In the name of Parliament',
        'We, the People of India',
        'By order of the States',
        'Citizens of the Republic',
      ],
      correctIndex: 1,
      explanation:
          'The opening words affirm that ultimate sovereignty rests with the people of India.',
    ),
    QuizQuestion(
      id: 'c09',
      category: 'Constitution',
      difficulty: QuizDifficulty.easy,
      question: 'Which document is the supreme law of India?',
      options: [
        'Indian Penal Code',
        'Government of India Act 1935',
        'Constitution of India',
        'Representation of the People Act',
      ],
      correctIndex: 2,
      explanation:
          'Every law and government action in India must conform to the Constitution of India.',
    ),

    // Constitution — Medium (9)
    QuizQuestion(
      id: 'c10',
      category: 'Constitution',
      difficulty: QuizDifficulty.medium,
      question:
          'Which Amendment added the words "Socialist" and "Secular" to the Preamble?',
      options: [
        '24th Amendment',
        '42nd Amendment',
        '44th Amendment',
        '73rd Amendment',
      ],
      correctIndex: 1,
      explanation:
          'The 42nd Constitutional Amendment Act of 1976 amended the Preamble.',
    ),
    QuizQuestion(
      id: 'c11',
      category: 'Constitution',
      difficulty: QuizDifficulty.medium,
      question:
          'Which schedule divides legislative powers into Union, State, and Concurrent Lists?',
      options: [
        'Fifth Schedule',
        'Sixth Schedule',
        'Seventh Schedule',
        'Eighth Schedule',
      ],
      correctIndex: 2,
      explanation:
          'The Seventh Schedule specifies the three legislative lists defining federal distribution of powers.',
    ),
    QuizQuestion(
      id: 'c12',
      category: 'Constitution',
      difficulty: QuizDifficulty.medium,
      question:
          'Which schedule lists the languages recognized by the Constitution of India?',
      options: [
        'Fourth Schedule',
        'Eighth Schedule',
        'Ninth Schedule',
        'Twelfth Schedule',
      ],
      correctIndex: 1,
      explanation:
          'The Eighth Schedule currently lists 22 constitutionally recognized languages.',
    ),
    QuizQuestion(
      id: 'c13',
      category: 'Constitution',
      difficulty: QuizDifficulty.medium,
      question: 'How many Schedules were originally included in the Constitution of India in 1950?',
      options: ['8', '10', '12', '14'],
      correctIndex: 0,
      explanation:
          'The Constitution originally contained 8 Schedules; subsequent amendments expanded the total to 12.',
    ),
    QuizQuestion(
      id: 'c14',
      category: 'Constitution',
      difficulty: QuizDifficulty.medium,
      question: 'Which country inspired the Directive Principles of State Policy (DPSP) in India?',
      options: ['United States', 'Ireland', 'Canada', 'Australia'],
      correctIndex: 1,
      explanation:
          'India borrowed the concept of Directive Principles from the Irish Constitution.',
    ),
    QuizQuestion(
      id: 'c15',
      category: 'Constitution',
      difficulty: QuizDifficulty.medium,
      question: 'From which Constitution did India adopt the idea of Fundamental Rights?',
      options: ['United Kingdom', 'France', 'United States', 'Germany'],
      correctIndex: 2,
      explanation:
          'Part III of the Indian Constitution draws inspiration from the U.S. Bill of Rights.',
    ),
    QuizQuestion(
      id: 'c16',
      category: 'Constitution',
      difficulty: QuizDifficulty.medium,
      question: 'Which Part of the Constitution deals with Citizenship?',
      options: ['Part I', 'Part II', 'Part III', 'Part IV'],
      correctIndex: 1,
      explanation:
          'Articles 5 to 11 in Part II define citizenship provisions at the commencement of the Constitution.',
    ),
    QuizQuestion(
      id: 'c17',
      category: 'Constitution',
      difficulty: QuizDifficulty.medium,
      question: 'Which schedule deals with the allocation of seats in the Rajya Sabha?',
      options: [
        'Second Schedule',
        'Third Schedule',
        'Fourth Schedule',
        'Fifth Schedule',
      ],
      correctIndex: 2,
      explanation:
          'The Fourth Schedule allocates Rajya Sabha seats to States and Union Territories.',
    ),
    QuizQuestion(
      id: 'c18',
      category: 'Constitution',
      difficulty: QuizDifficulty.medium,
      question: 'Who was the Constitutional Adviser to the Constituent Assembly?',
      options: [
        'B. N. Rau',
        'Alladi Krishnaswami Ayyar',
        'K. M. Munshi',
        'G. V. Mavalankar',
      ],
      correctIndex: 0,
      explanation:
          'Sir B. N. Rau served as Constitutional Adviser and prepared the initial draft framework.',
    ),

    // Constitution — Hard (9)
    QuizQuestion(
      id: 'c19',
      category: 'Constitution',
      difficulty: QuizDifficulty.hard,
      question:
          'Which landmark case established the Basic Structure Doctrine?',
      options: [
        'Golaknath v. State of Punjab',
        'Kesavananda Bharati v. State of Kerala',
        'Maneka Gandhi v. Union of India',
        'Minerva Mills v. Union of India',
      ],
      correctIndex: 1,
      explanation:
          'In 1973, the Supreme Court held in Kesavananda Bharati that Parliament cannot alter the basic structure.',
    ),
    QuizQuestion(
      id: 'c20',
      category: 'Constitution',
      difficulty: QuizDifficulty.hard,
      question:
          'Under which Article can the Parliament amend the Constitution?',
      options: ['Article 352', 'Article 356', 'Article 360', 'Article 368'],
      correctIndex: 3,
      explanation:
          'Article 368 outlines the power and procedure for amending the Constitution.',
    ),
    QuizQuestion(
      id: 'c21',
      category: 'Constitution',
      difficulty: QuizDifficulty.hard,
      question:
          'Which Amendment removed the Right to Property from the list of Fundamental Rights?',
      options: [
        '42nd Amendment',
        '44th Amendment',
        '52nd Amendment',
        '61st Amendment',
      ],
      correctIndex: 1,
      explanation:
          'The 44th Amendment Act of 1978 moved the Right to Property to Article 300A as a constitutional legal right.',
    ),
    QuizQuestion(
      id: 'c22',
      category: 'Constitution',
      difficulty: QuizDifficulty.hard,
      question: 'Which Constitution inspired the concurrent list and joint sitting provisions in India?',
      options: ['Canada', 'Australia', 'South Africa', 'Japan'],
      correctIndex: 1,
      explanation:
          'The Concurrent List, freedom of trade, and joint sitting of Parliament were adapted from Australia.',
    ),
    QuizQuestion(
      id: 'c23',
      category: 'Constitution',
      difficulty: QuizDifficulty.hard,
      question: 'Which Article describes India as a "Union of States"?',
      options: ['Article 1', 'Article 2', 'Article 3', 'Article 5'],
      correctIndex: 0,
      explanation:
          'Article 1(1) states: "India, that is Bharat, shall be a Union of States."',
    ),
    QuizQuestion(
      id: 'c24',
      category: 'Constitution',
      difficulty: QuizDifficulty.hard,
      question: 'Which Constitutional Amendment introduced the Goods and Services Tax (GST) framework?',
      options: [
        '99th Amendment',
        '100th Amendment',
        '101st Amendment',
        '103rd Amendment',
      ],
      correctIndex: 2,
      explanation:
          'The 101st Amendment Act of 2016 enabled GST and created the GST Council under Article 279A.',
    ),
    QuizQuestion(
      id: 'c25',
      category: 'Constitution',
      difficulty: QuizDifficulty.hard,
      question: 'Which Schedule was added by the 74th Constitutional Amendment for Municipalities?',
      options: [
        'Ninth Schedule',
        'Tenth Schedule',
        'Eleventh Schedule',
        'Twelfth Schedule',
      ],
      correctIndex: 3,
      explanation:
          'The Twelfth Schedule lists 18 functional items assigned to urban local bodies (Municipalities).',
    ),
    QuizQuestion(
      id: 'c26',
      category: 'Constitution',
      difficulty: QuizDifficulty.hard,
      question: 'Which Objective Resolution formed the philosophical foundation of the Preamble?',
      options: [
        'Nehru Report Resolution',
        'Objectives Resolution of 1946',
        'Cabinet Mission Declaration',
        'Mountbatten Plan Note',
      ],
      correctIndex: 1,
      explanation:
          'Jawaharlal Nehru moved the Objectives Resolution on 13 December 1946, shaping the Preamble.',
    ),
    QuizQuestion(
      id: 'c27',
      category: 'Constitution',
      difficulty: QuizDifficulty.hard,
      question: 'Which Amendment gave constitutional status to the National Commission for Backward Classes?',
      options: [
        '100th Amendment',
        '102nd Amendment',
        '104th Amendment',
        '105th Amendment',
      ],
      correctIndex: 1,
      explanation:
          'The 102nd Amendment Act of 2018 inserted Article 338B granting constitutional status to NCBC.',
    ),
  ];

  static const List<QuizQuestion> _rightsAndLawQuestions = [
    // Rights & Law — Easy (9)
    QuizQuestion(
      id: 'r01',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.easy,
      question: 'Which Article guarantees equality before the law?',
      options: ['Article 14', 'Article 17', 'Article 21', 'Article 25'],
      correctIndex: 0,
      explanation:
          'Article 14 ensures equality before the law and equal protection of the laws.',
    ),
    QuizQuestion(
      id: 'r02',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.easy,
      question: 'Which Fundamental Right abolishes untouchability?',
      options: ['Article 15', 'Article 16', 'Article 17', 'Article 18'],
      correctIndex: 2,
      explanation:
          'Article 17 abolishes untouchability and forbids its practice in any form.',
    ),
    QuizQuestion(
      id: 'r03',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.easy,
      question:
          'Which Article protects the right to life and personal liberty?',
      options: ['Article 14', 'Article 19', 'Article 21', 'Article 29'],
      correctIndex: 2,
      explanation:
          'Article 21 guarantees that no person shall be deprived of life or personal liberty except by procedure established by law.',
    ),
    QuizQuestion(
      id: 'r04',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.easy,
      question: 'How many broad categories of Fundamental Rights are currently guaranteed in Part III?',
      options: ['5', '6', '7', '8'],
      correctIndex: 1,
      explanation:
          'There are six Fundamental Rights: Equality, Freedom, Against Exploitation, Freedom of Religion, Cultural & Educational, and Constitutional Remedies.',
    ),
    QuizQuestion(
      id: 'r05',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.easy,
      question: 'Which Article protects freedom of speech and expression?',
      options: ['Article 14', 'Article 19(1)(a)', 'Article 21A', 'Article 32'],
      correctIndex: 1,
      explanation:
          'Article 19(1)(a) protects freedom of speech and expression subject to reasonable restrictions.',
    ),
    QuizQuestion(
      id: 'r06',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.easy,
      question: 'What is the highest court of appeal in India?',
      options: [
        'High Court',
        'District Court',
        'Supreme Court of India',
        'Lok Adalat',
      ],
      correctIndex: 2,
      explanation:
          'The Supreme Court of India is the apex judicial body and guardian of the Constitution.',
    ),
    QuizQuestion(
      id: 'r07',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.easy,
      question: 'Which Article prohibits employment of children below 14 years in factories or mines?',
      options: ['Article 19', 'Article 21', 'Article 24', 'Article 28'],
      correctIndex: 2,
      explanation:
          'Article 24 forbids employing children under 14 in hazardous occupations.',
    ),
    QuizQuestion(
      id: 'r08',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.easy,
      question: 'Which Fundamental Right protects freedom of conscience and religion?',
      options: ['Article 14–18', 'Article 19–22', 'Article 25–28', 'Article 29–30'],
      correctIndex: 2,
      explanation:
          'Articles 25 to 28 safeguard the right to freedom of religion.',
    ),
    QuizQuestion(
      id: 'r09',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.easy,
      question: 'Which Part of the Constitution contains the Fundamental Rights?',
      options: ['Part II', 'Part III', 'Part IV', 'Part VI'],
      correctIndex: 1,
      explanation:
          'Fundamental Rights are enshrined in Articles 12 to 35 under Part III.',
    ),

    // Rights & Law — Medium (9)
    QuizQuestion(
      id: 'r10',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.medium,
      question:
          'Which Article makes free and compulsory education a Fundamental Right for children aged 6–14?',
      options: ['Article 19', 'Article 21A', 'Article 24', 'Article 45'],
      correctIndex: 1,
      explanation:
          'Article 21A was added by the 86th Constitutional Amendment Act, 2002.',
    ),
    QuizQuestion(
      id: 'r11',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.medium,
      question:
          'Which Article did Dr. B. R. Ambedkar describe as the "heart and soul" of the Constitution?',
      options: ['Article 14', 'Article 19', 'Article 21', 'Article 32'],
      correctIndex: 3,
      explanation:
          'Article 32 guarantees the right to constitutional remedies through Supreme Court writs.',
    ),
    QuizQuestion(
      id: 'r12',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.medium,
      question:
          'Under which Part of the Constitution are Fundamental Duties listed?',
      options: ['Part III', 'Part IV', 'Part IV-A', 'Part V'],
      correctIndex: 2,
      explanation:
          'Part IV-A (Article 51A) lists the Fundamental Duties of every citizen.',
    ),
    QuizQuestion(
      id: 'r13',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.medium,
      question: 'Which writ is issued by a court to protect a person from unlawful detention?',
      options: ['Mandamus', 'Habeas Corpus', 'Certiorari', 'Quo Warranto'],
      correctIndex: 1,
      explanation:
          'Habeas Corpus ("to have the body") requires authorities to produce a detained person before a court.',
    ),
    QuizQuestion(
      id: 'r14',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.medium,
      question: 'Which Article prohibits discrimination by the State on grounds of religion, race, caste, sex, or place of birth?',
      options: ['Article 14', 'Article 15', 'Article 18', 'Article 20'],
      correctIndex: 1,
      explanation:
          'Article 15 forbids discrimination by the State strictly on those specified grounds.',
    ),
    QuizQuestion(
      id: 'r15',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.medium,
      question: 'Which Article abolishes titles except military and academic distinctions?',
      options: ['Article 15', 'Article 16', 'Article 17', 'Article 18'],
      correctIndex: 3,
      explanation:
          'Article 18 abolishes hereditary or state-conferred titles to promote social equality.',
    ),
    QuizQuestion(
      id: 'r16',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.medium,
      question: 'Which Article directs the State to organize free legal aid for the poor?',
      options: ['Article 39A', 'Article 40', 'Article 44', 'Article 48'],
      correctIndex: 0,
      explanation:
          'Article 39A promotes equal justice and free legal aid to ensure opportunities are not denied.',
    ),
    QuizQuestion(
      id: 'r17',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.medium,
      question: 'Which Article protects minorities\' right to establish and administer educational institutions?',
      options: ['Article 25', 'Article 27', 'Article 30', 'Article 31'],
      correctIndex: 2,
      explanation:
          'Article 30 empowers religious and linguistic minorities to establish and manage educational institutions.',
    ),
    QuizQuestion(
      id: 'r18',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.medium,
      question: 'Which committee recommended adding Fundamental Duties to the Constitution?',
      options: [
        'Sarkaria Committee',
        'Swaran Singh Committee',
        'Balwant Rai Mehta Committee',
        'Kothari Commission',
      ],
      correctIndex: 1,
      explanation:
          'The Swaran Singh Committee recommendations led to the 42nd Amendment introducing Part IV-A.',
    ),

    // Rights & Law — Hard (9)
    QuizQuestion(
      id: 'r19',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.hard,
      question:
          'Which writ directs a public official to perform a duty they are legally required to carry out?',
      options: ['Habeas Corpus', 'Mandamus', 'Prohibition', 'Quo Warranto'],
      correctIndex: 1,
      explanation:
          'Mandamus ("we command") directs public authorities to fulfill mandatory statutory duties.',
    ),
    QuizQuestion(
      id: 'r20',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.hard,
      question:
          'Which Article empowers High Courts to issue writs for Fundamental Rights and other purposes?',
      options: ['Article 32', 'Article 136', 'Article 226', 'Article 227'],
      correctIndex: 2,
      explanation:
          'Article 226 grants High Courts wide writ jurisdiction across their territorial limits.',
    ),
    QuizQuestion(
      id: 'r21',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.hard,
      question:
          'How many Fundamental Duties are currently listed under Article 51A?',
      options: ['9', '10', '11', '12'],
      correctIndex: 2,
      explanation:
          'Ten duties were added in 1976; the 11th duty on parents providing education was added by the 86th Amendment in 2002.',
    ),
    QuizQuestion(
      id: 'r22',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.hard,
      question: 'Which writ challenges the legality of a person holding a public office?',
      options: ['Certiorari', 'Quo Warranto', 'Mandamus', 'Habeas Corpus'],
      correctIndex: 1,
      explanation:
          'Quo Warranto ("by what authority") checks whether a claimant legally holds a public office.',
    ),
    QuizQuestion(
      id: 'r23',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.hard,
      question: 'Which Supreme Court judgment recognized the Right to Privacy as intrinsic to Article 21?',
      options: [
        'K. S. Puttaswamy v. Union of India',
        'Shreya Singhal v. Union of India',
        'Navtej Singh Johar v. Union of India',
        'ADM Jabalpur v. Shivkant Shukla',
      ],
      correctIndex: 0,
      explanation:
          'In 2017, a nine-judge bench unanimously affirmed privacy as a Fundamental Right under Article 21.',
    ),
    QuizQuestion(
      id: 'r24',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.hard,
      question: 'Which Article protects against self-incrimination and double jeopardy?',
      options: ['Article 19', 'Article 20', 'Article 22', 'Article 23'],
      correctIndex: 1,
      explanation:
          'Article 20 provides protections against ex-post facto laws, double jeopardy, and self-incrimination.',
    ),
    QuizQuestion(
      id: 'r25',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.hard,
      question: 'Which Fundamental Rights cannot be suspended even during a National Emergency?',
      options: [
        'Articles 14 and 15',
        'Articles 19 and 20',
        'Articles 20 and 21',
        'Articles 21 and 32',
      ],
      correctIndex: 2,
      explanation:
          'After the 44th Amendment, Articles 20 and 21 cannot be suspended under Article 359 during an emergency.',
    ),
    QuizQuestion(
      id: 'r26',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.hard,
      question: 'Which writ is issued by a higher court to quash an order already passed by a lower court exceeding jurisdiction?',
      options: ['Prohibition', 'Certiorari', 'Mandamus', 'Quo Warranto'],
      correctIndex: 1,
      explanation:
          'Certiorari is corrective and quashes an unlawful order, whereas Prohibition prevents one before it is made.',
    ),
    QuizQuestion(
      id: 'r27',
      category: 'Rights & Law',
      difficulty: QuizDifficulty.hard,
      question: 'Which Article defines "the State" for the purpose of enforcing Fundamental Rights?',
      options: ['Article 12', 'Article 13', 'Article 14', 'Article 36'],
      correctIndex: 0,
      explanation:
          'Article 12 defines "the State" to include the Union and State governments, Parliament, legislatures, and local/other authorities.',
    ),
  ];

  static const List<QuizQuestion> _governanceQuestions = [
    // Governance — Easy (9)
    QuizQuestion(
      id: 'g01',
      category: 'Governance',
      difficulty: QuizDifficulty.easy,
      question: 'What is the maximum tenure of a Lok Sabha term normally?',
      options: ['4 years', '5 years', '6 years', 'Permanent house'],
      correctIndex: 1,
      explanation:
          'The Lok Sabha normally serves a term of 5 years from its first sitting.',
    ),
    QuizQuestion(
      id: 'g02',
      category: 'Governance',
      difficulty: QuizDifficulty.easy,
      question:
          'Which constitutional body conducts elections to Parliament and State Legislatures?',
      options: [
        'Finance Commission',
        'Election Commission of India',
        'UPSC',
        'Law Commission',
      ],
      correctIndex: 1,
      explanation:
          'Article 324 vests superintendence and control of elections in the Election Commission of India.',
    ),
    QuizQuestion(
      id: 'g03',
      category: 'Governance',
      difficulty: QuizDifficulty.easy,
      question: 'Who presides over the sittings of the Rajya Sabha?',
      options: [
        'Speaker',
        'Prime Minister',
        'Vice President of India',
        'Chief Justice of India',
      ],
      correctIndex: 2,
      explanation:
          'The Vice President of India serves as the ex-officio Chairman of the Rajya Sabha.',
    ),
    QuizQuestion(
      id: 'g04',
      category: 'Governance',
      difficulty: QuizDifficulty.easy,
      question: 'Which house of Parliament is known as the House of the People?',
      options: ['Rajya Sabha', 'Lok Sabha', 'Vidhan Parishad', 'Gram Sabha'],
      correctIndex: 1,
      explanation:
          'Lok Sabha is the directly elected lower house representing the people of India.',
    ),
    QuizQuestion(
      id: 'g05',
      category: 'Governance',
      difficulty: QuizDifficulty.easy,
      question: 'Who appoints the Prime Minister of India?',
      options: [
        'Chief Justice of India',
        'President of India',
        'Speaker of Lok Sabha',
        'Election Commissioner',
      ],
      correctIndex: 1,
      explanation:
          'Under Article 75, the President appoints the leader commanding majority support in the Lok Sabha as Prime Minister.',
    ),
    QuizQuestion(
      id: 'g06',
      category: 'Governance',
      difficulty: QuizDifficulty.easy,
      question: 'What is the minimum voting age in general elections in India?',
      options: ['16 years', '18 years', '21 years', '25 years'],
      correctIndex: 1,
      explanation:
          'Every eligible citizen aged 18 or above can register to vote under universal adult franchise.',
    ),
    QuizQuestion(
      id: 'g07',
      category: 'Governance',
      difficulty: QuizDifficulty.easy,
      question: 'Who is the executive head of a State Government in India?',
      options: [
        'Governor',
        'Chief Minister',
        'Mayor',
        'District Collector',
      ],
      correctIndex: 0,
      explanation:
          'The Governor is the constitutional/nominal head of a state, acting on the aid and advice of the Chief Minister and Council of Ministers.',
    ),
    QuizQuestion(
      id: 'g08',
      category: 'Governance',
      difficulty: QuizDifficulty.easy,
      question: 'What is the term length of a single member elected to the Rajya Sabha?',
      options: ['4 years', '5 years', '6 years', '7 years'],
      correctIndex: 2,
      explanation:
          'Rajya Sabha is a permanent house where one-third of its members retire every two years after a six-year term.',
    ),
    QuizQuestion(
      id: 'g09',
      category: 'Governance',
      difficulty: QuizDifficulty.easy,
      question: 'What is the village-level assembly of all registered voters called?',
      options: ['Zila Parishad', 'Gram Sabha', 'Block Samiti', 'Municipal Council'],
      correctIndex: 1,
      explanation:
          'The Gram Sabha consists of all adult voters enrolled in the electoral roll of a village panchayat.',
    ),

    // Governance — Medium (9)
    QuizQuestion(
      id: 'g10',
      category: 'Governance',
      difficulty: QuizDifficulty.medium,
      question:
          'Which Amendment lowered the voting age in India from 21 to 18?',
      options: [
        '42nd Amendment',
        '52nd Amendment',
        '61st Amendment',
        '74th Amendment',
      ],
      correctIndex: 2,
      explanation:
          'The 61st Amendment Act of 1988 reduced the minimum voting age to 18 years.',
    ),
    QuizQuestion(
      id: 'g11',
      category: 'Governance',
      difficulty: QuizDifficulty.medium,
      question: 'Which house can introduce a Money Bill in Parliament?',
      options: [
        'Rajya Sabha only',
        'Lok Sabha only',
        'Either house',
        'Joint sitting only',
      ],
      correctIndex: 1,
      explanation:
          'Under Article 109, a Money Bill can only be introduced in the Lok Sabha.',
    ),
    QuizQuestion(
      id: 'g12',
      category: 'Governance',
      difficulty: QuizDifficulty.medium,
      question:
          'Which Amendment gave constitutional status to Panchayati Raj institutions?',
      options: [
        '52nd Amendment',
        '61st Amendment',
        '73rd Amendment',
        '74th Amendment',
      ],
      correctIndex: 2,
      explanation:
          'The 73rd Amendment Act of 1992 established the three-tier Panchayati Raj framework.',
    ),
    QuizQuestion(
      id: 'g13',
      category: 'Governance',
      difficulty: QuizDifficulty.medium,
      question: 'Who summons a joint sitting of both Houses of Parliament?',
      options: [
        'Prime Minister',
        'Speaker of Lok Sabha',
        'President of India',
        'Vice President of India',
      ],
      correctIndex: 2,
      explanation:
          'The President summons a joint sitting under Article 108, and the Speaker of Lok Sabha presides over it.',
    ),
    QuizQuestion(
      id: 'g14',
      category: 'Governance',
      difficulty: QuizDifficulty.medium,
      question: 'What is the minimum age required to contest elections for the Lok Sabha?',
      options: ['18 years', '21 years', '25 years', '30 years'],
      correctIndex: 2,
      explanation:
          'Article 84 sets 25 years as the minimum age for Lok Sabha and 30 years for Rajya Sabha.',
    ),
    QuizQuestion(
      id: 'g15',
      category: 'Governance',
      difficulty: QuizDifficulty.medium,
      question: 'Who audits all receipts and expenditures of the Union and State Governments?',
      options: [
        'Finance Minister',
        'Comptroller and Auditor General',
        'Reserve Bank Governor',
        'Attorney General',
      ],
      correctIndex: 1,
      explanation:
          'The CAG (Article 148) is an independent authority auditing government finances.',
    ),
    QuizQuestion(
      id: 'g16',
      category: 'Governance',
      difficulty: QuizDifficulty.medium,
      question: 'What is the maximum permissible gap between two sessions of Parliament?',
      options: ['3 months', '4 months', '6 months', '12 months'],
      correctIndex: 2,
      explanation:
          'Article 85 requires that no more than six months pass between the last sitting of one session and the first of the next.',
    ),
    QuizQuestion(
      id: 'g17',
      category: 'Governance',
      difficulty: QuizDifficulty.medium,
      question: 'Who is the chief legal adviser to the Government of India?',
      options: [
        'Chief Justice of India',
        'Attorney General for India',
        'Law Secretary',
        'Comptroller General',
      ],
      correctIndex: 1,
      explanation:
          'Under Article 76, the Attorney General advises the Union Government on legal matters.',
    ),
    QuizQuestion(
      id: 'g18',
      category: 'Governance',
      difficulty: QuizDifficulty.medium,
      question: 'What fraction of seats are reserved for women in Panchayati Raj institutions under Article 243D?',
      options: [
        'Not less than one-fourth',
        'Not less than one-third',
        'Exactly one-fifth',
        'Not less than half everywhere',
      ],
      correctIndex: 1,
      explanation:
          'The Constitution mandates at least one-third reservation for women (several states have increased it to 50%).',
    ),

    // Governance — Hard (9)
    QuizQuestion(
      id: 'g19',
      category: 'Governance',
      difficulty: QuizDifficulty.hard,
      question:
          'Who decides whether a bill is a Money Bill under Article 110?',
      options: [
        'President of India',
        'Finance Minister',
        'Speaker of the Lok Sabha',
        'Chairman of the Rajya Sabha',
      ],
      correctIndex: 2,
      explanation:
          'Article 110(3) makes the decision of the Speaker of the Lok Sabha final on whether a bill is a Money Bill.',
    ),
    QuizQuestion(
      id: 'g20',
      category: 'Governance',
      difficulty: QuizDifficulty.hard,
      question:
          'Which schedule contains provisions regarding disqualification on ground of defection?',
      options: [
        'Eighth Schedule',
        'Ninth Schedule',
        'Tenth Schedule',
        'Eleventh Schedule',
      ],
      correctIndex: 2,
      explanation:
          'The Tenth Schedule (anti-defection law) was added by the 52nd Amendment Act of 1985.',
    ),
    QuizQuestion(
      id: 'g21',
      category: 'Governance',
      difficulty: QuizDifficulty.hard,
      question:
          'Which Article deals with the Finance Commission of India?',
      options: ['Article 265', 'Article 280', 'Article 312', 'Article 324'],
      correctIndex: 1,
      explanation:
          'Article 280 mandates constituting a Finance Commission every five years to recommend tax devolution.',
    ),
    QuizQuestion(
      id: 'g22',
      category: 'Governance',
      difficulty: QuizDifficulty.hard,
      question: 'Under which Article can the President promulgate an Ordinance when Parliament is not in session?',
      options: ['Article 112', 'Article 123', 'Article 213', 'Article 352'],
      correctIndex: 1,
      explanation:
          'Article 123 empowers the President to issue Union Ordinances; Governors have similar power under Article 213.',
    ),
    QuizQuestion(
      id: 'g23',
      category: 'Governance',
      difficulty: QuizDifficulty.hard,
      question: 'What is the quorum required to hold a meeting of either House of Parliament?',
      options: [
        'One-fifth of total strength',
        'One-tenth of total strength',
        'One-third of total strength',
        'Simple majority of members',
      ],
      correctIndex: 1,
      explanation:
          'Article 100(3) fixes the quorum at one-tenth of the total number of members of the House.',
    ),
    QuizQuestion(
      id: 'g24',
      category: 'Governance',
      difficulty: QuizDifficulty.hard,
      question: 'Which Article provides for the Annual Financial Statement (Union Budget)?',
      options: ['Article 109', 'Article 110', 'Article 112', 'Article 117'],
      correctIndex: 2,
      explanation:
          'The Constitution refers to the Union Budget as the "Annual Financial Statement" under Article 112.',
    ),
    QuizQuestion(
      id: 'g25',
      category: 'Governance',
      difficulty: QuizDifficulty.hard,
      question: 'To whom is the Union Council of Ministers collectively responsible?',
      options: [
        'President of India',
        'Rajya Sabha',
        'Lok Sabha',
        'Supreme Court',
      ],
      correctIndex: 2,
      explanation:
          'Article 75(3) states that the Council of Ministers is collectively responsible to the House of the People (Lok Sabha).',
    ),
    QuizQuestion(
      id: 'g26',
      category: 'Governance',
      difficulty: QuizDifficulty.hard,
      question: 'Which Parliamentary Committee examines the audit reports submitted by the CAG?',
      options: [
        'Estimates Committee',
        'Public Accounts Committee',
        'Rules Committee',
        'Business Advisory Committee',
      ],
      correctIndex: 1,
      explanation:
          'The Public Accounts Committee scrutinizes government expenditure and CAG audit reports.',
    ),
    QuizQuestion(
      id: 'g27',
      category: 'Governance',
      difficulty: QuizDifficulty.hard,
      question: 'How many days can the Rajya Sabha hold a Money Bill before returning it with recommendations?',
      options: ['7 days', '14 days', '21 days', '30 days'],
      correctIndex: 1,
      explanation:
          'If the Rajya Sabha does not return a Money Bill within 14 days, it is deemed passed by both Houses.',
    ),
  ];

  static const List<QuizQuestion> _civicServicesQuestions = [
    // Civic Services — Easy (9)
    QuizQuestion(
      id: 's01',
      category: 'Civic Services',
      difficulty: QuizDifficulty.easy,
      question:
          'Under the RTI Act, what is the standard response period for a normal information request?',
      options: ['7 days', '15 days', '30 days', '90 days'],
      correctIndex: 2,
      explanation:
          'Public Information Officers must generally reply within 30 days (48 hours if life or liberty is involved).',
    ),
    QuizQuestion(
      id: 's02',
      category: 'Civic Services',
      difficulty: QuizDifficulty.easy,
      question: 'What is CPGRAMS (pgportal.gov.in) primarily used for?',
      options: [
        'Booking train tickets',
        'Filing public service grievances',
        'Filing income tax returns',
        'Applying for a passport',
      ],
      correctIndex: 1,
      explanation:
          'CPGRAMS is the official portal for lodging and tracking public service grievances.',
    ),
    QuizQuestion(
      id: 's03',
      category: 'Civic Services',
      difficulty: QuizDifficulty.easy,
      question:
          'What domain suffix identifies official Indian government portals?',
      options: ['.org', '.com', '.gov.in', '.net'],
      correctIndex: 2,
      explanation:
          'Official Indian government websites use verified .gov.in or .nic.in domains.',
    ),
    QuizQuestion(
      id: 's04',
      category: 'Civic Services',
      difficulty: QuizDifficulty.easy,
      question: 'Which official portal handles Indian voter registration and e-EPIC downloads?',
      options: [
        'voters.eci.gov.in',
        'passportindia.gov.in',
        'rtionline.gov.in',
        'pgportal.gov.in',
      ],
      correctIndex: 0,
      explanation:
          'The Election Commission of India hosts online voter services at voters.eci.gov.in.',
    ),
    QuizQuestion(
      id: 's05',
      category: 'Civic Services',
      difficulty: QuizDifficulty.easy,
      question: 'How many digits are in an Indian Aadhaar number?',
      options: ['8', '10', '12', '16'],
      correctIndex: 2,
      explanation:
          'Aadhaar is a unique 12-digit random identity number issued by UIDAI.',
    ),
    QuizQuestion(
      id: 's06',
      category: 'Civic Services',
      difficulty: QuizDifficulty.easy,
      question: 'How many alphanumeric characters make up a PAN number?',
      options: ['8', '10', '12', '14'],
      correctIndex: 1,
      explanation:
          'A Permanent Account Number (PAN) is a 10-character alphanumeric tax identifier.',
    ),
    QuizQuestion(
      id: 's07',
      category: 'Civic Services',
      difficulty: QuizDifficulty.easy,
      question: 'Which authority issues Aadhaar cards in India?',
      options: ['Election Commission', 'UIDAI', 'Income Tax Department', 'SEBI'],
      correctIndex: 1,
      explanation:
          'The Unique Identification Authority of India (UIDAI) administers Aadhaar enrollment and updates.',
    ),
    QuizQuestion(
      id: 's08',
      category: 'Civic Services',
      difficulty: QuizDifficulty.easy,
      question: 'What is the fee for applying to register as a new voter on the official ECI portal?',
      options: ['Free of charge', 'Rs. 10', 'Rs. 50', 'Rs. 100'],
      correctIndex: 0,
      explanation:
          'Voter registration and correction services on voters.eci.gov.in are free of charge.',
    ),
    QuizQuestion(
      id: 's09',
      category: 'Civic Services',
      difficulty: QuizDifficulty.easy,
      question: 'Which document is officially known as e-EPIC?',
      options: [
        'Digital Passport',
        'Digital Voter ID card',
        'Digital Driving Licence',
        'Digital Ration Card',
      ],
      correctIndex: 1,
      explanation:
          'e-EPIC is the non-editable, downloadable digital version of the Elector Photo Identity Card.',
    ),

    // Civic Services — Medium (9)
    QuizQuestion(
      id: 's10',
      category: 'Civic Services',
      difficulty: QuizDifficulty.medium,
      question:
          'Which ECI form is used to apply for a new Voter ID registration in India?',
      options: ['Form 6', 'Form 7', 'Form 8', 'Form 12'],
      correctIndex: 0,
      explanation:
          'Form 6 is for new electors aged 18+; Form 8 handles corrections and shifting.',
    ),
    QuizQuestion(
      id: 's11',
      category: 'Civic Services',
      difficulty: QuizDifficulty.medium,
      question:
          'Which category of citizens is exempt from paying the RTI application fee?',
      options: [
        'All students',
        'Below Poverty Line (BPL)',
        'Only senior citizens',
        'Private employees',
      ],
      correctIndex: 1,
      explanation:
          'Applicants holding a valid BPL card are exempt from the RTI application fee.',
    ),
    QuizQuestion(
      id: 's12',
      category: 'Civic Services',
      difficulty: QuizDifficulty.medium,
      question:
          'Which official portal handles self-service Aadhaar downloads and address updates?',
      options: [
        'myaadhaar.uidai.gov.in',
        'passportindia.gov.in',
        'voters.eci.gov.in',
        'rtionline.gov.in',
      ],
      correctIndex: 0,
      explanation:
          'MyAadhaar (myaadhaar.uidai.gov.in) provides OTP-based Aadhaar self-service options.',
    ),
    QuizQuestion(
      id: 's13',
      category: 'Civic Services',
      difficulty: QuizDifficulty.medium,
      question: 'Which ECI form is used for shifting residence or correcting details in an existing Voter ID?',
      options: ['Form 6', 'Form 6A', 'Form 7', 'Form 8'],
      correctIndex: 3,
      explanation:
          'Form 8 handles shifting of residence, corrections, replacement EPIC, and PwD marking.',
    ),
    QuizQuestion(
      id: 's14',
      category: 'Civic Services',
      difficulty: QuizDifficulty.medium,
      question: 'Where can eligible first-time applicants generate a free paperless Instant e-PAN using Aadhaar?',
      options: [
        'incometax.gov.in',
        'pgportal.gov.in',
        'passportindia.gov.in',
        'rtionline.gov.in',
      ],
      correctIndex: 0,
      explanation:
          'The Income Tax e-Filing portal (incometax.gov.in) offers free Aadhaar-based Instant e-PAN.',
    ),
    QuizQuestion(
      id: 's15',
      category: 'Civic Services',
      difficulty: QuizDifficulty.medium,
      question: 'What is the official website for Central Government RTI online filing?',
      options: [
        'rtionline.gov.in',
        'rtiindia.org',
        'file-rti.com',
        'righttoinfo.net',
      ],
      correctIndex: 0,
      explanation:
          'Central ministries and departments accept online RTI requests exclusively at rtionline.gov.in.',
    ),
    QuizQuestion(
      id: 's16',
      category: 'Civic Services',
      difficulty: QuizDifficulty.medium,
      question: 'Which type of matter is excluded from being processed on CPGRAMS?',
      options: [
        'Pension delays',
        'Public utility complaints',
        'RTI and sub-judice court matters',
        'Service delivery delays',
      ],
      correctIndex: 2,
      explanation:
          'CPGRAMS explicitly excludes RTI applications, court/sub-judice cases, and religious matters.',
    ),
    QuizQuestion(
      id: 's17',
      category: 'Civic Services',
      difficulty: QuizDifficulty.medium,
      question: 'What does PSK stand for in India\'s passport application process?',
      options: [
        'Passport Service Key',
        'Passport Seva Kendra',
        'Public Safety Kiosk',
        'Passport Security Kit',
      ],
      correctIndex: 1,
      explanation:
          'Passport Seva Kendras (PSKs) and POPSKs handle document verification and biometrics.',
    ),
    QuizQuestion(
      id: 's18',
      category: 'Civic Services',
      difficulty: QuizDifficulty.medium,
      question: 'Which mobile app integrates access to multiple Indian government services including CPGRAMS?',
      options: ['UMANG', 'BHIM', 'FASTag', 'SWAYAM'],
      correctIndex: 0,
      explanation:
          'UMANG (Unified Mobile Application for New-age Governance) provides access to central and state e-governance services.',
    ),

    // Civic Services — Hard (9)
    QuizQuestion(
      id: 's19',
      category: 'Civic Services',
      difficulty: QuizDifficulty.hard,
      question:
          'Which ECI form is used specifically for objections or deletion of a name from the electoral roll?',
      options: ['Form 6', 'Form 6A', 'Form 7', 'Form 8'],
      correctIndex: 2,
      explanation:
          'Form 7 handles requests to object to or delete an existing entry from the electoral roll.',
    ),
    QuizQuestion(
      id: 's20',
      category: 'Civic Services',
      difficulty: QuizDifficulty.hard,
      question:
          'What is the RTI response deadline when the information sought concerns the life or liberty of a person?',
      options: ['24 hours', '48 hours', '7 days', '15 days'],
      correctIndex: 1,
      explanation:
          'Section 7(1) of the RTI Act mandates a response within 48 hours for life or liberty matters.',
    ),
    QuizQuestion(
      id: 's21',
      category: 'Civic Services',
      difficulty: QuizDifficulty.hard,
      question:
          'Which ministry manages the official Passport Seva portal (passportindia.gov.in)?',
      options: [
        'Ministry of Home Affairs',
        'Ministry of External Affairs',
        'Ministry of Civil Aviation',
        'Ministry of Law and Justice',
      ],
      correctIndex: 1,
      explanation:
          'The Ministry of External Affairs operates Passport Seva Kendras and the official portal.',
    ),
    QuizQuestion(
      id: 's22',
      category: 'Civic Services',
      difficulty: QuizDifficulty.hard,
      question: 'In which year was the Right to Information (RTI) Act enacted by Parliament?',
      options: ['2000', '2002', '2005', '2008'],
      correctIndex: 2,
      explanation:
          'The Right to Information Act was enacted in 2005 to promote transparency in public authorities.',
    ),
    QuizQuestion(
      id: 's23',
      category: 'Civic Services',
      difficulty: QuizDifficulty.hard,
      question: 'Which ECI form allows overseas (NRI) Indian citizens to register as electors?',
      options: ['Form 6', 'Form 6A', 'Form 7', 'Form 8'],
      correctIndex: 1,
      explanation:
          'Form 6A is specifically designated for overseas Indian citizens applying for electoral roll registration.',
    ),
    QuizQuestion(
      id: 's24',
      category: 'Civic Services',
      difficulty: QuizDifficulty.hard,
      question: 'Who is responsible for monitoring and resolving Central RTI applications at the first appellate stage?',
      options: [
        'Chief Justice of the High Court',
        'First Appellate Authority',
        'District Collector',
        'Solicitor General',
      ],
      correctIndex: 1,
      explanation:
          'An officer senior in rank to the PIO acts as the First Appellate Authority under Section 19(1) of the RTI Act.',
    ),
    QuizQuestion(
      id: 's25',
      category: 'Civic Services',
      difficulty: QuizDifficulty.hard,
      question: 'Which department oversees the CPGRAMS portal (pgportal.gov.in)?',
      options: [
        'Department of Personnel and Training',
        'DARPG (Administrative Reforms & Public Grievances)',
        'Department of Telecommunications',
        'Ministry of Information and Broadcasting',
      ],
      correctIndex: 1,
      explanation:
          'DARPG operates CPGRAMS in association with NIC to coordinate citizen grievance redressal.',
    ),
    QuizQuestion(
      id: 's26',
      category: 'Civic Services',
      difficulty: QuizDifficulty.hard,
      question: 'Within how many days should a citizen normally file a First Appeal under the RTI Act after receiving an unsatisfactory reply?',
      options: ['15 days', '30 days', '60 days', '90 days'],
      correctIndex: 1,
      explanation:
          'Section 19(1) specifies 30 days from receipt of the decision or expiry of the reply period.',
    ),
    QuizQuestion(
      id: 's27',
      category: 'Civic Services',
      difficulty: QuizDifficulty.hard,
      question: 'What is the purpose of locking biometrics on the MyAadhaar portal?',
      options: [
        'Disables OTP login permanently',
        'Prevents unauthorized biometric authentication',
        'Changes your Aadhaar number',
        'Cancels PAN-Aadhaar linking',
      ],
      correctIndex: 1,
      explanation:
          'Biometric locking secures your fingerprint and iris data from unauthorized authentication requests.',
    ),
  ];
}
