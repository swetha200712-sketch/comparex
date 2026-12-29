import '../models/scheme.dart';

/// Supported scheme categories for filtering in CompareX.
const List<String> kSchemeCategories = [
  'All',
  'Education',
  'Agriculture',
  'Women Welfare',
  'Employment',
  'Health',
  'Housing',
  'Financial Assistance',
];

/// Clearly labelled offline sample dataset of government schemes for CompareX.
/// Note: Always verify latest rules on official .gov.in portals.
const List<GovernmentScheme> kGovernmentSchemes = [
  GovernmentScheme(
    id: 'nsp',
    name: 'National Scholarship Portal (Sample)',
    shortName: 'NSP',
    category: 'Education',
    ministry: 'Ministry of Education',
    tagline: 'Single-window scholarship support for school and college students.',
    purpose:
        'Unifies central and state scholarships on one portal to help students '
        'from eligible households pay tuition fees and study expenses.',
    benefits: [
      'Annual scholarship grant between ₹10,000 and ₹75,000 (course dependent)',
      'Direct Benefit Transfer (DBT) into the student bank account',
      'One-Time Registration (OTR) for easy yearly renewal',
    ],
    eligibility:
        'Students enrolled in recognized schools or colleges meeting scheme-specific '
        'family income (typically up to ₹8 lakh/year) and academic merit rules.',
    benefitLabel: '₹10,000 – ₹75,000 / year',
    processingTime: '60–120 days',
    applicationMode: 'Online Portal',
    documents: [
      'Aadhaar Card & OTR',
      'Family Income Certificate',
      'Previous Year Marksheet',
      'Bonafide Student Certificate',
      'Student Bank Passbook',
    ],
    nextSteps: [
      'Generate One-Time Registration (OTR) on scholarships.gov.in.',
      'Fill academic, category, and income details.',
      'Upload required certificates before the closing deadline.',
      'Ask your institution nodal officer to verify the application.',
    ],
    officialUrl: 'https://scholarships.gov.in/',
    helpline: '0120-6619540',
  ),
  GovernmentScheme(
    id: 'pm-kisan',
    name: 'PM-KISAN Samman Nidhi (Sample)',
    shortName: 'PM-KISAN',
    category: 'Agriculture',
    ministry: 'Ministry of Agriculture & Farmers Welfare',
    tagline: 'Direct annual income support of ₹6,000 for landholding farmer families.',
    purpose:
        'Provides assured income support to landholding farmer families to help '
        'meet agricultural input costs and household needs.',
    benefits: [
      '₹6,000 per year paid in three equal installments of ₹2,000',
      'Direct Benefit Transfer into Aadhaar-seeded bank accounts',
      'Simple online e-KYC via OTP or CSC biometrics',
    ],
    eligibility:
        'Indian landholding farmer families. Institutional landholders, '
        'income-tax payers, and higher-pension government retirees are excluded.',
    benefitLabel: '₹6,000 / year',
    processingTime: '15–30 days',
    applicationMode: 'Online & CSC',
    documents: [
      'Aadhaar Card',
      'Land Ownership Record',
      'Bank Account Passbook (Aadhaar-seeded)',
      'Active Mobile Number',
    ],
    nextSteps: [
      'Verify name matches on Aadhaar and land record.',
      'Register on pmkisan.gov.in or at nearest CSC.',
      'Complete Aadhaar e-KYC and submit land details.',
      'Track installment status under Know Your Status.',
    ],
    officialUrl: 'https://pmkisan.gov.in/',
    helpline: '155261 / 011-24300606',
  ),
  GovernmentScheme(
    id: 'ssy',
    name: 'Sukanya Samriddhi Yojana (Sample)',
    shortName: 'SSY',
    category: 'Women Welfare',
    ministry: 'Ministry of Finance',
    tagline: 'High-interest, tax-free savings scheme for a girl child under 10.',
    purpose:
        'Encourages families to build a secure, government-backed long-term '
        'savings fund for a girl child’s higher education and future.',
    benefits: [
      'Attractive government-notified interest (~8.2% p.a., compounded yearly)',
      'Exempt-Exempt-Exempt (EEE) income tax benefits under Section 80C',
      'Partial withdrawal (up to 50%) allowed at age 18 for higher education',
    ],
    eligibility:
        'Parents or legal guardians of a resident Indian girl child below '
        '10 years of age (maximum two girls per family).',
    benefitLabel: '8.2% p.a. tax-free',
    processingTime: 'Same day – 3 days',
    applicationMode: 'Post Office & Authorized Banks',
    documents: [
      'Girl Child Birth Certificate',
      'Parent/Guardian Aadhaar & PAN',
      'Address Proof',
      'Passport-size Photographs',
    ],
    nextSteps: [
      'Gather birth certificate and guardian KYC documents.',
      'Visit nearest Post Office or authorized bank branch.',
      'Submit Form-1 with minimum ₹250 initial deposit.',
      'Contribute annually to maintain compounding returns.',
    ],
    officialUrl: 'https://www.nsiindia.gov.in/',
    helpline: '1800-266-6868',
  ),
  GovernmentScheme(
    id: 'pmegp',
    name: 'PM Employment Generation Programme (Sample)',
    shortName: 'PMEGP',
    category: 'Employment',
    ministry: 'Ministry of MSME',
    tagline: 'Subsidy-linked credit support to start new micro-enterprises and create jobs.',
    purpose:
        'Generates self-employment opportunities in rural and urban areas by '
        'helping individuals launch new micro-enterprises with margin money subsidy.',
    benefits: [
      '15% to 35% government subsidy on project cost (higher for special/rural categories)',
      'Loan support for both manufacturing and service micro-enterprises',
      'Entrepreneurship Development Programme (EDP) training included',
    ],
    eligibility:
        'Individuals aged 18+ starting a new micro-enterprise. Minimum 8th pass '
        'required for projects above ₹10 lakh (manufacturing) or ₹5 lakh (service).',
    benefitLabel: '15% – 35% subsidy',
    processingTime: '30–60 days',
    applicationMode: 'Online (KVIC Portal)',
    documents: [
      'Aadhaar & PAN Card',
      'Educational Qualification Certificate',
      'Project Report / Business Plan',
      'Special Category Certificate (if applicable)',
    ],
    nextSteps: [
      'Prepare a simple project report for your proposed unit.',
      'Apply online on kviconline.gov.in/pmegpeportal.',
      'Attend screening and complete EDP training after initial approval.',
      'Coordinate with the chosen bank branch for loan disbursement.',
    ],
    officialUrl: 'https://www.kviconline.gov.in/pmegpeportal/',
    helpline: '1800-3000-0034',
  ),
  GovernmentScheme(
    id: 'pm-jay',
    name: 'Ayushman Bharat PM-JAY (Sample)',
    shortName: 'PM-JAY',
    category: 'Health',
    ministry: 'National Health Authority (MoHFW)',
    tagline: 'Cashless health cover up to ₹5 lakh per family per year.',
    purpose:
        'Protects low-income and vulnerable families from catastrophic '
        'hospitalization expenses by providing cashless inpatient care.',
    benefits: [
      'Health insurance cover up to ₹5,00,000 per family per year',
      'Cashless and paperless treatment at empanelled public & private hospitals',
      'Covers pre-existing diseases from Day 1 with no family size cap',
    ],
    eligibility:
        'Families listed in SECC 2011 / state priority lists, as well as '
        'senior citizens aged 70+ under universal expansion rules.',
    benefitLabel: '₹5,00,000 / year cover',
    processingTime: '1–7 days',
    applicationMode: 'Online, App & Hospital Desk',
    documents: [
      'Aadhaar Card',
      'Ration Card / Family ID',
      'Active Mobile Number',
    ],
    nextSteps: [
      'Check family eligibility on beneficiary.nha.gov.in.',
      'Complete Aadhaar e-KYC at an Ayushman Mitra desk or online.',
      'Download your Ayushman e-card.',
      'Present the card at an empanelled hospital for cashless care.',
    ],
    officialUrl: 'https://pmjay.gov.in/',
    helpline: '14555',
  ),
  GovernmentScheme(
    id: 'pmay',
    name: 'Pradhan Mantri Awas Yojana (Sample)',
    shortName: 'PMAY',
    category: 'Housing',
    ministry: 'Ministry of Housing & Urban Affairs / Rural Dev.',
    tagline: 'Subsidy and financial assistance for a first pucca house.',
    purpose:
        'Helps eligible rural and urban families without a permanent pucca home '
        'build or buy affordable housing.',
    benefits: [
      'Rural grant of ₹1.2 lakh (plain areas) to ₹1.3 lakh (hilly areas)',
      'Urban interest subsidy up to ₹2.67 lakh for eligible first-time buyers',
      'Encourages women co-ownership for household security',
    ],
    eligibility:
        'Families who do not own a pucca house anywhere in India and fall '
        'within the applicable EWS, LIG, or MIG income slabs.',
    benefitLabel: '₹1.2L – ₹2.67L subsidy',
    processingTime: '45–90 days',
    applicationMode: 'Online, ULB & CSC',
    documents: [
      'Aadhaar Card',
      'Income Certificate',
      'Bank Account Passbook',
      'No Pucca House Affidavit',
    ],
    nextSteps: [
      'Choose Rural (PMAY-G) or Urban (PMAY-U) track.',
      'Prepare income proof and non-ownership affidavit.',
      'Apply online or through local Gram Panchayat / Municipality.',
      'Keep your assessment ID to track approval and subsidy release.',
    ],
    officialUrl: 'https://pmaymis.gov.in/',
    helpline: '1800-11-6446',
  ),
  GovernmentScheme(
    id: 'pmmy',
    name: 'PM Mudra Yojana (Sample)',
    shortName: 'Mudra Loan',
    category: 'Financial Assistance',
    ministry: 'Ministry of Finance',
    tagline: 'Collateral-free micro-enterprise loans up to ₹10 lakh.',
    purpose:
        'Expands formal credit access for small shopkeepers, artisans, vendors, '
        'and micro-entrepreneurs without demanding collateral.',
    benefits: [
      'Collateral-free business loans up to ₹10,00,000',
      'Three flexible tiers: Shishu (≤₹50k), Kishore (₹50k–₹5L), Tarun (₹5L–₹10L)',
      'Zero processing fee on Shishu category loans',
    ],
    eligibility:
        'Indian citizens aged 18–65 running non-corporate, non-farm small or '
        'micro enterprises with no existing loan default history.',
    benefitLabel: 'Up to ₹10,00,000 loan',
    processingTime: '7–21 days',
    applicationMode: 'Banks, NBFCs & Udyamimitra',
    documents: [
      'Aadhaar & PAN Card',
      'Business Address Proof',
      'Last 6 Months Bank Statement',
      'Business Plan Summary',
    ],
    nextSteps: [
      'Register your small business on udyamregistration.gov.in.',
      'Pick Shishu, Kishore, or Tarun tier based on funding need.',
      'Apply via udyamimitra.in or visit your bank branch.',
      'Submit bank statements and equipment quotations for review.',
    ],
    officialUrl: 'https://www.mudra.org.in/',
    helpline: '1800-180-1111',
  ),
  GovernmentScheme(
    id: 'apy',
    name: 'Atal Pension Yojana (Sample)',
    shortName: 'APY',
    category: 'Financial Assistance',
    ministry: 'PFRDA (Ministry of Finance)',
    tagline: 'Guaranteed monthly pension of ₹1,000 to ₹5,000 after age 60.',
    purpose:
        'Provides reliable old-age income security for unorganized sector '
        'workers through small, regular monthly contributions.',
    benefits: [
      'Guaranteed lifelong monthly pension of ₹1,000 to ₹5,000 after age 60',
      'Same pension continues to the spouse after the subscriber’s lifetime',
      'Accumulated corpus returned to nominee',
    ],
    eligibility:
        'Indian citizens aged 18–40 with a savings bank account who are not '
        'income-tax payers.',
    benefitLabel: '₹5,000 / mo pension',
    processingTime: '1–3 days',
    applicationMode: 'Bank Branch & NetBanking',
    documents: [
      'Aadhaar Card',
      'Savings Bank Account',
      'Nominee Details',
    ],
    nextSteps: [
      'Choose target monthly pension (₹1,000 to ₹5,000).',
      'Submit APY consent form through your bank app or branch.',
      'Set up auto-debit mandate and provide nominee details.',
      'Download e-PRAN card to track contributions.',
    ],
    officialUrl: 'https://www.npscra.nsdl.co.in/scheme-details.php',
    helpline: '1800-110-069',
  ),
];
