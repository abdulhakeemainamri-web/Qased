import re
import os
from pathlib import Path

dart_files = Path('lib').rglob('*.dart')

for file_path in dart_files:
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        if 'withOpacity' in content:
            content = re.sub(r'\.withOpacity\(', '.withValues(alpha: ', content)
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f'Fixed: {file_path}')
    except Exception as e:
        print(f'Error processing {file_path}: {e}')

print('All files processed')
