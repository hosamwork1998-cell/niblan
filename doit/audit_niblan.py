import os
import sys
import re

sys.stdout.reconfigure(encoding='utf-8')

def parse_markdown_trees(filepath):
    with open(filepath, "r", encoding="utf-8") as f:
        content = f.read()
    
    pattern = r"```(text|go|yaml|yml|json|proto|sql|tf|sh|md)?\n(.*?)\n```"
    matches = re.findall(pattern, content, re.DOTALL)
    
    paths = []
    
    for idx, (lang, block) in enumerate(matches):
        lines = block.splitlines()
        if not lines:
            continue
            
        first_line = lines[0].strip()
        if '#' in first_line:
            first_line = first_line.split('#')[0].strip()
        first_line = first_line.rstrip('/')
        
        root_dir = ""
        if first_line == "NIBLAN":
            root_dir = ""
            lines = lines[1:]
        elif first_line.startswith("modules/"):
            root_dir = "apps/backend/internal/" + first_line
            lines = lines[1:]
        elif first_line.startswith("internal/modules/"):
            root_dir = "apps/backend/" + first_line
            lines = lines[1:]
        elif first_line.startswith("shared/"):
            root_dir = "apps/backend/internal/" + first_line
            lines = lines[1:]
        elif first_line.startswith("apps/") or first_line.startswith("infrastructure/") or first_line.startswith("configs/") or first_line.startswith("tests/") or first_line.startswith("docs/") or first_line.startswith(".github/"):
            root_dir = first_line
            lines = lines[1:]
        else:
            has_tree_chars = any(c in block for c in ['├──', '└──', '│'])
            if not has_tree_chars:
                continue
            root_dir = ""
            
        stack = []
        for line in lines:
            if '#' in line:
                content = line.split('#')[0]
            else:
                content = line
            content_stripped = content.rstrip()
            if not content_stripped.strip():
                continue
                
            name_match = re.search(r'([a-zA-Z0-9_\.\[\(\-\)\+].*)$', content_stripped)
            if not name_match:
                continue
                
            name = name_match.group(1).strip()
            is_dir = name.endswith('/')
            name = name.rstrip('/')
            
            indent = name_match.start()
            
            while stack and stack[-1][0] >= indent:
                stack.pop()
                
            current_parent = stack[-1][1] if stack else root_dir
            full_path = os.path.join(current_parent, name) if current_parent else name
            
            if is_dir:
                stack.append((indent, full_path))
            else:
                has_ext = '.' in name or name in ['Dockerfile', 'Makefile', 'CODEOWNERS', 'README']
                if has_ext:
                    paths.append(full_path)
                else:
                    stack.append((indent, full_path))
                    
    return paths

paths_20 = parse_markdown_trees("docs/20-Project-Source-Tree.md")
paths_25 = parse_markdown_trees("docs/25-Content Creation Source Tree.md")

print(f"Doc 20: {len(paths_20)} files")
print(f"Doc 25: {len(paths_25)} files")
