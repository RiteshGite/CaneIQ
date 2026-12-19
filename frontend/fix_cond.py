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

fix_file('lib/l10n/n  "condHighTempHum": "High day temperature and low humidity"')
fix_file('lib/l10n/n  "condHighTempHum": "उच्च दिन का तापमान और कम नमी"')
fix_file('lib/l10n/n  "condHighTempHum": "दिवसाचे उच्च तापमान आणि कमी आर्द्रता"')
