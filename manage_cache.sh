#!/bin/bash

show_usage() {
    echo "HuggingFace Cache Management"
    echo "============================"
    echo
    echo "Usage: $0 [command]"
    echo
    echo "Commands:"
    echo "  status    - Show cache status and size"
    echo "  clear     - Clear all cached models (requires re-download)"
    echo "  clean     - Clean temporary cache files only"
    echo "  help      - Show this help message"
    echo
}

show_status() {
    echo "HuggingFace Cache Status"
    echo "========================"
    echo
    
    if [ -d "./hf_cache" ]; then
        cache_size=$(du -sh ./hf_cache 2>/dev/null | cut -f1)
        cache_files=$(find ./hf_cache -type f 2>/dev/null | wc -l)
        echo "📁 Cache directory: ./hf_cache"
        echo "📏 Cache size: $cache_size"
        echo "📄 Number of files: $cache_files"
        echo
        
        echo "🤖 Cached models:"
        # Find models in the HuggingFace cache structure
        find ./hf_cache -type d -name "models--*" 2>/dev/null | sort -u | while read model_dir; do
            # Extract model name from directory structure (models--Org--ModelName)
            model_name=$(basename "$model_dir" | sed 's/models--//' | sed 's/--/\//')
            
            # Check if model has snapshots (indicating it's actually downloaded)
            if [ -d "$model_dir/snapshots" ] && [ "$(ls -A "$model_dir/snapshots" 2>/dev/null)" ]; then
                model_size=$(du -sh "$model_dir" 2>/dev/null | cut -f1)
                
                # Check if this looks like a full model (has substantial size)
                # Convert size to bytes for comparison (rough check)
                size_bytes=$(du -sb "$model_dir" 2>/dev/null | cut -f1)
                if [ "$size_bytes" -gt 100000000 ]; then  # > 100MB indicates full model
                    # Check for model files in snapshots
                    snapshot_dir=$(find "$model_dir/snapshots" -type d -maxdepth 1 | head -2 | tail -1)
                    if [ -n "$snapshot_dir" ] && [ -f "$snapshot_dir/config.json" ]; then
                        echo "  • $model_name ($model_size) ✅"
                    else
                        echo "  • $model_name ($model_size) 📦 (metadata only)"
                    fi
                else
                    echo "  • $model_name ($model_size) 📦 (metadata only)"
                fi
            fi
        done
    else
        echo "❌ No cache directory found"
        echo "💡 Cache will be created on first model download"
    fi
    echo
}

clear_cache() {
    echo "🗑️  Clearing HuggingFace cache..."
    
    if [ -d "./hf_cache" ]; then
        cache_size=$(du -sh ./hf_cache 2>/dev/null | cut -f1)
        echo "⚠️  This will delete $cache_size of cached models"
        echo "⚠️  Models will need to be re-downloaded on next run"
        echo
        read -p "Are you sure? (y/N): " -n 1 -r
        echo
        
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            rm -rf ./hf_cache
            echo "✅ Cache cleared successfully"
            echo "💡 Run 'docker compose run --rm qwen3-converter' to re-download models"
        else
            echo "❌ Cache clear cancelled"
        fi
    else
        echo "ℹ️  No cache directory to clear"
    fi
}

clean_cache() {
    echo "🧹 Cleaning temporary cache files..."
    
    if [ -d "./hf_cache" ]; then
        # Remove temporary files but keep models
        find ./hf_cache -name "*.tmp" -type f -delete 2>/dev/null
        find ./hf_cache -name "*.lock" -type f -delete 2>/dev/null
        find ./hf_cache -name ".incomplete" -type f -delete 2>/dev/null
        echo "✅ Temporary files cleaned"
    else
        echo "ℹ️  No cache directory found"
    fi
}

case "${1:-status}" in
    status)
        show_status
        ;;
    clear)
        clear_cache
        ;;
    clean)
        clean_cache
        ;;
    help|--help|-h)
        show_usage
        ;;
    *)
        echo "❌ Unknown command: $1"
        echo
        show_usage
        exit 1
        ;;
esac
