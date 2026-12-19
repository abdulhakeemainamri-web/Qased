import os
import re
from pathlib import Path

lib_dir = Path(r"e:\Qased\lib")
count = 0

for dart_file in lib_dir.rglob("*.dart"):
    with open(dart_file, 'r', encoding='utf-8') as f:
        content = f.read()
    
    original = content
    
    # استبدال print( بـ AppLogger.info(
    content = re.sub(r'print\(', 'AppLogger.info(', content)
    
    if original != content:
        count += len(re.findall(r'AppLogger\.info\(', content)) - len(re.findall(r'AppLogger\.info\(', original))
        
        # إضافة الاستيراد إذا لم يكن موجود
        if 'AppLogger.' in content and 'app_logger.dart' not in content:
            lines = content.split('\n')
            insert_index = 0
            
            for i, line in enumerate(lines):
                if line.strip().startswith('import ') or line.strip().startswith('part '):
                    insert_index = i + 1
                elif line.strip() and not line.strip().startswith('import') and not line.strip().startswith('part') and not line.strip().startswith('//'):
                    break
            
            lines.insert(insert_index, "import 'package:qased/core/services/app_logger.dart';")
            content = '\n'.join(lines)
        
        with open(dart_file, 'w', encoding='utf-8') as f:
            f.write(content)
        
        print(f"Fixed {dart_file.name}")

print(f"Done! Total replacements: {count}")
