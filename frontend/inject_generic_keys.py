import json
import io
import os

generic_keys = {
    "en": {
        "pestInformation": "Pest Information",
        "whenOccurs": "When it occurs:",
        "treatment": "Treatment:",
        "precaution": "How to avoid:"
    },
    "hi": {
        "pestInformation": "कीट जानकारी",
        "whenOccurs": "कब होता है:",
        "treatment": "उपचार:",
        "precaution": "बचाव कैसे करें:"
    },
    "mr": {
        "pestInformation": "कीड माहिती",
        "whenOccurs": "कधी होतो:",
        "treatment": "उपचार:",
        "precaution": "कसे टाळावे:"
    }
}

def inject_generic_to_arb(lang_code, filepath):
    with io.open(filepath, 'r', encoding='utf-8') as f:
        lines = f.readlines()
        
    idx = -1
    for i in range(len(lines)-1, -1, -1):
        if lines[i].strip() == '}':
            idx = i
            break
            
    if idx == -1: return

    extra = []
    data = generic_keys[lang_code]
    for key, val in data.items():
        extra.append(f'  "{key}": "{val}"')
        
    extra_str = ',\n'.join(extra)
    
    fixed_lines = lines[:idx]
    with io.open(filepath, 'w', encoding='utf-8') as f:
        f.writelines(fixed_lines)
        f.write(',\n')
        f.write(extra_str)
        f.write('\n}\n')
    print(f"Injected generic keys into {filepath}")

inject_generic_to_arb('en', 'lib/l10n/app_en.arb')
inject_generic_to_arb('hi', 'lib/l10n/app_hi.arb')
inject_generic_to_arb('mr', 'lib/l10n/app_mr.arb')
