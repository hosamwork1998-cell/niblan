import os
import sys
import re

sys.stdout.reconfigure(encoding='utf-8')

doc21_expected = [
    "apps/backend/internal/modules/books/application/smart_reading_service.go",
    "apps/backend/internal/modules/books/application/voice_tracking_service.go",
    "apps/backend/internal/modules/books/application/silent_reading_service.go",
    "apps/backend/internal/modules/books/domain/current_cursor.go",
    "apps/backend/internal/modules/books/domain/sentence_state.go",
    "apps/backend/internal/modules/books/domain/timeline_trigger.go",
    "apps/backend/internal/modules/books/domain/voice_tracking.go",
    "apps/backend/internal/modules/books/domain/speech_alignment.go",
    "apps/backend/internal/modules/books/domain/progress_engine.go",
    "apps/backend/internal/modules/books/domain/reading_analytics.go",
    "apps/backend/internal/shared/versioning/version.go",
    "apps/backend/internal/shared/drafts/draft.go",
    "apps/backend/internal/shared/undo/undo.go",
    "apps/backend/internal/shared/media/media_processor.go",
    "apps/backend/internal/shared/notification/realtime_notifier.go",
    "apps/backend/internal/shared/privacy/deletion_pipeline.go",
]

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
        
        # Determine root directory mapping
        root_dir = ""
        is_tree = False
        
        if first_line == "NIBLAN":
            root_dir = ""
            lines = lines[1:]
            is_tree = True
        elif first_line == "modules":
            root_dir = "apps/backend/internal/modules"
            lines = lines[1:]
            is_tree = True
        elif first_line.startswith("modules/"):
            root_dir = "apps/backend/internal/" + first_line
            lines = lines[1:]
            is_tree = True
        elif first_line == "shared":
            root_dir = "apps/backend/internal/shared"
            lines = lines[1:]
            is_tree = True
        elif first_line.startswith("shared/"):
            root_dir = "apps/backend/internal/" + first_line
            lines = lines[1:]
            is_tree = True
        elif first_line == "internal/modules":
            root_dir = "apps/backend/internal/modules"
            lines = lines[1:]
            is_tree = True
        elif first_line.startswith("internal/modules/"):
            root_dir = "apps/backend/" + first_line
            lines = lines[1:]
            is_tree = True
        elif first_line.startswith("apps/") or first_line.startswith("infrastructure/") or first_line.startswith("configs/") or first_line.startswith("tests/") or first_line.startswith("docs/") or first_line.startswith(".github/"):
            root_dir = first_line
            lines = lines[1:]
            is_tree = True
        elif first_line in ["apps", "infrastructure", "configs", "tests", "docs", ".github"]:
            root_dir = first_line
            lines = lines[1:]
            is_tree = True
        else:
            has_tree_chars = any(c in block for c in ['├──', '└──', '│'])
            if has_tree_chars:
                root_dir = first_line
                lines = lines[1:]
                is_tree = True
                
        if not is_tree:
            continue
            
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

def main():
    paths_20 = parse_markdown_trees("docs/20-Project-Source-Tree.md")
    paths_25 = parse_markdown_trees("docs/25-Content Creation Source Tree.md")
    
    expected_set = set()
    for p in paths_20 + paths_25 + doc21_expected:
        norm_p = p.replace('\\', '/').strip('/')
        expected_set.add(norm_p)
        
    print(f"Total unique expected files: {len(expected_set)}")
    
    actual_files = []
    ignore_dirs = {'.git', '.gemini', 'node_modules', '.next', 'venv', '.venv', '__pycache__'}
    
    for root, dirs, files in os.walk('.'):
        dirs[:] = [d for d in dirs if d not in ignore_dirs]
        for f in files:
            rel_path = os.path.relpath(os.path.join(root, f), '.').replace('\\', '/').strip('/')
            if rel_path in ['parse_trees.py', 'audit_niblan.py', 'audit_files.py', 'missing_files.txt', 'extra_files.txt']:
                continue
            actual_files.append(rel_path)
            
    actual_set = set(actual_files)
    print(f"Total actual files on disk (excluding ignored dirs): {len(actual_set)}")
    
    missing = sorted(list(expected_set - actual_set))
    extra = sorted(list(actual_set - expected_set))
    
    with open("missing_files.txt", "w", encoding="utf-8") as f:
        for m in missing:
            f.write(m + "\n")
            
    with open("extra_files.txt", "w", encoding="utf-8") as f:
        for e in extra:
            f.write(e + "\n")
            
    print(f"Wrote {len(missing)} missing files to missing_files.txt")
    print(f"Wrote {len(extra)} extra files to extra_files.txt")

if __name__ == '__main__':
    main()
