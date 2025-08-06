# 🚀 OpenVINO Model Server with Qwen3-8B Text Generation

This setup provides a high-performance text generation server using Qwen3-8B, optimized for Intel Arc B580 GPU with full 32k context support.

By default it is configured to use Qwen/Qwen3-8B, and to convert it to the OpenVINO format using OpenVINO's export_model.py script.

## 🏃‍♂️ Quick Start

1. **📂 Clone the repo:**
    ```bash
    git clone https://github.com/jketreno/ovms-qwen3
    cd ovms-qwen3
    ./create_env.sh # Generates a .env with USER_ID, etc. 
    ```

2. **🔨 Build the Model Converter Image:**
    ```bash
    docker compose build qwen3-converter
    ```

3. **⚙️ Convert Qwen3-8B model (this may take 15-25 minutes for first run):**

    The following will:

    - Download model from HuggingFace (cached after first download)
    - Convert to OpenVINO IR format
    - Apply INT4 quantization
    - Optimize for Intel GPU
    - Enable multi-message chat

    ```bash
    docker compose run --rm qwen3-converter
    ```

4. **🚀 Start the OpenVINO Model Server:**
    ```bash
    docker compose up -d ovms
    ```

5. **🧪 Test the API:**
    ```bash
    # Basic text generation
    ./test_text.sh
    
    # Long context test (32k capability)
    ./test_long_context.sh
    
    # Health check
    ./check_health.sh
    ```

6. **🛑 Stop the server:**
    ```bash
    docker compose down
    ```

### ⚡ Features:
- **🧠 Qwen3-8B:** 32k context length, INT4 quantized
- **🎮 GPU Optimized:** For Intel Arc B580 GPU (12GB)
- **💾 Memory-efficient:** KV cache compression
- **🚄 High Performance:** Dynamic split-fuse for high concurrency
- **🎯 Generation Limit:** max_tokens_limit: 8192
- **⚖️ Quality Control:** best_of_limit: 20 (quality vs speed trade-off)
- **📦 Persistent Cache:** HuggingFace cache (no re-downloads)

### 💾 Storage Requirements:
- **📥 HuggingFace cache:** ~6-8GB (one-time download)
- **🔧 Converted models:** ~4-6GB
- **📊 Total recommended:** 20GB+ free space

## 🌐 API Endpoints

### 💬 Text Generation
```bash
POST http://localhost:8000/v3/chat/completions
POST http://localhost:8000/v3/completions
```

## 📏 Context & Generation Limits

- **📚 Total Context**: 32,768 tokens (input + output combined)
- **✍️ Generation Limit**: 8,192 tokens per response
- **📖 Input Examples**:
  - 24k input + 8k output = 32k total ✅
  - 16k input + 8k output = 24k total ✅  
  - 30k input + 2k output = 32k total ✅

## 🧠 Memory Usage (Arc B580)

- **🤖 Qwen3-8B (INT4)**: ~5-6GB
- **💾 KV Cache**: 3GB
- **⚙️ System overhead**: ~2-3GB
- **🔄 Available for processing**: ~1-2GB

## 📂 Directory Structure

```
./models/             # Converted OpenVINO models (not committed)
./hf_cache/           # HuggingFace model cache (not committed, persists downloads)
./logs/               # Server logs (not committed)
```

## 🗄️ Cache Management

The setup includes persistent HuggingFace caching:
- **🏁 First run**: Downloads Qwen3-8B (~6-8GB)
- **⚡ Subsequent runs**: Uses cached models, much faster startup
- **📍 Cache location**: `./hf_cache/` directory
- **🧹 To clear cache**: `./manage_cache.sh clear`

## 💡 Example Usage

### 🚀 Basic Text Generation

```bash
curl -X POST http://localhost:8000/v3/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "Qwen/Qwen3-8B",
    "max_tokens": 500,
    "messages": [
      {"role": "user", "content": "Explain quantum computing in simple terms"}
    ]
  }'
```

### Long Response Generation

```bash
curl -X POST http://localhost:8000/v3/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "Qwen/Qwen3-8B",
    "max_tokens": 4000,
    "messages": [
      {"role": "user", "content": "Write a comprehensive guide to machine learning"}
    ]
  }'
```

### Long Context Processing

```bash
curl -X POST http://localhost:8000/v3/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "Qwen/Qwen3-8B",
    "max_tokens": 1000,
    "messages": [
      {
        "role": "user", 
        "content": "Here is a very long document: [paste up to ~24k tokens here]\n\nQuestion: Please summarize the key points from this document."
      }
    ]
  }'
```

### Quality vs Speed Trade-offs

```bash
# High quality (slower, uses best_of)
curl -X POST http://localhost:8000/v3/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "Qwen/Qwen3-8B",
    "max_tokens": 200,
    "best_of": 3,
    "messages": [
      {"role": "user", "content": "Write a creative opening for a novel"}
    ]
  }'

# High speed (faster, single generation)
curl -X POST http://localhost:8000/v3/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "Qwen/Qwen3-8B",
    "max_tokens": 200,
    "temperature": 0.7,
    "messages": [
      {"role": "user", "content": "Write a creative opening for a novel"}
    ]
  }'
```

