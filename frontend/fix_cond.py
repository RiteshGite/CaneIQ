import io

def fix_file(filepath, extra):
    with io.open(filepath, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    
    idx = -1
    for i in range(len(lines)-1, -1, -1):
        if lines[i].strip() == '}':
            idx = i
            break
            
    if idx != -1:
        fixed_lines = lines[:idx]
        with io.open(filepath, 'w', encoding='utf-8') as f:
            f.writelines(fixed_lines)
            f.write(',\n')
            f.write(extra)
            f.write('\n}\n')
        print("Updated " + filepath)

fix_file('c:\\Data-Ayush\\FINAL_YEAR-project\\app-protoype\\lib\\l10n\\app_en.arb', '  "condHighTemp": "High day temperature",\n  "condHighHum": "High humidity",\n  "condModWeather": "Moderate weather",\n  "condHighTempHum": "High day temperature and low humidity"')
fix_file('c:\\Data-Ayush\\FINAL_YEAR-project\\app-protoype\\lib\\l10n\\app_hi.arb', '  "condHighTemp": "उच्च दिन का तापमान",\n  "condHighHum": "उच्च आर्द्रता (नमी)",\n  "condModWeather": "मध्यम मौसम",\n  "condHighTempHum": "उच्च दिन का तापमान और कम नमी"')
fix_file('c:\\Data-Ayush\\FINAL_YEAR-project\\app-protoype\\lib\\l10n\\app_mr.arb', '  "condHighTemp": "दिवसाचे उच्च तापमान",\n  "condHighHum": "उच्च आर्द्रता (दमटपणा)",\n  "condModWeather": "मध्यम हवामान",\n  "condHighTempHum": "दिवसाचे उच्च तापमान आणि कमी आर्द्रता"')
