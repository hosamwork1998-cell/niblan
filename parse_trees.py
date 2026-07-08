import os
import sys
import re

# Ensure standard output uses UTF-8
sys.stdout.reconfigure(encoding='utf-8')

def inspect_blocks(filepath):
    print(f"=== Inspecting {filepath} ===")
    with open(filepath, "r", encoding="utf-8") as f:
        content = f.read()
    
    # Find all code blocks
    pattern = r"```(text|go|yaml|yml|json|proto|sql|tf|sh|md)?\n(.*?)\n```"
    matches = re.findall(pattern, content, re.DOTALL)
    
    print(f"Found {len(matches)} code blocks.")
    for idx, (lang, block) in enumerate(matches):
        lines = block.strip().splitlines()
        print(f"\nBlock {idx+1} (lang={lang}, lines={len(lines)}):")
        for line in lines[:8]:
            print(f"  {line}")
        if len(lines) > 8:
            print("  ...")

inspect_blocks("docs/20-Project-Source-Tree.md")
inspect_blocks("docs/21-Project-Source-Tree-Extensions.md")
inspect_blocks("docs/25-Content Creation Source Tree.md")
