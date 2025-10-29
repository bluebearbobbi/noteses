#!/bin/bash

# Usage: ./flag-zero-jars.sh [directory]
# Defaults to current directory.

DIR="${1:-.}"
echo "Scanning for .jar files with 0 classes in $DIR..."

find "$DIR" -name "*.jar" -type f -exec sh -c '
  count=$(jar tf "$1" 2>/dev/null | grep -c "\.class$" || echo "0")
  if [[ "$count" == "0" ]]; then
    size=$(stat -f%z "$1" 2>/dev/null || echo "unknown")
    echo "ZERO-CLASSES: $1 (size: $size bytes)"
    echo "  ZIP Test:"
    unzip -t "$1" 2>&1 | sed "s/^/  /" || echo "  ZIP Test: FAILED (corrupted?)"
    echo "---"
  fi
' sh {} + | head -20  # Limit to first 20 zeros if many