## Performance Notes

### First Run Performance
- Model download: 8-12 minutes (depending on internet speed)
- Model conversion: 15-25 minutes (CPU intensive)
- Total setup time: 25-35 minutes

### Subsequent Runs
- Uses cached HuggingFace models
- Only converts if needed
- Startup time: 2-4 minutes

### Runtime Performance (Intel Arc B580)
- **Short responses** (100 tokens): ~30-60 tokens/second
- **Medium responses** (1000 tokens): ~20-40 tokens/second  
- **Long responses** (4000+ tokens): ~15-30 tokens/second
- **32k context processing**: First token ~2-8 seconds
- **Memory usage**: ~8-10GB of 12GB VRAM utilized

## Advanced Configuration

### Increasing Generation Limits

To allow longer generations:

```yaml
# In docker-compose.yml, qwen3-converter command:
--max_num_batched_tokens 16384  # Allow up to 16k token generations
```

### Memory Optimization

For better memory efficiency:

```yaml
# In docker-compose.yml, qwen3-converter command:
--cache_size 4              # Increase KV cache (if you have memory)
--kv_cache_precision u8     # Keep compressed cache (default)
```

### Performance Tuning

- **For higher throughput**: Keep `dynamic_split_fuse` enabled (default)
- **For quality**: Use `best_of` parameter (trades speed for quality)
- **For consistency**: Use lower `temperature` values

## 🔧 Troubleshooting

1. **🎮 GPU not detected**: Ensure Intel GPU drivers are installed
2. **🔒 Permission errors**: Check that your user is in the `render` group  
3. **💾 Memory errors**: Reduce `cache_size` from 3 to 2 in docker-compose.yml
4. **📥 Model download fails**: Check internet connection and HuggingFace access
5. **🐌 Slow startup after cache clear**: Models need to re-download
6. **📏 Context too long errors**: Ensure input + max_tokens ≤ 32k
7. **✂️ Generation stops early**: May have hit context limit

For detailed logs: `docker compose logs ovms`

## 🗄️ Cache Management Commands

```bash
# Check cache status and size
./manage_cache.sh status

# Clear cache (forces re-download)  
./manage_cache.sh clear

# Clean temporary files only
./manage_cache.sh clean
```

## 💾 Storage Requirements

- **🏗️ Initial setup**: ~12-16GB (models + cache)
- **📊 Runtime**: Additional space for logs
- **💡 Recommended**: 20GB+ free space

## 🔧 API Parameters

### ✅ Supported Parameters

- `model`: "Qwen/Qwen3-8B"
- `messages`: Array of message objects
- `max_tokens`: 1-8192 (generation limit)
- `temperature`: 0.0-2.0 (creativity control)
- `top_p`: 0.0-1.0 (nucleus sampling)
- `top_k`: Integer (top-k sampling)
- `best_of`: 1-20 (quality vs speed)
- `stream`: true/false (streaming responses)

### 📤 Response Format

```json
{
  "choices": [
    {
      "message": {
        "role": "assistant",
        "content": "Generated response text..."
      },
      "finish_reason": "stop",
      "index": 0
    }
  ],
  "usage": {
    "prompt_tokens": 24,
    "completion_tokens": 156,
    "total_tokens": 180
  },
  "model": "Qwen/Qwen3-8B",
  "object": "chat.completion"
}
```

## 🎯 Use Cases

### 💫 Ideal For:
- **📄 Document analysis** with long inputs
- **💻 Code generation** and explanation
- **✍️ Creative writing** with quality control
- **🔬 Research assistance** with comprehensive responses
- **📚 Technical documentation** generation
- **💬 Conversation** with long context memory

### ⚡ Performance Optimized For:
- **👥 Multiple concurrent users** (dynamic batching)
- **📏 Variable response lengths** (dynamic split-fuse)
- **📚 Long context processing** (32k capability)
- **🎮 GPU acceleration** (Intel Arc B580)

## 🔒 Security Considerations

- The server runs on `localhost:8000` by default
- For production deployment, consider:
  - 🔑 Adding authentication/API keys
  - 🔐 Using HTTPS with reverse proxy
  - ⏱️ Implementing rate limiting
  - 🛡️ Running behind a firewall
  - 📊 Setting resource limits

## 📜 License

This setup uses:
- **🧠 Qwen3-8B**: Apache 2.0 License
- **⚙️ OpenVINO**: Apache 2.0 License
- **🌐 OpenVINO Model Server**: Apache 2.0 License

## 🤝 Contributing

Feel free to submit issues and pull requests for improvements to this setup.

## ❓ FAQ

**Q: Can I use the full 32k context for generation?**
A: No, generation is limited to 8192 tokens, but you can have up to ~24k input tokens.

**Q: How do I increase the generation limit?**
A: Modify the `max_tokens_limit` in the config-optimizer section and rebuild.

**Q: Why is my first response slow?**
A: The model needs to process the full context. Subsequent responses are faster.

**Q: Can I run this on other GPUs?**
A: Yes, but it's optimized for Intel Arc B580. Other Intel GPUs should work.

**Q: How much internet bandwidth do I need?**
A: ~6-8GB download for the initial model download, then none for normal operation.