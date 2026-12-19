import re

with open('lib/features/home/home_screen.dart', 'r', encoding='utf-8') as f:
    content = f.read()

content = re.sub(r'\.withOpacity\(', '.withValues(alpha: ', content)

with open('lib/features/home/home_screen.dart', 'w', encoding='utf-8') as f:
    f.write(content)

print('Replacement completed')
