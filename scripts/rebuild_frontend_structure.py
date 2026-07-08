from pathlib import Path, PurePosixPath
import shutil
import sys

WORKSPACE_ROOT = Path(__file__).resolve().parent.parent
FRONTEND_ROOT = WORKSPACE_ROOT / "apps" / "frontend"
PATHS_FILE = WORKSPACE_ROOT / "frontend_tree_paths.txt"

if not PATHS_FILE.exists():
    raise FileNotFoundError(f"Missing frontend tree file: {PATHS_FILE}")

lines = [line.strip() for line in PATHS_FILE.read_text(encoding="utf-8").splitlines() if line.strip()]
paths = [PurePosixPath(line) for line in lines]
all_dirs = set()
for path in paths:
    for i in range(1, len(path.parts) + 1):
        prefix = PurePosixPath(*path.parts[:i])
        if i < len(path.parts):
            all_dirs.add(prefix)

# Treat a path line as directory if it is a prefix of another path.
path_set = set(paths)
dir_paths = set(prefix for path in paths for prefix in (PurePosixPath(*path.parts[:i]) for i in range(1, len(path.parts))) )

# Determine explicit directory entries when a path has children.
path_children = {path: [] for path in paths}
for path in paths:
    for other in paths:
        if other != path and other.parts[: len(path.parts)] == path.parts:
            path_children[path].append(other)

# Remove current frontend content
if FRONTEND_ROOT.exists():
    for child in list(FRONTEND_ROOT.iterdir()):
        if child.is_dir():
            shutil.rmtree(child)
        else:
            child.unlink()
else:
    FRONTEND_ROOT.mkdir(parents=True, exist_ok=True)

# Build directories first
for path in sorted(paths, key=lambda p: (len(p.parts), str(p))):
    if path_children[path]:
        target = FRONTEND_ROOT.joinpath(*path.parts)
        target.mkdir(parents=True, exist_ok=True)

# Build files for entries that are not directories
for path in sorted(paths, key=lambda p: (len(p.parts), str(p))):
    if path_children[path]:
        continue
    target = FRONTEND_ROOT.joinpath(*path.parts)
    target.parent.mkdir(parents=True, exist_ok=True)
    if target.exists() and target.is_dir():
        # If the path should be a file but a dir already exists, remove it.
        shutil.rmtree(target)
    if not target.exists():
        target.write_text("", encoding="utf-8")

# Additional root files
root_files = {
    "package.json": {
        "content": '''{
  "name": "niblan-frontend",
  "private": true,
  "version": "0.1.0",
  "scripts": {
    "dev": "next dev -p 3000",
    "build": "next build",
    "start": "next start -p 3000",
    "lint": "next lint"
  },
  "dependencies": {
    "next": "^15.2.0",
    "react": "^18.3.1",
    "react-dom": "^18.3.1"
  },
  "devDependencies": {
    "@types/node": "^20.14.2",
    "@types/react": "^18.3.3",
    "@types/react-dom": "^18.3.0",
    "@typescript-eslint/eslint-plugin": "^7.0.0",
    "@typescript-eslint/parser": "^7.0.0",
    "eslint": "^8.57.0",
    "eslint-config-next": "^15.2.0",
    "postcss": "^8.4.39",
    "tailwindcss": "^3.4.4",
    "typescript": "^5.5.4"
  }
}
''',
    },
    "tsconfig.json": {
        "content": '''{
  "compilerOptions": {
    "target": "ES2020",
    "lib": ["dom", "dom.iterable", "es2020"],
    "allowJs": false,
    "skipLibCheck": true,
    "strict": true,
    "forceConsistentCasingInFileNames": true,
    "noEmit": true,
    "esModuleInterop": true,
    "module": "esnext",
    "moduleResolution": "node",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "preserve",
    "incremental": true,
    "baseUrl": ".",
    "paths": {
      "@/*": ["src/*"]
    }
  },
  "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx"],
  "exclude": ["node_modules"]
}
''',
    },
    "next.config.js": {
        "content": '''/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
};

module.exports = nextConfig;
''',
    },
    ".eslintrc.js": {
        "content": '''module.exports = {
  root: true,
  extends: ["next/core-web-vitals", "eslint:recommended", "plugin:@typescript-eslint/recommended"],
  parserOptions: {
    ecmaVersion: 2020,
  },
  rules: {},
};
''',
    },
    ".prettierrc": {
        "content": '''{
  "semi": true,
  "singleQuote": true,
  "printWidth": 100,
  "trailingComma": "es5"
}
''',
    },
    "tailwind.config.js": {
        "content": '''module.exports = {
  content: ["./src/**/*.{js,ts,jsx,tsx}"],
  theme: {
    extend: {},
  },
  plugins: [],
};
''',
    },
    "postcss.config.js": {
        "content": '''module.exports = {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
};
''',
    },
    ".env.example": {
        "content": "NEXT_PUBLIC_API_URL=http://localhost:3000\n",
    },
    "Dockerfile": {
        "content": '''FROM node:20-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm install
COPY . .
RUN npm run build
CMD ["npm", "start"]
''',
    },
    "Dockerfile.dev": {
        "content": '''FROM node:20-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm install
COPY . .
CMD ["npm", "run", "dev"]
''',
    },
    "yarn.lock": {
        "content": "",
    },
    "next-env.d.ts": {
        "content": '/// <reference types="next" />\n/// <reference types="next/image-types/global" />\n\n// NOTE: This file should not be edited\n',
    },
}

for name, data in root_files.items():
    target = FRONTEND_ROOT / name
    if not target.exists() or target.read_text(encoding="utf-8") == "":
        target.write_text(data["content"], encoding="utf-8")

# Populate placeholder contents
for path in sorted(paths, key=lambda p: (len(p.parts), str(p))):
    target = FRONTEND_ROOT.joinpath(*path.parts)
    if not target.exists() or not target.is_file():
        continue
    suffix = target.suffix
    content = None
    if suffix == ".tsx":
        if target.name == "page.tsx":
            content = "import React from 'react';\n\nexport default function Page() {\n  return (\n    <main className=\"min-h-screen bg-slate-50 text-slate-900 p-8\">\n      <h1 className=\"text-4xl font-bold\">NIBLAN Frontend</h1>\n      <p className=\"mt-4 text-lg\">Placeholder page for the rebuilt Next.js app structure.</p>\n    </main>\n  );\n}\n"
        elif target.name == "layout.tsx":
            content = "import type { ReactNode } from 'react';\n\nexport default function Layout({ children }: { children: ReactNode }) {\n  return <>{children}</>;\n}\n"
        else:
            content = "export default function Placeholder() { return null; }\n"
    elif suffix == ".ts":
        if target.name == "route.ts":
            content = "export async function GET() {\n  return new Response('OK');\n}\n"
        elif target.name == "types.ts":
            content = "export type Placeholder = {};\n"
        else:
            content = "export {};\n"
    elif suffix == ".json":
        content = "{}\n"
    elif suffix in {".js", ".cjs"}:
        content = "// placeholder\n"
    elif suffix in {".md", ".css", ".lock", ".example"}:
        content = None
    if content is not None:
        target.write_text(content, encoding="utf-8")

print(f"Rebuilt frontend structure in {FRONTEND_ROOT} with {len(paths)} entries")
