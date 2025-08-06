#!/bin/bash

echo "Testing text generation (Qwen3-8B)..."

response=$(curl -s -X POST http://localhost:8000/v3/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "Qwen/Qwen3-8B",
    "max_tokens": 100,
    "messages": [
      {"role": "user", "content": "Write a short poem about artificial intelligence."}
    ]
  }')

# If jq is available, format the output
if command -v jq &> /dev/null; then
    echo ""
    echo "Formatted response:"
    echo "$response" | jq .
else
  echo "$response"
fi
