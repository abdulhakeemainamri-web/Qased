from pathlib import Path

count = 0
for file_path in Path('lib').rglob('*.dart'):
    with open(file_path, 'r', encoding='utf-8') as f:
        if 'withOpacity' in f.read():
            count += 1
            print(f'Still has withOpacity: {file_path}')

print(f'Total files: {count}')
