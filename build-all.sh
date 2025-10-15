#!/bin/bash

# Build script for all Chrome Music Lab experiments

EXPERIMENTS=("chords" "melodymaker" "pianoroll" "soundspinner" "soundwaves" "spectrogram")

for exp in "${EXPERIMENTS[@]}"; do
    echo "Building $exp..."
    cd "$exp"

    # Install dependencies
    npm install --ignore-scripts --legacy-peer-deps > /dev/null 2>&1

    # Compile all SCSS files to CSS
    find style -name "*.scss" 2>/dev/null | while read scss_file; do
        css_file="${scss_file%.scss}.css"
        css_file="${css_file/style\//build/}"
        mkdir -p build
        npx sass "$scss_file" "$css_file" 2>/dev/null
    done

    # Copy CSS files to style directory
    cp build/*.css style/ 2>/dev/null

    # Replace .scss with .css in JS files
    find app -name "*.js" -type f -exec sed -i '' 's/\.scss/.css/g' {} + 2>/dev/null

    # Add CSS loader to webpack config if not exists
    if ! grep -q "test: /\\\\.css\\\$/" webpack.config.js 2>/dev/null; then
        sed -i '' '/test: \/\\.scss\$\//a\
			},\
			{\
				test: /\\.css$/,\
				loader: "style!css!autoprefixer"
' webpack.config.js
    fi

    # Build with webpack
    npx webpack -p > /dev/null 2>&1

    cd ..
    echo "$exp completed"
done

echo "All experiments built!"
