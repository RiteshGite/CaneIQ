import io

def fix_file(filepath, extra):
    with io.open(filepath, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    
    idx = -1
    for i, line in enumerate(lines):
        if line.startswith('{'):
            if i+1 < len(lines) and '@@locale' in lines[i+1]:
                idx = i
                break
                
    if idx != -1:
        # We find the second { which means my bad replacement started there
        fixed_lines = lines[:idx]
        with io.open(filepath, 'w', encoding='utf-8') as f:
            f.writelines(fixed_lines)
            f.write('    }\n')
            f.write('  },\n')
            f.write(extra)
            f.write('\n}\n')
        print('Fixed ' + filepath)

extra_en = """  "diseaseWilt": "Wilt",
  "diseaseWhipSmut": "Whip Smut",
  "diseaseRust": "Rust",
  "diseaseRedRot": "Red Rot",
  "diseasePokkahBoeng": "Pokkah Boeng",
  "tempLabel": "Temp",
  "humidityLabel": "Humidity",
  "mgmtWiltRedRot": "Set treatment of Trichoderma and Paecilomyces (Phule Trichoderma+) @ 50 g|Soil application of Phule Trichoderma+ @ 20-25 kg/ha",
  "mgmtWhipSmut": "Set treatment with hot vapour at 54°C for 2.5 hours|Set treatment with Carbendazim 50% WP @ 10 g per 10 kg seed|Spray Azoxystrobin 18.2% + Difenoconazole 11.4% w/w SC @ 10 ml per 10 litre water",
  "mgmtRust": "Spray Mancozeb 75% WG @ 30 g per 10 litre water|Spray Tebuconazole 38.39% w/w SC @ 10 ml per 10 litre water|Spray Azoxystrobin 18.2% w/w + Difenoconazole 11.4% w/w SC @ 10 ml per 10 litre water",
  "mgmtPokkahBoeng": "Spray Mancozeb 75% WG @ 30 g per 10 litre water|Spray Carbendazim 50% WP @ 10 g per 10 litre water\""""

extra_hi = """  "diseaseWilt": "उकठा (Wilt)",
  "diseaseWhipSmut": "स्मट (Whip Smut)",
  "diseaseRust": "रतुआ (Rust)",
  "diseaseRedRot": "लाल सड़न (Red Rot)",
  "diseasePokkahBoeng": "पोक्काह बोेंग (Pokkah Boeng)",
  "tempLabel": "तापमान",
  "humidityLabel": "नमी",
  "mgmtWiltRedRot": "ट्राइकोडर्मा और पिसिलोमाइसेस (फुले ट्राइकोडर्मा+) @ 50 ग्राम का बीज उपचार|फुले ट्राइकोडर्मा+ @ 20-25 किग्रा/हेक्टेयर का मृदा उपचार",
  "mgmtWhipSmut": "ढाई घंटे तक 54°C पर गर्म वाष्प उपचार|कार्बेन्डाजिम 50% WP @ 10 ग्राम प्रति 10 किलो बीज का उपचार|एज़ोक्सीस्ट्रोबिन 18.2% + डाइफेनोकोनाज़ोल 11.4% SC @ 10 मिली प्रति 10 लीटर पानी का छिड़काव",
  "mgmtRust": "मैंकोज़ेब 75% WG @ 30 ग्राम प्रति 10 लीटर पानी का छिड़काव|टेबुकोनाज़ोल 38.39% SC @ 10 मिली प्रति 10 लीटर पानी का छिड़काव|एज़ोक्सीस्ट्रोबिन 18.2% + डाइफेनोकोनाज़ोल 11.4% SC @ 10 मिली प्रति 10 लीटर पानी का छिड़काव",
  "mgmtPokkahBoeng": "मैंकोज़ेब 75% WG @ 30 ग्राम प्रति 10 लीटर पानी का छिड़काव|कार्बेन्डाजिम 50% WP @ 10 ग्राम प्रति 10 लीटर पानी का छिड़काव\""""

extra_mr = """  "diseaseWilt": "मर रोग (Wilt)",
  "diseaseWhipSmut": "काणी रोग (Whip Smut)",
  "diseaseRust": "तांबेरा (Rust)",
  "diseaseRedRot": "लाल सड (Red Rot)",
  "diseasePokkahBoeng": "पोक्काह बोेंग (Pokkah Boeng)",
  "tempLabel": "तापमान",
  "humidityLabel": "आर्द्रता",
  "mgmtWiltRedRot": "ट्रायकोडर्मा आणि पिसिलोमायसेस (फुले ट्रायकोडर्मा+) @ 50 ग्रॅम द्वारे बीजप्रक्रिया|फुले ट्रायकोडर्मा+ @ 20-25 किलो/हेक्टर जमिनीत मिसळा",
  "mgmtWhipSmut": "अडीच तास 54°C तापमानात गरम वाफेची प्रक्रिया|कार्बेंडाझिम 50% WP @ 10 ग्रॅम प्रति 10 किलो बियाणे प्रक्रिया|अझोक्सीस्ट्रोबिन 18.2% + डायफेनोकोनाझोल 11.4% SC @ 10 मिली प्रति 10 लिटर पाण्यात फवारणी",
  "mgmtRust": "मँकोझेब 75% WG @ 30 ग्रॅम प्रति 10 लिटर पाण्यात फवारणी|टेबुकोनाझोल 38.39% SC @ 10 मिली प्रति 10 लिटर पाण्यात फवारणी|अझोक्सीस्ट्रोबिन 18.2% + डायफेनोकोनाझोल 11.4% SC @ 10 मिली प्रति 10 लिटर पाण्यात फवारणी",
  "mgmtPokkahBoeng": "मँकोझेब 75% WG @ 30 ग्रॅम प्रति 10 लिटर पाण्यात फवारणी|कार्बेंडाझिम 50% WP @ 10 ग्रॅम प्रति 10 लिटर पाण्यात फवारणी\""""

fix_file('c:\\Data-Ayush\\FINAL_YEAR-project\\app-protoype\\lib\\l10n\\app_en.arb', extra_en)
fix_file('c:\\Data-Ayush\\FINAL_YEAR-project\\app-protoype\\lib\\l10n\\app_hi.arb', extra_hi)
fix_file('c:\\Data-Ayush\\FINAL_YEAR-project\\app-protoype\\lib\\l10n\\app_mr.arb', extra_mr)
