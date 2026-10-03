import json
import io
import os

pests = {
    "InternodeBorer": {
        "en": {
            "name": "Internode Borer",
            "occur": "Usually occurs during the active growth phase, especially from the 4th month.",
            "treatment": "Release Trichogramma chilonis egg parasitoids. Use Chlorantraniliprole 18.5 SC.",
            "avoid": "Detrash the crop early to avoid creating a sheltered micro-environment."
        },
        "hi": {
            "name": "इंटर्नोड बोरर (Internode Borer)",
            "occur": "आमतौर पर सक्रिय विकास चरण के दौरान होता है, विशेष रूप से चौथे महीने से।",
            "treatment": "ट्राइकोग्रामा चिलोनिस परजीवी छोड़ें। क्लोरेंट्रानिलिप्रोल 18.5 SC का प्रयोग करें।",
            "avoid": "कीटों के छिपने से बचने के लिए फसल की सूखी पत्तियों को जल्द हटा दें (डिट्रैशिंग)।"
        },
        "mr": {
            "name": "कांडी कीड (Internode Borer)",
            "occur": "सामान्यतः वाढीच्या अवस्थेत, विशेषतः चौथ्या महिन्यापासून प्रादुर्भाव होतो.",
            "treatment": "ट्रायकोग्रामा चिलोनिस परोपजीवी मित्र कीटक सोडा. क्लोरँट्रानिलिप्रोल 18.5 SC वापरा.",
            "avoid": "कीटकांना लपण्यासाठी जागा मिळू नये म्हणून वाळलेली पाने वेळोवेळी काढा."
        }
    },
    "MealyBug": {
        "en": {
            "name": "Mealy Bug",
            "occur": "Found during dry spells with minimal rainfall. Clusters underneath leaf sheaths.",
            "treatment": "Foliar spray of Thiamethoxam 25 WG or Imidacloprid.",
            "avoid": "Maintain optimal irrigation to prevent plant stress. Detrash dried lower leaves."
        },
        "hi": {
            "name": "मीली बग (Mealy Bug)",
            "occur": "कम बारिश और सूखे के दौरान। पत्तियों के आवरण के नीचे जमा होते हैं।",
            "treatment": "थियामेथोक्साम 25 WG या इमिडाक्लोप्रिड का पर्णीय छिड़काव करें।",
            "avoid": "पौधों के तनाव को रोकने के लिए उचित सिंचाई बनाए रखें। निचली सूखी पत्तियों को हटा दें।"
        },
        "mr": {
            "name": "पिठ्या ढेकूण (Mealy Bug)",
            "occur": "कमी पाऊस आणि कोरड्या हंगामात आढळतो. पानांच्या आच्छादनाखाली जमा होतो.",
            "treatment": "थायामेथोक्साम 25 WG किंवा इमिडाक्लोप्रिड ची फवारणी करा.",
            "avoid": "पिकावरील ताण टाळण्यासाठी योग्य सिंचन करा. खालची वाळलेली पाने काढा."
        }
    },
    "Pyrilla": {
        "en": {
            "name": "Pyrilla",
            "occur": "Thrives during high humidity, causing yellowing and sticky honeydew on leaves.",
            "treatment": "Spray Monocrotophos or Chlorpyrifos if infestation crosses economic threshold.",
            "avoid": "Promote natural enemies like Epiricania. Avoid water stagnation."
        },
        "hi": {
            "name": "पाइरिला (Pyrilla)",
            "occur": "उच्च आर्द्रता के कारण यह तेजी से फैलता है, जिससे पत्तियां पीली हो जाती हैं।",
            "treatment": "मोनोक्रोटोफॉस या क्लोरपाइरीफॉस का छिड़काव करें (यदि संक्रमण अधिक हो)।",
            "avoid": "प्राकृतिक शत्रुओं को बढ़ावा दें। खेतों में पानी का ठहराव रोकें।"
        },
        "mr": {
            "name": "पायरीला (Pyrilla)",
            "occur": "उच्च आर्द्रतेमुळे वेगाने वाढतो, पाने पिवळी पडतात आणि चिकट द्रव स्रवतो.",
            "treatment": "प्रादुर्भाव जास्त असल्यास मोनोक्रोटोफॉस किंवा क्लोरपायरीफॉस फवारा.",
            "avoid": "नैसर्गिक शत्रू कीटकांचे संरक्षण करा. जमिनीत पाणी साचू देऊ नका."
        }
    },
    "RootBorer": {
        "en": {
            "name": "Root Borer",
            "occur": "Prevalent in young cane tillers; causes 'dead heart' which cannot be easily pulled.",
            "treatment": "Soil application of Fipronil 0.3 GR or Chlorpyrifos 20 EC at the base.",
            "avoid": "Deep ploughing to expose pupae to sunlight. Crop rotation disrupts lifecycle."
        },
        "hi": {
            "name": "रूट बोरर (Root Borer)",
            "occur": "युवा गन्ने में अधिक होता है; इससे 'डेड हार्ट' होता है जो आसानी से नहीं खिंचता।",
            "treatment": "जड़ के पास फिप्रोनिल 0.3 GR या क्लोरपाइरीफॉस 20 EC का प्रयोग करें।",
            "avoid": "धूप में प्यूपा को नष्ट करने के लिए गहरी जुताई करें। फसल चक्र अपनाएं।"
        },
        "mr": {
            "name": "खोडकीड / मुळे पोखरणारी अळी",
            "occur": "लहान उसात आढळते; 'डेड हार्ट' (मध्यवर्ती कोंब वाळणे) होते जे सहज ओढता येत नाही.",
            "treatment": "मुळाशी फिप्रोनिल 0.3 GR किंवा क्लोरपायरीफॉस 20 EC द्या.",
            "avoid": "कोष सूर्यप्रकाशात नष्ट होण्यासाठी खोल नांगरणी करा. पीक पालट करा."
        }
    },
    "StemBorer": {
        "en": {
            "name": "Early Shoot / Stem Borer",
            "occur": "Highly active during early vegetative stage. Dead hearts pull out easily.",
            "treatment": "Apply Fipronil 0.3 GR to soil or spray Spinosad when dead hearts are visible.",
            "avoid": "Use resistant varieties and practice trash mulching to conserve moisture."
        },
        "hi": {
            "name": "तना छेदक (Stem Borer)",
            "occur": "प्रारंभिक वनस्पति चरण के दौरान सक्रिय। डेड हार्ट आसानी से खिंच जाते हैं।",
            "treatment": "मिट्टी में फिप्रोनिल 0.3 GR डालें या स्पिनोसैड का छिड़काव करें।",
            "avoid": "प्रतिरोधी किस्मों का उपयोग करें और नमी बचाने के लिए मल्चिंग करें।"
        },
        "mr": {
            "name": "खोडसड / खोडकीड (Stem Borer)",
            "occur": "सुरुवातीच्या वाढीच्या अवस्थेत जास्त सक्रिय. मध्यवर्ती वाळलेला कोंब सहज निघतो.",
            "treatment": "जमिनीत फिप्रोनिल 0.3 GR मिसळा किंवा स्पिनोसॅड फवारा.",
            "avoid": "रोगप्रतिकारक वाणांचा वापर करा आणि ओलावा टिकवण्यासाठी आच्छादन (मलचिंग) करा."
        }
    },
    "Termites": {
        "en": {
            "name": "Termites",
            "occur": "Common in dry sandy soils, attacking setts just after planting due to stress.",
            "treatment": "Apply Chlorpyrifos 20 EC or Fipronil granules at the base and irrigate.",
            "avoid": "Ensure adequate soil moisture. Remove undecayed organic matter before planting."
        },
        "hi": {
            "name": "दीमक (Termites)",
            "occur": "सूखी रेतीली मिट्टी में आम, पानी की कमी से बुवाई के तुरंत बाद गन्ने को नुकसान पहुंचाते हैं।",
            "treatment": "आधार पर क्लोरपाइरीफॉस 20 EC या फिप्रोनिल दाने डालें और सिंचाई करें।",
            "avoid": "उचित नमी बनाए रखें। रोपण से पहले सड़े हुए जैविक पदार्थों को हटा दें।"
        },
        "mr": {
            "name": "वाळवी (Termites)",
            "occur": "कोरड्या वालुकामय जमिनीत आढळते, लागवडीनंतर लगेचच उसाच्या टिपरीवर हल्ला करते.",
            "treatment": "तळाशी क्लोरपायरीफॉस 20 EC किंवा फिप्रोनिल दाणेदार वापरा आणि पाणी द्या.",
            "avoid": "जमिनीत पुरेसा ओलावा ठेवा. लागवडीपूर्वी न कुजलेले सेंद्रिय पदार्थ काढून टाका."
        }
    },
    "TopBorer": {
        "en": {
            "name": "Top Borer",
            "occur": "Dominant during rainy seasons. Creates 'bunchy top' with shot-holes in leaves.",
            "treatment": "Destroy egg masses. Soil application of Chlorantraniliprole 0.4 GR early on.",
            "avoid": "Install light traps for adults. Avoid planting near infested fields."
        },
        "hi": {
            "name": "टॉप बोरर (Top Borer)",
            "occur": "बरसात के मौसम में प्रमुख। पत्तियों में छेद के साथ 'बंची टॉप' (गुच्छेदार सिरा) बनाता है।",
            "treatment": "अंडे नष्ट करें। क्लोरेंट्रानिलिप्रोल 0.4 GR का मिट्टी में प्रयोग करें।",
            "avoid": "वयस्को के लिए लाइट ट्रैप लगाएं। संक्रमित खेतों के पास बुवाई से बचें।"
        },
        "mr": {
            "name": "शेंडा पोखरणारी अळी (Top Borer)",
            "occur": "पावसाळ्यात जास्त आढळते. पानांवर छिद्रे पडून शेंड्याला 'गुच्छ' तयार होतो.",
            "treatment": "अंडी गोळा करून नष्ट करा. क्लोरँट्रानिलिप्रोल 0.4 GR जमिनीत मिसळा.",
            "avoid": "प्रौढ कीटकांसाठी प्रकाश सापळे लावा. प्रादुर्भावग्रस्त शेताजवळ लागवड टाळा."
        }
    },
    "WhiteGrub": {
        "en": {
            "name": "White Grub",
            "occur": "Grubs feed on roots during monsoon. Infested canes yellow and completely dry up.",
            "treatment": "Deep drenching with Fipronil + Imidacloprid WG in the root zone.",
            "avoid": "Deep plough fields after harvesting. Avoid undecomposed farmyard manure."
        },
        "hi": {
            "name": "सफ़ेद गिंडार (White Grub)",
            "occur": "मानसून के दौरान जड़ें खाते हैं। प्रभावित गन्ना पीला होकर सूख जाता है।",
            "treatment": "जड़ क्षेत्र में फिप्रोनिल + इमिडाक्लोप्रिड WG का गहरा ड्रेंचिंग करें।",
            "avoid": "कटाई के बाद गहरी जुताई करें। बिना सड़े गोबर खाद से बचें।"
        },
        "mr": {
            "name": "हुमणी अळी (White Grub)",
            "occur": "पावसाळ्यातील मुळे खातात. बाधित ऊस पिवळा पडून पूर्णपणे वाळतो.",
            "treatment": "मुळांभोवती फिप्रोनिल + इमिडाक्लोप्रिड WG ची ड्रेंचिंग करा.",
            "avoid": "काढणीनंतर खोल नांगरणी करा. न कुजलेले शेणखत वापरणे टाळा."
        }
    },
    "WoollyAphid": {
        "en": {
            "name": "Woolly Aphid",
            "occur": "Spikes during high humidity. Recognized by white powdery mass and black mold.",
            "treatment": "Spray Dimethoate targeting underside of leaves. Release predators.",
            "avoid": "Provide wider row spacing for better aeration. Avoid overlapping canopies."
        },
        "hi": {
            "name": "वूली एफिड (Woolly Aphid)",
            "occur": "उच्च आर्द्रता के समय बढ़ता है। सफेद पाउडर और काले फंगस से पहचाना जाता है।",
            "treatment": "पत्तियों के निचले हिस्से को लक्ष्य करते हुए डाइमेथोएट का छिड़काव करें।",
            "avoid": "बेहतर हवा के लिए अधिक दूरी रखें। गन्ने की कैनोपी को आपस में मिलने से रोकें।"
        },
        "mr": {
            "name": "पांढरी माशी / लोकरी मावा",
            "occur": "उच्च आर्द्रतेत वाढतो. पांढरा पावडरसारखा थर आणि काळ्या बुरशीने ओळखला जातो.",
            "treatment": "पानांच्या खालच्या बाजूला लक्ष्य ठेवून डायमेथोएट फवारा. परोपजीवी कीटक सोडा.",
            "avoid": "हवा खेळती राहण्यासाठी दोन ओळीत योग्य अंतर ठेवा. उसाची दाटी टाळा."
        }
    }
}

def inject_to_arb(lang_code, filepath):
    with io.open(filepath, 'r', encoding='utf-8') as f:
        lines = f.readlines()
        
    idx = -1
    for i in range(len(lines)-1, -1, -1):
        if lines[i].strip() == '}':
            idx = i
            break
            
    if idx == -1: return

    extra = []
    for key, data in pests.items():
        val = data[lang_code]
        extra.append(f'  "pestName_{key}": "{val["name"]}"')
        extra.append(f'  "pestOccur_{key}": "{val["occur"]}"')
        extra.append(f'  "pestTreatment_{key}": "{val["treatment"]}"')
        extra.append(f'  "pestAvoid_{key}": "{val["avoid"]}"')
        
    extra_str = ',\n'.join(extra)
    
    fixed_lines = lines[:idx]
    with io.open(filepath, 'w', encoding='utf-8') as f:
        f.writelines(fixed_lines)
        f.write(',\n')
        f.write(extra_str)
        f.write('\n}\n')
    print(f"Injected into {filepath}")

inject_to_arb('en', 'lib/l10n/app_en.arb')
inject_to_arb('hi', 'lib/l10n/app_hi.arb')
inject_to_arb('mr', 'lib/l10n/app_mr.arb')

