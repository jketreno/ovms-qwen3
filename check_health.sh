#!/bin/bash

echo "🏥 Health Check for OVMS"
echo "=========================="

echo "1. Checking if OVMS container is running..."
if docker ps | grep -q qwen3-ovms; then
    echo "✅ OVMS container is running"
else
    echo "❌ OVMS container is not running"
    echo "Run: docker compose up -d ovms"
    exit 1
fi

echo ""
echo "2. Checking OVMS health endpoint..."
if curl -s -f http://localhost:8000/v1/config > /dev/null; then
    echo "✅ OVMS health endpoint responding"
else
    echo "❌ OVMS health endpoint not responding"
    echo "Check logs: docker compose logs ovms"
    exit 1
fi

echo ""
echo "3. Checking available models..."
models=$(curl -s http://localhost:8000/v1/config | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    models_found = []
    for model_name, model_info in data.items():
        if isinstance(model_info, dict) and 'model_version_status' in model_info:
            # Check if any version is available
            for version_info in model_info['model_version_status']:
                if version_info.get('state') == 'AVAILABLE':
                    models_found.append(f'  • {model_name} (v{version_info.get(\"version\", \"unknown\")})')
                    break
    
    if models_found:
        for model in models_found:
            print(model)
    else:
        print('  No available models found')
except Exception as e:
    print(f'  Error parsing response: {e}')
")

echo "Available models:"
echo "$models"

echo ""
echo "4. Checking GPU access..."
if docker exec qwen3-ovms ls /dev/dri/ 2>/dev/null | grep -q render; then
    echo "✅ GPU device accessible in container"
else
    echo "❌ GPU device not accessible in container"
fi

echo ""
echo "5. Checking cache status..."
if [ -d "./hf_cache" ]; then
    cache_size=$(du -sh ./hf_cache 2>/dev/null | cut -f1)
    echo "✅ HuggingFace cache: $cache_size"
else
    echo "⚠️  No HuggingFace cache found"
fi

echo ""
echo "✅ Health check complete!"
echo "💡 Use './manage_cache.sh status' for detailed cache info"
