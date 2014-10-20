#!/bin/bash

# This script requires 'pandoc', and has been run at version pandoc 1.13.1
# Using the download for mac instructions here: http://johnmacfarlane.net/pandoc/installing.html

OUTPUT_FILE="EOS_SDK_GUIDE.pdf"

echo "Creating EOS_SDK_GUIDE.pdf"

# Create the PDF! --chapters add page breaks before h1 headers
pandoc -f markdown_github \
	   --table-of-contents \
	   -V geometry:margin=1in \
	   -o "$OUTPUT_FILE" \
	   --chapters \
	   "Home.md" \
	   "Quickstart: Hello World.md" \
	   "Understanding-EOS-and-Sysdb.md" \
	   "Lifecycle of an SDK agent.md" \
	   "Using-the-SDK.md" \
	   "Downloading and Installing the SDK.md" \
	   "Build and Development Environment.md" \
	   

