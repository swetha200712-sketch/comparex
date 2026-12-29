// CompareX — Curated Indian Government Schemes & Services Dataset
// Offline-first structured reference data for side-by-side comparison,
// eligibility checks, benefit estimation, document checklists, and next steps.

window.COMPAREX_SCHEMES = [
  {
    id: "pm-kisan",
    name: "PM-KISAN Samman Nidhi",
    shortName: "PM-KISAN",
    category: "Agriculture",
    ministry: "Ministry of Agriculture & Farmers Welfare",
    level: "Central Scheme",
    tagline: "Direct annual income support of ₹6,000 for landholding farmer families.",
    description:
      "Provides assured income support to all eligible landholding farmer families in three equal four-monthly installments of ₹2,000 directly into Aadhaar-seeded bank accounts.",
    officialUrl: "https://pmkisan.gov.in/",
    helpline: "155261 / 011-24300606",
    benefitType: "Direct Cash Transfer",
    maxBenefitLabel: "₹6,000 / year",
    applicationMode: "Online & CSC",
    processingTime: "15–30 days",
    fee: "Free (CSC may charge nominal service fee)",
    eligibility: {
      minAge: 18,
      maxAge: 100,
      maxIncome: null, // Landholding criteria applies; income-tax payers excluded
      gender: "Any",
      occupations: ["Farmer"],
      locations: ["Rural", "Urban"],
      summary: "Indian landholding farmer families. Institutional landholders and income-tax payers are excluded."
    },
    documents: [
      "Aadhaar Card",
      "Land Ownership Record (Khatauni / Patta)",
      "Bank Account Passbook (Aadhaar-seeded)",
      "Active Mobile Number"
    ],
    highlights: [
      "Direct Benefit Transfer (DBT) with no intermediaries",
      "Simple online e-KYC via OTP or CSC biometrics",
      "Guaranteed ₹2,000 every 4 months"
    ],
    limitations: [
      "Landless agricultural laborers are not eligible",
      "Income-tax payers and government pensioners (>₹10,000/mo) excluded"
    ],
    nextSteps: [
      "Verify that your name matches on both Aadhaar Card and land record.",
      "Visit pmkisan.gov.in and select 'New Farmer Registration' (or visit nearest CSC).",
      "Complete Aadhaar e-KYC and upload landholding details.",
      "Track approval and installment status under 'Know Your Status'."
    ],
    calculateBenefit: (profile) => {
      const years = Math.max(1, Math.min(10, Number(profile.horizonYears) || 5));
      const annual = 6000;
      const total = annual * years;
      return {
        primaryValue: `₹${annual.toLocaleString("en-IN")} / yr`,
        secondaryValue: `₹${total.toLocaleString("en-IN")} over ${years} yr${years > 1 ? "s" : ""}`,
        numericAnnual: annual,
        formula: "3 installments × ₹2,000/year"
      };
    }
  },
  {
    id: "pm-jay",
    name: "Ayushman Bharat PM-JAY",
    shortName: "PM-JAY",
    category: "Health",
    ministry: "National Health Authority (MoHFW)",
    level: "Central Scheme",
    tagline: "Cashless health cover up to ₹5 lakh per family per year for hospitalization.",
    description:
      "World's largest government-funded health assurance scheme covering secondary and tertiary hospitalization across empanelled public and private hospitals with no cap on family size.",
    officialUrl: "https://pmjay.gov.in/",
    helpline: "14555",
    benefitType: "Health Insurance Cover",
    maxBenefitLabel: "₹5,00,000 / year",
    applicationMode: "Online, App & Empanelled Hospital",
    processingTime: "1–7 days (e-KYC verification)",
    fee: "Free",
    eligibility: {
      minAge: 0,
      maxAge: 100,
      maxIncome: 250000,
      gender: "Any",
      occupations: ["Any"],
      locations: ["Rural", "Urban"],
      summary: "Low-income and vulnerable families listed in SECC 2011 / state priority lists, plus all senior citizens aged 70+."
    },
    documents: [
      "Aadhaar Card",
      "Ration Card / Family ID",
      "Active Mobile Number",
      "PM-JAY Eligibility Letter (if received)"
    ],
    highlights: [
      "Cashless & paperless care at empanelled hospitals nationwide",
      "Covers pre-existing diseases from Day 1",
      "No restriction on family size or age (70+ seniors covered universally)"
    ],
    limitations: [
      "Covers inpatient hospitalization only (not routine OPD consultations)",
      "Must verify family presence in SECC / state beneficiary list"
    ],
    nextSteps: [
      "Check eligibility on beneficiary.nha.gov.in using mobile number or Ration Card.",
      "Complete Aadhaar e-KYC online or at an Ayushman Mitra desk in a hospital/CSC.",
      "Download your Ayushman Card (PM-JAY e-card).",
      "Carry the card to any empanelled hospital to avail cashless treatment."
    ],
    calculateBenefit: (profile) => {
      const annual = 500000;
      const members = Math.max(1, Number(profile.familySize) || 4);
      return {
        primaryValue: "₹5,00,000 / yr cover",
        secondaryValue: `~₹${Math.round(annual / members).toLocaleString("en-IN")} cover per member (${members})`,
        numericAnnual: 25000, // Equivalent annual insurance value estimate for fair comparison
        formula: "Family floater cover ₹5,00,000/yr (no family size cap)"
      };
    }
  },
  {
    id: "pmay",
    name: "Pradhan Mantri Awas Yojana (PMAY)",
    shortName: "PMAY",
    category: "Housing",
    ministry: "Ministry of Housing & Urban Affairs / Rural Dev.",
    level: "Central Scheme",
    tagline: "Subsidy and financial assistance to build or buy a first pucca house.",
    description:
      "Helps eligible rural and urban families without a pucca home construct or purchase affordable housing through direct grants (PMAY-G) or interest subsidies (PMAY-U).",
    officialUrl: "https://pmaymis.gov.in/",
    helpline: "1800-11-6446 (G) / 011-23063285 (U)",
    benefitType: "Subsidy / Capital Grant",
    maxBenefitLabel: "₹1.2L – ₹2.67L subsidy",
    applicationMode: "Online, ULB & CSC",
    processingTime: "45–90 days",
    fee: "Free (via portal) / ₹25 at CSC",
    eligibility: {
      minAge: 18,
      maxAge: 70,
      maxIncome: 1800000,
      gender: "Any",
      occupations: ["Any"],
      locations: ["Rural", "Urban"],
      summary: "Families who do not own a pucca house anywhere in India. Income slabs define EWS, LIG, and MIG benefits."
    },
    documents: [
      "Aadhaar Card",
      "Income Certificate / Salary Slips",
      "Bank Account Passbook",
      "Affidavit stating no pucca house ownership",
      "Land Document (for construction)"
    ],
    highlights: [
      "Significant reduction in home loan or construction cost",
      "Mandatory female co-ownership strengthens household security",
      "Separate tailored tracks for Rural (PMAY-G) and Urban (PMAY-U)"
    ],
    limitations: [
      "First-time homebuyers only; existing pucca house owners excluded",
      "Approval depends on verification queues and fund allocation cycles"
    ],
    nextSteps: [
      "Check which track applies: Rural (pmayg.nic.in) or Urban (pmaymis.gov.in).",
      "Prepare income proof and pucca-house non-ownership affidavit.",
      "Submit application online or through your local Gram Panchayat / Municipality.",
      "Keep the assessment ID to track verification and subsidy release."
    ],
    calculateBenefit: (profile) => {
      const income = Number(profile.income) || 300000;
      const loc = profile.location || "Urban";
      let grant = 120000;
      let slab = "PMAY-G Rural Grant";
      if (loc === "Urban") {
        if (income <= 300000) {
          grant = 267000;
          slab = "EWS (up to ₹3L income)";
        } else if (income <= 600000) {
          grant = 267000;
          slab = "LIG (₹3L–₹6L income)";
        } else if (income <= 1200000) {
          grant = 235000;
          slab = "MIG-I (₹6L–₹12L income)";
        } else if (income <= 1800000) {
          grant = 230000;
          slab = "MIG-II (₹12L–₹18L income)";
        } else {
          grant = 0;
          slab = "Above income limit";
        }
      } else {
        grant = income <= 300000 ? 120000 : 120000;
        slab = "PMAY-G Plain Area Grant (₹1.3L hilly)";
      }
      return {
        primaryValue: grant > 0 ? `₹${grant.toLocaleString("en-IN")} subsidy` : "Not eligible",
        secondaryValue: slab,
        numericAnnual: Math.round(grant / 5),
        formula: "One-time capital grant / interest subsidy estimate"
      };
    }
  },
  {
    id: "ssy",
    name: "Sukanya Samriddhi Yojana (SSY)",
    shortName: "SSY",
    category: "Education & Savings",
    ministry: "Ministry of Finance (Dept. of Economic Affairs)",
    level: "Central Scheme",
    tagline: "High-interest, tax-free savings scheme for a girl child's education & future.",
    description:
      "Government-backed small savings deposit scheme offering one of the highest assured interest rates (~8.2% p.a. compounded annually) with EEE tax benefits for parents of girls under age 10.",
    officialUrl: "https://www.nsiindia.gov.in/",
    helpline: "1800-266-6868 (India Post)",
    benefitType: "Long-Term Savings (8.2% p.a.)",
    maxBenefitLabel: "8.2% tax-free interest",
    applicationMode: "Post Office & Authorized Banks",
    processingTime: "Same day – 3 days",
    fee: "Minimum ₹250 initial deposit",
    eligibility: {
      minAge: 0,
      maxAge: 10,
      maxIncome: null,
      gender: "Female",
      occupations: ["Any"],
      locations: ["Rural", "Urban"],
      summary: "Parents or legal guardians of a resident Indian girl child below 10 years of age (max 2 girls per family)."
    },
    documents: [
      "Girl Child's Birth Certificate",
      "Parent/Guardian Aadhaar & PAN Card",
      "Address Proof",
      "Passport-size Photographs"
    ],
    highlights: [
      "Sovereign-backed capital safety with attractive compounding interest",
      "Exempt-Exempt-Exempt (EEE) tax status under Section 80C",
      "50% partial withdrawal permitted at age 18 for higher education"
    ],
    limitations: [
      "Strict lock-in: matures 21 years from opening or upon marriage after 18",
      "Girl child must be below 10 years at the time of account opening"
    ],
    nextSteps: [
      "Gather the girl child's birth certificate and guardian KYC documents.",
      "Visit your nearest Post Office or authorized bank branch (SBI, HDFC, ICICI, etc.).",
      "Fill Form-1 and deposit at least ₹250 (up to ₹1,50,000 per financial year).",
      "Set up annual standing instructions to maintain compounding benefits."
    ],
    calculateBenefit: (profile) => {
      const annualDeposit = Math.max(250, Math.min(150000, Number(profile.monthlySavings || 2000) * 12));
      const rate = 0.082;
      let balance = 0;
      // 15 years deposit, 21 years maturity
      for (let yr = 1; yr <= 21; yr++) {
        if (yr <= 15) balance += annualDeposit;
        balance *= 1 + rate;
      }
      const invested = annualDeposit * 15;
      const gain = Math.round(balance - invested);
      return {
        primaryValue: `₹${Math.round(balance).toLocaleString("en-IN")} maturity`,
        secondaryValue: `₹${gain.toLocaleString("en-IN")} interest on ₹${invested.toLocaleString("en-IN")}`,
        numericAnnual: Math.round(gain / 21),
        formula: `₹${annualDeposit.toLocaleString("en-IN")}/yr for 15 yrs @ 8.2% p.a., matures at 21 yrs`
      };
    }
  },
  {
    id: "pmmy",
    name: "PM Mudra Yojana (PMMY)",
    shortName: "Mudra Loan",
    category: "Business & Credit",
    ministry: "Ministry of Finance (Dept. of Financial Services)",
    level: "Central Scheme",
    tagline: "Collateral-free business loans up to ₹10 lakh for micro enterprises.",
    description:
      "Supports small shopkeepers, artisans, street vendors, and micro-entrepreneurs with collateral-free working capital and term loans across Shishu (≤₹50k), Kishore (₹50k–₹5L), and Tarun (₹5L–₹10L) tiers.",
    officialUrl: "https://www.mudra.org.in/",
    helpline: "1800-180-1111 / 1800-11-0001",
    benefitType: "Collateral-Free Loan",
    maxBenefitLabel: "Up to ₹10,00,000",
    applicationMode: "Banks, NBFCs, MFIs & Udyamimitra",
    processingTime: "7–21 days",
    fee: "Zero processing fee for Shishu loans",
    eligibility: {
      minAge: 18,
      maxAge: 65,
      maxIncome: null,
      gender: "Any",
      occupations: ["Business / Self-Employed", "Any"],
      locations: ["Rural", "Urban"],
      summary: "Non-corporate, non-farm small/micro enterprises with a viable business plan and no loan defaults."
    },
    documents: [
      "Aadhaar Card & PAN Card",
      "Business Address Proof / Registration (Udyam)",
      "Last 6 Months Bank Statement",
      "Quotation for Machinery / Equipment (if applicable)",
      "Business Plan Summary"
    ],
    highlights: [
      "No collateral or third-party guarantor required",
      "Three flexible funding tiers matching business stage",
      "Special interest concessions often available for women entrepreneurs"
    ],
    limitations: [
      "It is a repayable loan, not a free grant",
      "Interest rates vary by lender (typically 8.5%–12.5% p.a.)"
    ],
    nextSteps: [
      "Register your business free on udyamregistration.gov.in if not yet registered.",
      "Estimate the exact funding amount to choose Shishu, Kishore, or Tarun tier.",
      "Apply online via udyamimitra.in or visit your primary bank branch.",
      "Keep quotations and 6-month bank statements ready for lender appraisal."
    ],
    calculateBenefit: (profile) => {
      const requested = Math.max(50000, Math.min(1000000, Number(profile.loanNeed) || 200000));
      const tier = requested <= 50000 ? "Shishu" : requested <= 500000 ? "Kishore" : "Tarun";
      const rate = 0.095 / 12;
      const months = 60;
      const emi = Math.round((requested * rate * Math.pow(1 + rate, months)) / (Math.pow(1 + rate, months) - 1));
      return {
        primaryValue: `₹${requested.toLocaleString("en-IN")} (${tier})`,
        secondaryValue: `Est. EMI ₹${emi.toLocaleString("en-IN")}/mo (5 yrs @ 9.5%)`,
        numericAnnual: Math.round(requested * 0.12), // Rough business value proxy
        formula: "Estimated reducing-balance EMI over 60 months @ 9.5% p.a."
      };
    }
  },
  {
    id: "apy",
    name: "Atal Pension Yojana (APY)",
    shortName: "APY",
    category: "Pension & Savings",
    ministry: "PFRDA (Ministry of Finance)",
    level: "Central Scheme",
    tagline: "Guaranteed monthly pension of ₹1,000 to ₹5,000 after age 60.",
    description:
      "A government-guaranteed social security pension scheme focused on unorganized sector workers. Contribute a modest fixed amount monthly until age 60 to lock in a lifelong monthly pension.",
    officialUrl: "https://www.npscra.nsdl.co.in/scheme-details.php",
    helpline: "1800-110-069",
    benefitType: "Guaranteed Pension",
    maxBenefitLabel: "₹5,000 / month lifelong",
    applicationMode: "Bank Branch, NetBanking & Post Office",
    processingTime: "1–3 days",
    fee: "Free enrolment",
    eligibility: {
      minAge: 18,
      maxAge: 40,
      maxIncome: null,
      gender: "Any",
      occupations: ["Any"],
      locations: ["Rural", "Urban"],
      summary: "Indian citizens aged 18–40 with a savings bank account who are not income-tax payers (effective Oct 2022)."
    },
    documents: [
      "Aadhaar Card",
      "Savings Bank / Post Office Account",
      "Active Mobile Number",
      "Nominee Details (Spouse / Family)"
    ],
    highlights: [
      "Guaranteed minimum pension backed by Government of India",
      "Spouse receives the same pension after subscriber's lifetime",
      "Accumulated corpus (up to ₹8.5L) returned to nominee"
    ],
    limitations: [
      "Strict entry age cap of 40 years",
      "Income-tax payers cannot join new APY accounts"
    ],
    nextSteps: [
      "Decide your target monthly pension: ₹1,000, ₹2,000, ₹3,000, ₹4,000, or ₹5,000.",
      "Log in to your bank's mobile/net banking app or visit the branch.",
      "Submit APY consent form with auto-debit mandate and nominee details.",
      "Download your e-PRAN card to monitor contributions."
    ],
    calculateBenefit: (profile) => {
      const age = Math.max(18, Math.min(40, Number(profile.age) || 28));
      const yearsTo60 = Math.max(20, 60 - age);
      // Approximate monthly contribution for ₹5,000/mo pension by entry age
      const approxMonthly =
        age <= 20 ? 248 : age <= 25 ? 376 : age <= 30 ? 577 : age <= 35 ? 902 : 1454;
      const annualPension = 60000;
      return {
        primaryValue: "₹5,000 / mo at 60",
        secondaryValue: `Est. ~₹${approxMonthly}/mo for ${yearsTo60} yrs`,
        numericAnnual: annualPension,
        formula: "Guaranteed ₹60,000/yr lifelong pension (₹8.5L corpus to nominee)"
      };
    }
  },
  {
    id: "pmuy",
    name: "PM Ujjwala Yojana (PMUY 2.0)",
    shortName: "Ujjwala 2.0",
    category: "Energy & Welfare",
    ministry: "Ministry of Petroleum & Natural Gas",
    level: "Central Scheme",
    tagline: "Deposit-free LPG gas connection plus subsidized refills for women.",
    description:
      "Provides clean cooking fuel to women from low-income households with a deposit-free LPG connection, first refill, and stove support, alongside targeted refill subsidies.",
    officialUrl: "https://www.pmuy.gov.in/",
    helpline: "1800-266-6696",
    benefitType: "In-Kind Grant + Subsidy",
    maxBenefitLabel: "₹1,600 setup + ₹300/cylinder",
    applicationMode: "Online & LPG Distributor",
    processingTime: "7–15 days",
    fee: "Free connection",
    eligibility: {
      minAge: 18,
      maxAge: 100,
      maxIncome: 200000,
      gender: "Female",
      occupations: ["Any"],
      locations: ["Rural", "Urban"],
      summary: "Adult woman from a poor household (SC/ST, PMAY, AAY, SECC) without an existing LPG connection in the family."
    },
    documents: [
      "Aadhaar Card (Applicant & Adult Family Members)",
      "Ration Card / Family Composition Self-Declaration",
      "Bank Account Passbook",
      "Address Proof"
    ],
    highlights: [
      "Free first LPG refill and hotplate/stove under Ujjwala 2.0",
      "Targeted ₹300/cylinder subsidy (up to 12 refills/year)",
      "Reduces indoor smoke and health risks significantly"
    ],
    limitations: [
      "Applicant must be an adult woman with no existing LPG connection at address",
      "Ongoing refill costs after subsidy must be borne by the household"
    ],
    nextSteps: [
      "Confirm no other family member at your address holds an active LPG connection.",
      "Apply on pmuy.gov.in choosing Indane, Bharatgas, or HP Gas distributor.",
      "Submit KYC and family declaration form to the chosen distributor.",
      "Receive connection approval and schedule installation."
    ],
    calculateBenefit: (profile) => {
      const setupValue = 1600;
      const annualSubsidy = 300 * 12;
      return {
        primaryValue: "₹3,600 / yr refill subsidy",
        secondaryValue: `Plus ₹${setupValue.toLocaleString("en-IN")} deposit-free setup`,
        numericAnnual: annualSubsidy,
        formula: "12 subsidized refills × ₹300/yr (+ one-time ₹1,600 connection)"
      };
    }
  },
  {
    id: "nsp",
    name: "National Scholarship Portal (NSP)",
    shortName: "NSP Scholarships",
    category: "Education & Savings",
    ministry: "Ministry of Electronics & IT / Education",
    level: "Central & State Portal",
    tagline: "Single-window portal for pre-matric, post-matric & merit scholarships.",
    description:
      "Unifies dozens of central and state government scholarships for school, diploma, undergraduate, and postgraduate students to help cover tuition fees and maintenance allowances.",
    officialUrl: "https://scholarships.gov.in/",
    helpline: "0120-6619540",
    benefitType: "Education Grant / Fee Waiver",
    maxBenefitLabel: "₹10,000 – ₹75,000 / yr",
    applicationMode: "Online Portal",
    processingTime: "60–120 days",
    fee: "Free",
    eligibility: {
      minAge: 10,
      maxAge: 35,
      maxIncome: 800000,
      gender: "Any",
      occupations: ["Student"],
      locations: ["Rural", "Urban"],
      summary: "Students enrolled in recognized schools/colleges meeting scheme-specific income and academic merit criteria."
    },
    documents: [
      "Aadhaar Card & OTR (One-Time Registration)",
      "Family Income Certificate",
      "Previous Year Marksheet",
      "Bonafide Student Certificate / Fee Receipt",
      "Student Bank Passbook"
    ],
    highlights: [
      "One-Time Registration (OTR) streamlines renewals every year",
      "Direct DBT transfer to student's Aadhaar-linked bank account",
      "Covers tuition, books, and hostel allowances depending on scheme"
    ],
    limitations: [
      "Strict annual application windows (typically Aug–Nov)",
      "Requires timely verification by your school/college nodal officer"
    ],
    nextSteps: [
      "Generate your OTR number on scholarships.gov.in using face authentication.",
      "Fill your academic, category, and income details accurately.",
      "Upload required certificates and submit before the closing deadline.",
      "Notify your institution's scholarship nodal officer to verify your application."
    ],
    calculateBenefit: (profile) => {
      const income = Number(profile.income) || 250000;
      const annual = income <= 250000 ? 35000 : income <= 600000 ? 20000 : 12000;
      return {
        primaryValue: `~₹${annual.toLocaleString("en-IN")} / yr est.`,
        secondaryValue: "Varies by course, category & merit",
        numericAnnual: annual,
        formula: "Typical annual tuition + maintenance grant range by income slab"
      };
    }
  }
];

window.COMPAREX_CATEGORIES = [
  "All",
  "Agriculture",
  "Health",
  "Housing",
  "Education & Savings",
  "Business & Credit",
  "Pension & Savings",
  "Energy & Welfare"
];
