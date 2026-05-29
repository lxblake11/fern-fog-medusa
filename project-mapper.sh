#!/bin/bash

# project-mapper.sh - Smart Project Structure Explorer
# Usage: ./project-mapper.sh [directory1] [directory2] ...
# Example: ./project-mapper.sh src docs components

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Default ignore patterns (can be customized)
IGNORE_PATTERNS=(
    "node_modules"
    ".git"
    ".next"
    "dist"
    "build"
    "coverage"
    ".nyc_output"
    "*.log"
    ".DS_Store"
    "Thumbs.db"
    ".env"
    ".env.local"
    ".env.production"
    "*.swp"
    "*.swo"
    ".vscode"
    ".idea"
    "*.tmp"
    "*.temp"
)

# Output file
OUTPUT_FILE="project-structure-$(date +%Y%m%d_%H%M%S).txt"

# Function to check if path should be ignored
should_ignore() {
    local path="$1"
    local basename=$(basename "$path")
    
    for pattern in "${IGNORE_PATTERNS[@]}"; do
        if [[ "$basename" == $pattern ]] || [[ "$path" == *"$pattern"* ]]; then
            return 0
        fi
    done
    return 1
}

# Function to show root level files and folders (like ls output)
show_root_listing() {
    echo -e "${CYAN}================================${NC}"
    echo -e "${CYAN}    ROOT LEVEL FILES & FOLDERS${NC}"
    echo -e "${CYAN}================================${NC}"
    echo ""
    
    echo "================================" >> "$OUTPUT_FILE"
    echo "    ROOT LEVEL FILES & FOLDERS" >> "$OUTPUT_FILE"
    echo "================================" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    
    # Get all items in current directory (files and folders)
    local all_items=()
    while IFS= read -r -d '' item; do
        local basename=$(basename "$item")
        if ! should_ignore "$item"; then
            all_items+=("$basename")
        fi
    done < <(find . -maxdepth 1 -mindepth 1 -print0 2>/dev/null | sort -z)
    
    # Display items with appropriate icons
    for item in "${all_items[@]}"; do
        if [[ -d "$item" ]]; then
            echo -e "  📁 ${GREEN}$item${NC}"
            echo "  📁 $item" >> "$OUTPUT_FILE"
        else
            # Determine file icon based on extension
            local extension="${item##*.}"
            local icon="📄"
            
            case "$extension" in
                "ts"|"tsx") icon="🟦" ;;
                "js"|"jsx") icon="🟨" ;;
                "py") icon="🐍" ;;
                "md") icon="📝" ;;
                "json") icon="📋" ;;
                "css"|"scss") icon="🎨" ;;
                "html") icon="🌐" ;;
                "yml"|"yaml") icon="⚙️" ;;
                "sh") icon="🔧" ;;
                "sql") icon="🗄️" ;;
                "txt") icon="📄" ;;
                "lock") icon="🔒" ;;
                "config"|"conf") icon="⚙️" ;;
                *) icon="📄" ;;
            esac
            
            echo -e "  $icon ${YELLOW}$item${NC}"
            echo "  $icon $item" >> "$OUTPUT_FILE"
        fi
    done
    echo ""
    echo "" >> "$OUTPUT_FILE"
}

# Function to show directory structure
show_structure() {
    local dir="$1"
    local prefix="$2"
    local is_last="$3"
    
    if should_ignore "$dir"; then
        return
    fi
    
    local basename=$(basename "$dir")
    local connector="├── "
    
    if [[ "$is_last" == "true" ]]; then
        connector="└── "
    fi
    
    if [[ -d "$dir" ]]; then
        echo "${prefix}${connector}📁 ${basename}/"
        echo "${prefix}${connector}📁 ${basename}/" >> "$OUTPUT_FILE"
        
        # Get all items in directory
        local items=()
        while IFS= read -r -d '' item; do
            if ! should_ignore "$item"; then
                items+=("$item")
            fi
        done < <(find "$dir" -maxdepth 1 -mindepth 1 -print0 2>/dev/null | sort -z)
        
        # Process each item
        local total=${#items[@]}
        for i in "${!items[@]}"; do
            local item="${items[$i]}"
            local new_prefix="$prefix"
            local item_is_last="false"
            
            if [[ "$is_last" == "true" ]]; then
                new_prefix="${prefix}    "
            else
                new_prefix="${prefix}│   "
            fi
            
            if [[ $((i + 1)) -eq $total ]]; then
                item_is_last="true"
            fi
            
            show_structure "$item" "$new_prefix" "$item_is_last"
        done
    else
        # It's a file
        local extension="${basename##*.}"
        local icon="📄"
        
        # Set icon based on file type
        case "$extension" in
            "ts"|"tsx") icon="🟦" ;;
            "js"|"jsx") icon="🟨" ;;
            "py") icon="🐍" ;;
            "md") icon="📝" ;;
            "json") icon="📋" ;;
            "css"|"scss") icon="🎨" ;;
            "html") icon="🌐" ;;
            "yml"|"yaml") icon="⚙️" ;;
            "sh") icon="🔧" ;;
            "sql") icon="🗄️" ;;
            *) icon="📄" ;;
        esac
        
        echo "${prefix}${connector}${icon} ${basename}"
        echo "${prefix}${connector}${icon} ${basename}" >> "$OUTPUT_FILE"
        
        # Add full path to output file
        echo "    Full path: $(realpath "$dir" 2>/dev/null || echo "$dir")" >> "$OUTPUT_FILE"
    fi
}

