#!/bin/bash

echo "Testing long context generation (Qwen3-8B)..."

# Create a long context prompt
long_context="Context: This is a very long document about artificial intelligence and machine learning. "
for i in {1..100}; do
    long_context+="Machine learning is a subset of artificial intelligence that focuses on algorithms and statistical models. "
done

echo "Sending request with ~2000 token context..."

response=$(curl -s -X POST http://localhost:8000/v3/chat/completions \
  -H 'Content-Type: application/json' \
  -d "{
    \"model\": \"Qwen/Qwen3-8B\",
    \"max_tokens\": 200,
    \"messages\": [
      {\"role\": \"user\", \"content\": \"$long_context\\n\\nQuestion: Based on the context above, summarize the key points about machine learning.\"}
    ]
  }")

if command -v jq &> /dev/null; then
    echo ""
    echo "Formatted response:"
    echo "$response" | jq .
else
    echo "$response"
fi
