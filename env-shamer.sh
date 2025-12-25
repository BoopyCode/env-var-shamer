#!/bin/bash
# Environment Variable Shamer - Because your secrets deserve better than GitHub
# Usage: ./env-shamer.sh [file1] [file2] ...

# The "Oh no you didn't!" patterns - common sensitive variable names
SHAME_PATTERNS=(
    "API_KEY"
    "SECRET"
    "PASSWORD"
    "TOKEN"
    "PRIVATE"
    "DATABASE_URL"
    "AWS_"
    "GOOGLE_"
    "FACEBOOK_"
    "TWITTER_"
)

# Colors for maximum shame visibility
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# Check if files were provided
if [ $# -eq 0 ]; then
    echo -e "${YELLOW}Looking for trouble in all the wrong places... checking common config files${NC}"
    FILES_TO_CHECK=(".env" ".env.example" "config.yml" "settings.py" "*.env*")
else
    FILES_TO_CHECK=("$@")
fi

SHAME_COUNT=0

for file_pattern in "${FILES_TO_CHECK[@]}"; do
    for file in $file_pattern; do
        if [ -f "$file" ]; then
            echo -e "\n${YELLOW}Inspecting: $file${NC}"
            
            # Look for shameful patterns
            for pattern in "${SHAME_PATTERNS[@]}"; do
                matches=$(grep -i "$pattern" "$file" 2>/dev/null | grep -v "^#" | grep -v "^$")
                
                if [ ! -z "$matches" ]; then
                    echo -e "${RED}🚨 SHAME DETECTED! Pattern: $pattern${NC}"
                    echo "$matches" | while read -r line; do
                        echo -e "  ${RED}👉 $line${NC}"
                        ((SHAME_COUNT++))
                    done
                fi
            done
        fi
    done
done

# Deliver the verdict
if [ $SHAME_COUNT -gt 0 ]; then
    echo -e "\n${RED}════════════════════════════════════════════════════════${NC}"
    echo -e "${RED} TOTAL SHAME: $SHAME_COUNT potential secrets exposed! ${NC}"
    echo -e "${RED} Your future self (and security team) will thank you. ${NC}"
    echo -e "${RED}════════════════════════════════════════════════════════${NC}"
    exit 1
else
    echo -e "\n${GREEN}✅ No shame detected! Your secrets are safe (for now).${NC}"
    echo -e "${GREEN}But remember: .gitignore is your friend!${NC}"
    exit 0
fi
