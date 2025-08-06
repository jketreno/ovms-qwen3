#!/bin/bash
echo "🏥 .env Creation"
echo "=========================="

if grep -q USER_ID .env; then
  echo "✅ Environment configuration already exists. Modify '.env' to change settings."
else
  echo "⚙️ Creating environment configuration..."
  cat > .env << EOF
USER_ID=$(id -u)
GROUP_ID=$(id -g)
DRI_GROUP_ID=$(stat -c "%g" /dev/dri/render* 2>/dev/null | head -n1 || echo "0")
EOF
fi
