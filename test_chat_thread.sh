#!/bin/bash

echo "Testing multi-message chat thread (Qwen3-8B)..."

# Test multi-message conversation
response=$(curl -s -X POST http://localhost:8000/v3/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "Qwen/Qwen3-8B",
    "max_tokens": 200,
    "messages": [
      {"role": "system", "content": "You are a helpful assistant. Provide direct, concise answers."},
      {"role": "user", "content": "Hello! What is machine learning?"},
      {"role": "assistant", "content": "Machine learning is a subset of artificial intelligence where computers learn patterns from data to make predictions or decisions without being explicitly programmed for each task."},
      {"role": "user", "content": "Can you give me a simple example?"}
    ]
  }')

echo "Multi-message response:"

if command -v jq &> /dev/null; then
    echo ""
    echo "Formatted response:"
    echo "$response" | jq .
else
    echo "$response"
fi
