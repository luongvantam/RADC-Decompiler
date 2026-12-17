#!/bin/sh

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' 
BOLD='\033[1m'

mkdir -p hex_ropchain
mkdir -p asm_ropchain

DEFAULT_MODEL="580vnx"
MODEL_FILE=".radc_model"
model_name="$DEFAULT_MODEL"

if [ -f "$MODEL_FILE" ]; then
    saved_model=$(cat "$MODEL_FILE")
    if [ -n "$saved_model" ] && [ -f "$saved_model/config.json" ]; then
        model_name="$saved_model"
    fi
fi

# Check if radc executable exists
if [ ! -f "radc" ]; then
    printf "${YELLOW}Executable 'radc' not found. Trying to build...${NC}\n"
    sh ./build.sh
    if [ $? -ne 0 ]; then
        printf "${RED}[Error] Failed to build radc! Please compile it manually.${NC}\n"
        exit 1
    fi
fi

while true; do
    clear
    printf "${BLUE}╔════════════════════════════════════════╗${NC}\n" 
    printf "${BLUE}║      ${BOLD}radc - ROP Asm Decompiler         ${BLUE}║${NC}\n"
    printf "${BLUE}╚════════════════════════════════════════╝${NC}\n"
    printf "${YELLOW}Tip: Enter 'm' to change model, or 'q'/'exit' to quit.${NC}\n"
    printf "${GREEN}Current model: ${BOLD}%s${NC}\n\n" "$model_name"

    printf "Enter filename to decompile (e.g. test.txt): "
    read filename

    if [ -z "$filename" ] || [ "$filename" = "q" ] || [ "$filename" = "exit" ]; then
        printf "\n${GREEN}[*] Exiting program. Goodbye!${NC}\n"
        break
    fi

    if [ "$filename" = "m" ] || [ "$filename" = "model" ]; then
        printf "\nAvailable models:\n"
        for model_dir in */; do
            model_dir="${model_dir%/}"
            if [ -f "$model_dir/config.json" ]; then
                if [ "$model_dir" = "$model_name" ]; then
                    printf "  ${GREEN}%s${NC} (current)\n" "$model_dir"
                else
                    printf "  %s\n" "$model_dir"
                fi
            fi
        done
        printf "\nEnter model name: "
        read selected_model
        if [ -n "$selected_model" ] && [ -f "$selected_model/config.json" ]; then
            model_name="$selected_model"
            printf "%s\n" "$model_name" > "$MODEL_FILE"
            printf "${GREEN}[+] Model changed to: ${BOLD}%s${NC}\n" "$model_name"
        else
            printf "${RED}[Error] Model not found: '%s'${NC}\n" "$selected_model"
        fi
        printf "\nPress Enter to continue...\n"
        read dummy
        continue
    fi

    # Output filename = input basename (no extension) + .asm
    base=$(basename "$filename")
    out_filename="${base%.*}.asm"

    input_path=""
    if [ -f "hex_ropchain/$filename" ]; then
        input_path="hex_ropchain/$filename"
    elif [ -f "$filename" ]; then
        input_path="$filename"
    else
        printf "${RED}[Error] File not found: '$filename'${NC}\n"
        printf "Please place your hex payload file into the ${YELLOW}hex_ropchain/${NC} directory or the current directory.\n"
        printf "Press Enter to try again...\n"
        read dummy
        continue
    fi
    
    output_path="asm_ropchain/$out_filename"

    printf "\n${BLUE}[*] Processing and decompiling '${input_path}'...${NC}\n"
    
    ./radc --no-recompile "$model_name" "$input_path" "$output_path"

    if [ $? -eq 0 ]; then
        printf "\n${GREEN}✔ Decompilation completed successfully!${NC}\n"
        printf "➡ Output saved to: ${BOLD}${GREEN}$output_path${NC}\n"
    else
        printf "\n${RED}✘ An error occurred while executing radc.${NC}\n"
        printf "Note: Make sure your file is not empty and contains valid hex bytes.\n"
    fi

    printf "\nPress Enter to continue...\n"
    read dummy
done