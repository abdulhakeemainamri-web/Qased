import os
import re
from pathlib import Path

lib_dir = Path(r"e:\Qased\lib")
logger_import = "import 'package:qased/core/services/app_logger.dart';"

for dart_file in lib_dir.rglob("*.dart"):
    with open(dart_file, 'r', encoding='utf-8') as f:
        content = f.read()
    
    if 'AppLogger.' in content:
        if 'app_logger.dart' not in content:
            lines = content.split('\n')
            insert_index = 0
            
            for i, line in enumerate(lines):
                if line.strip().startswith('import ') or line.strip().startswith('part '):
                    insert_index = i + 1
            
            lines.insert(insert_index, logger_import)
            content = '\n'.join(lines)
            
            with open(dart_file, 'w', encoding='utf-8') as f:
                f.write(content)
            
            print(f"✅ Added import to {dart_file.name}")

print("Done!")