# Function to show root directory overview
show_root_overview() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}    PROJECT ROOT OVERVIEW${NC}"
    echo -e "${BLUE}================================${NC}"
    echo ""
    
    echo "================================" >> "$OUTPUT_FILE"
    echo "    PROJECT ROOT OVERVIEW" >> "$OUTPUT_FILE"
    echo "================================" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    
    local root_items=()
    while IFS= read -r -d '' item; do
        local basename=$(basename "$item")
        if ! should_ignore "$item" && [[ -d "$item" ]]; then
            root_items+=("$basename")
        fi
    done < <(find . -maxdepth 1 -mindepth 1 -type d -print0 2>/dev/null | sort -z)
    
    echo -e "${YELLOW}Available directories:${NC}"
    echo "Available directories:" >> "$OUTPUT_FILE"
    for item in "${root_items[@]}"; do
        echo -e "  📁 ${GREEN}$item${NC}"
        echo "  📁 $item" >> "$OUTPUT_FILE"
    done
    echo ""
    echo "" >> "$OUTPUT_FILE"
}

# Function to process specific directories
process_directories() {
    local dirs=("$@")
    
    for dir in "${dirs[@]}"; do
        if [[ ! -d "$dir" ]]; then
            echo -e "${RED}❌ Directory '$dir' not found${NC}"
            continue
        fi
        
        echo -e "${BLUE}================================${NC}"
        echo -e "${BLUE}    EXPLORING: $dir${NC}"
        echo -e "${BLUE}================================${NC}"
        echo ""
        
        echo "================================" >> "$OUTPUT_FILE"
        echo "    EXPLORING: $dir" >> "$OUTPUT_FILE"
        echo "================================" >> "$OUTPUT_FILE"
        echo "" >> "$OUTPUT_FILE"
        
        show_structure "$dir" "" "true"
        
        echo ""
        echo "" >> "$OUTPUT_FILE"
    done
}

# Function to show usage
show_usage() {
    echo -e "${YELLOW}Project Mapper - Smart Directory Explorer${NC}"
    echo ""
    echo "Usage:"
    echo "  $0                          # Show root overview only"
    echo "  $0 <dir1> <dir2> ...       # Explore specific directories"
    echo ""
    echo "Examples:"
    echo "  $0                          # Show all root directories"
    echo "  $0 src                      # Explore src directory"
    echo "  $0 src docs components      # Explore multiple directories"
    echo ""
    echo "Output saved to: $OUTPUT_FILE"
}

# Main execution
main() {
    # Create output file header
    echo "PROJECT STRUCTURE ANALYSIS" > "$OUTPUT_FILE"
    echo "Generated: $(date)" >> "$OUTPUT_FILE"
    echo "Location: $(pwd)" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    
    # Always show root listing first
    show_root_listing
    
    if [[ $# -eq 0 ]]; then
        # No arguments - show root overview
        show_root_overview
        echo -e "${GREEN}💾 Structure saved to: $OUTPUT_FILE${NC}"
        echo ""
        echo -e "${YELLOW}💡 Tip: Run with directory names to explore specific folders${NC}"
        echo -e "   Example: $0 src docs"
    else
        # Arguments provided - process specific directories
        show_root_overview
        process_directories "$@"
        
        echo -e "${GREEN}✅ Analysis complete!${NC}"
        echo -e "${GREEN}💾 Full structure saved to: $OUTPUT_FILE${NC}"
        echo ""
        echo -e "${YELLOW}📊 Summary:${NC}"
        local total_files=$(grep -c "Full path:" "$OUTPUT_FILE" 2>/dev/null || echo "0")
        local total_dirs=$(grep -c "📁" "$OUTPUT_FILE" 2>/dev/null || echo "0")
        echo -e "  📄 Files found: $total_files"
        echo -e "  📁 Directories: $total_dirs"
    fi
}

# Check if help requested
if [[ "$1" == "-h" ]] || [[ "$1" == "--help" ]]; then
    show_usage
    exit 0
fi

# Run main function
main "$@"