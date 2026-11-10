#!/usr/bin/env bash
set -e

PROBLEM_ID=$1
PROBLEM_NAME=$2

if [ -z "$PROBLEM_ID" ] || [ -z "$PROBLEM_NAME" ]; then
    echo "❌ Usage: ./scaffold-lc.sh <problem_number> <problem-name-kebab>"
    echo "   Example: ./scaffold-lc.sh 001 two-sum"
    exit 1
fi

REPO_NAME="leetcode-${PROBLEM_ID}-${PROBLEM_NAME}"

# Absolute base paths anchored to your repository structure
BASE_DIR="/Users/surath_majumdar/sur_dev_work/Platform_portfolio/platform-core/idp"
TEMPLATE_DIR="${BASE_DIR}/templates/leetcode-python-template"
TARGET_DIR="${BASE_DIR}/workspaces/${REPO_NAME}"

echo "🚀 Scaffolding new LeetCode workspace: ${REPO_NAME}..."

# 1. Verify template exists
if [ ! -d "${TEMPLATE_DIR}" ]; then
    echo "❌ Error: Template directory not found at ${TEMPLATE_DIR}"
    exit 1
fi

# 2. Create target directory and copy template contents
mkdir -p "${TARGET_DIR}"
cp -R "${TEMPLATE_DIR}/." "${TARGET_DIR}/"

# 3. Initialize Git repository and commit initial scaffold
cd "${TARGET_DIR}"
if [ ! -d ".git" ]; then
    git init -b main
    git add .
    git commit -m "chore: initial scaffold for ${REPO_NAME} via IDP Golden Path"
fi

echo "--------------------------------------------------------"
echo "✅ Successfully scaffolded workspace!"
echo "📂 Path: ${TARGET_DIR}"
echo "👉 Next steps:"
echo "   cd ${TARGET_DIR}"
echo "   python3 -m venv venv && source venv/bin/activate"
echo "   pip install pytest"
echo "   pytest src/ -v"
echo "--------------------------------------------------------"