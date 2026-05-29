#!/bin/bash

# FILE CONCATENATOR SCRIPT v3 - WITH DIRECTORY SUPPORT
# Usage: ./concat-files.sh file1.txt file2.js src/ [output.txt]
# If no output file specified, creates 'concatenated-files.txt'

set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Help function
show_help() {
    cat << EOF
FILE CONCATENATOR v3 - WITH DIRECTORY SUPPORT

Concatenates multiple files and directories into a single document with clear separators.

Usage: $0 [files/directories...] [options]

Options:
    -o, --output <file>    Specify output file (default: concatenated-files.txt)
    -h, --help            Show this help message
    -t, --timestamp       Add timestamp to output filename
    --no-header           Skip file headers in output
    --include-hidden      Include hidden files (starting with .)

Examples:
    $0 file1.js file2.tsx file3.css
    $0 src/components/*.tsx -o components-dump.txt
    $0 *.js *.tsx --timestamp
    $0 src/app/page.tsx src/components/layout/Header.tsx -o handover.txt
    $0 .env.example .gitignore package.json --include-hidden
    $0 src/ -o complete-src-bundle.txt
    $0 src/components src/lib -o core-files.txt
    $0 src/app/api src/hooks -o api-and-hooks.txt

Directory Processing:
    - Automatically finds all code files in directories (.ts, .tsx, .js, .jsx, .css, .md, etc.)
    - Recursively processes subdirectories
    - Skips binary files and common build artifacts

EOF
}

# Default values
OUTPUT_FILE="concatenated-files.txt"
ADD_TIMESTAMP=false
INCLUDE_HEADERS=true
INCLUDE_HIDDEN=false
FILES=()

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -o|--output)
            OUTPUT_FILE="$2"
            shift 2
            ;;
        -t|--timestamp)
            ADD_TIMESTAMP=true
            shift
            ;;
        --no-header)
            INCLUDE_HEADERS=false
            shift
            ;;
        --include-hidden)
            INCLUDE_HIDDEN=true
            shift
            ;;
        -*)
            echo -e "${RED}Unknown option $1${NC}"
            show_help
            exit 1
            ;;
        *)
            FILES+=("$1")
            shift
            ;;
    esac
done

# Check if files were provided
if [[ ${#FILES[@]} -eq 0 ]]; then
    echo -e "${YELLOW}No files or directories specified. Use -h for help.${NC}"
    exit 1
fi

# Expand directories to find all code files
EXPANDED_FILES=()
for item in "${FILES[@]}"; do
    if [[ -d "$item" ]]; then
        echo -e "${BLUE}📁 Expanding directory: $item${NC}"
        
        # Find all text-based files in directory recursively
        while IFS= read -r -d '' file; do
            # Skip hidden files unless explicitly allowed
            if [[ "$file" == */.*/* ]] && [[ "$INCLUDE_HIDDEN" == false ]]; then
                continue
            fi
            
            # Include common code and text file extensions
            if [[ "$file" =~ \.(ts|tsx|js|jsx|css|scss|sass|less|md|txt|json|html|xml|yml|yaml|sh|bash|sql|env|gitignore|gitattributes)$ ]]; then
                EXPANDED_FILES+=("$file")
            elif [[ "$file" =~ \.(py|rb|php|java|c|cpp|h|hpp|go|rs|swift|kt|dart|vue|svelte)$ ]]; then
                # Additional programming languages
                EXPANDED_FILES+=("$file")
            elif [[ "$file" =~ \.(config|conf|toml|ini|properties)$ ]]; then
                # Configuration files
                EXPANDED_FILES+=("$file")
            elif [[ "$(basename "$file")" =~ ^(README|CHANGELOG|LICENSE|CONTRIBUTING|Dockerfile|Makefile|package\.json|tsconfig\.json|next\.config\.|tailwind\.config\.|jest\.config\.|eslint\.config\.).*$ ]]; then
                # Special files by name pattern
                EXPANDED_FILES+=("$file")
            fi
        done < <(find "$item" -type f -print0)
        
        echo -e "${BLUE}   Found $(find "$item" -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" -o -name "*.css" -o -name "*.md" \) | wc -l | tr -d ' ') code files${NC}"
    elif [[ -f "$item" ]]; then
        EXPANDED_FILES+=("$item")
    else
        echo -e "${YELLOW}⚠️  Item not found: $item${NC}"
    fi
done

# Update FILES array with expanded results
FILES=("${EXPANDED_FILES[@]}")

# Sort files for consistent output
IFS=$'\n' FILES=($(sort <<<"${FILES[*]}")); unset IFS

echo -e "${BLUE}📊 Total files to process: ${#FILES[@]}${NC}"

# Add timestamp to filename if requested
if [[ "$ADD_TIMESTAMP" == true ]]; then
    TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
    FILENAME="${OUTPUT_FILE%.*}"
    EXTENSION="${OUTPUT_FILE##*.}"
    if [[ "$FILENAME" == "$EXTENSION" ]]; then
        OUTPUT_FILE="${FILENAME}_${TIMESTAMP}"
    else
        OUTPUT_FILE="${FILENAME}_${TIMESTAMP}.${EXTENSION}"
    fi
fi

# Create output file and add header
cat > "$OUTPUT_FILE" << EOF
================================================================================
                          CONCATENATED FILES DUMP
================================================================================
Generated: $(date)
Total Files: ${#FILES[@]}
Output: $OUTPUT_FILE

EOF

echo -e "${BLUE}Concatenating ${#FILES[@]} files into: ${OUTPUT_FILE}${NC}"

# Process each file
FILE_COUNT=0
SUCCESSFUL_COUNT=0

for file in "${FILES[@]}"; do
    ((FILE_COUNT++))
    
    # Check if file exists and is readable
    if [[ -f "$file" && -r "$file" ]]; then
        # Skip hidden files unless explicitly allowed
        if [[ "$file" == .* ]] && [[ "$INCLUDE_HIDDEN" == false ]]; then
            echo -e "${YELLOW}[$FILE_COUNT/${#FILES[@]}] Skipping hidden file: $file (use --include-hidden to include)${NC}"
            continue
        fi
        
        echo -e "${GREEN}[$FILE_COUNT/${#FILES[@]}] Processing: $file${NC}"
        
        # Get file info safely
        if command -v stat >/dev/null 2>&1; then
            # Use stat if available (works on most systems)
            if [[ "$OSTYPE" == "darwin"* ]]; then
                # macOS
                FILE_SIZE=$(stat -f%z "$file" 2>/dev/null || echo "Unknown")
                MODIFIED_DATE=$(stat -f%Sm "$file" 2>/dev/null || echo "Unknown")
            else
                # Linux
                FILE_SIZE=$(stat -c%s "$file" 2>/dev/null || echo "Unknown")
                MODIFIED_DATE=$(stat -c%y "$file" 2>/dev/null || echo "Unknown")
            fi
        else
            # Fallback to wc and ls
            FILE_SIZE=$(wc -c < "$file" 2>/dev/null | tr -d ' ' || echo "Unknown")
            MODIFIED_DATE=$(ls -l "$file" 2>/dev/null | awk '{print $6, $7, $8}' || echo "Unknown")
        fi
        
        LINE_COUNT=$(wc -l < "$file" 2>/dev/null | tr -d ' ' || echo "Unknown")
        
        if [[ "$INCLUDE_HEADERS" == true ]]; then
            cat >> "$OUTPUT_FILE" << EOF

================================================================================
File: $file
Size: $FILE_SIZE bytes
Lines: $LINE_COUNT
Modified: $MODIFIED_DATE
================================================================================

EOF
        else
            echo "" >> "$OUTPUT_FILE"
            echo "// File: $file" >> "$OUTPUT_FILE"
            echo "" >> "$OUTPUT_FILE"
        fi
        
        # Add file content with error handling
        if cat "$file" >> "$OUTPUT_FILE" 2>/dev/null; then
            # Add separator
            echo "" >> "$OUTPUT_FILE"
            echo "" >> "$OUTPUT_FILE"
            ((SUCCESSFUL_COUNT++))
        else
            echo -e "${RED}Error reading file: $file${NC}"
            cat >> "$OUTPUT_FILE" << EOF
ERROR: Could not read file content

EOF
        fi
        
    elif [[ -e "$file" ]]; then
        echo -e "${YELLOW}[$FILE_COUNT/${#FILES[@]}] Warning: File exists but not readable: $file${NC}"
        if [[ "$INCLUDE_HEADERS" == true ]]; then
            cat >> "$OUTPUT_FILE" << EOF

================================================================================
File: $file
Status: EXISTS BUT NOT READABLE (check permissions)
================================================================================

EOF
        fi
    else
        echo -e "${YELLOW}[$FILE_COUNT/${#FILES[@]}] Warning: File not found: $file${NC}"
        if [[ "$INCLUDE_HEADERS" == true ]]; then
            cat >> "$OUTPUT_FILE" << EOF

================================================================================
File: $file
Status: FILE NOT FOUND
================================================================================

EOF
        fi
    fi
done

# Add footer
cat >> "$OUTPUT_FILE" << EOF

================================================================================
                                  SUMMARY
================================================================================
Total files processed: $FILE_COUNT
Successful: $SUCCESSFUL_COUNT
Failed: $((FILE_COUNT - SUCCESSFUL_COUNT))
Generated: $(date)
================================================================================
EOF

echo -e "${GREEN}✓ Concatenation complete!${NC}"
echo -e "${BLUE}Output file: ${OUTPUT_FILE}${NC}"
echo -e "${BLUE}Files processed: ${SUCCESSFUL_COUNT}/${FILE_COUNT}${NC}"

# Show file size
if [[ -f "$OUTPUT_FILE" ]]; then
    SIZE=$(wc -c < "$OUTPUT_FILE" | tr -d ' ')
    echo -e "${BLUE}Output size: ${SIZE} bytes${NC}"
    
    # Warn if file is very large
    if [ "$SIZE" -gt 1000000 ]; then
        echo -e "${YELLOW}⚠️  Large file warning: ${SIZE} bytes might hit Claude's context limits${NC}"
    fi
fi