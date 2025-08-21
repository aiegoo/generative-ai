#!/bin/bash

# Quick Korean Voice Recording Access
# Direct access to your working voice interfaces

echo "🎤 Korean Voice Recording - Quick Access"
echo "========================================"
echo ""
echo "Your voice recording options:"
echo ""

# Check existing voice API
if curl -s -o /dev/null -w "%{http_code}" http://localhost:8206/voice | grep -q "200"; then
    echo "✅ Option 1: Your Current Voice Interface (WORKING)"
    echo "   🌐 URL: http://localhost:8206/voice"
    echo "   📱 Status: Active and responding"
    echo "   💡 Use this for immediate recording"
    echo ""
else
    echo "❌ Option 1: Voice Interface on port 8206 (Not responding)"
    echo ""
fi

echo "✅ Option 2: Korean Dataset Recording Interface"
echo "   🌐 URL: http://localhost:8208/integrated_voice_recording.html"
echo "   📱 Status: Ready to launch"
echo "   💡 Specialized for 50 Korean phrases"
echo ""

echo "✅ Option 3: Enhanced Terminal Recording"
echo "   ⌨️  Command: ./terminal_recording.sh"
echo "   📱 Status: Ready (may need audio fix)"
echo "   💡 F-key controls for terminal use"
echo ""

echo "📋 Quick Actions:"
echo "1. Open current voice interface (localhost:8206/voice)"
echo "2. Launch Korean dataset recording interface"
echo "3. Show recording status"
echo "4. Get ngrok tunnel URL for external access"
echo "5. Exit"
echo ""

while true; do
    read -p "Choose action (1-5): " choice
    case $choice in
        1)
            echo ""
            echo "🌐 Opening your current voice interface..."
            echo "URL: http://localhost:8206/voice"
            echo ""
            echo "💡 This interface is already working for you!"
            echo "📝 To use for Korean dataset:"
            echo "   1. Record each of the 50 Korean phrases"
            echo "   2. Save recordings as 0001.wav, 0002.wav, etc."
            echo "   3. Place in: datasets/speaker_001_yourname/wavs/"
            echo ""
            echo "🔗 Korean phrases to record:"
            cat << 'EOF'
1. 안녕하세요.
2. 오늘 날씨가 참 좋습니다.
3. 저는 한국어를 배우고 있습니다.
4. 커피 한 잔 주세요.
5. 학교에 갑니다.
(... and 45 more phrases)
EOF
            echo ""
            echo "📋 Full phrase list available in: datasets/speaker_001_yourname/metadata.csv"
            break
            ;;
        2)
            echo ""
            echo "🚀 Launching Korean dataset recording interface..."
            exec ./voice_api_recording.sh
            ;;
        3)
            echo ""
            echo "📊 Recording Status Check:"
            echo "========================"
            WAVS_DIR="datasets/speaker_001_yourname/wavs"
            if [ -d "$WAVS_DIR" ]; then
                file_count=$(ls -1 "$WAVS_DIR"/*.wav 2>/dev/null | wc -l)
                echo "📁 Recordings directory: ✅ Exists"
                echo "📊 Recorded files: $file_count/50"
                echo "📈 Progress: $((file_count * 100 / 50))% complete"
                
                if [ "$file_count" -gt 0 ]; then
                    echo ""
                    echo "📂 Recent recordings:"
                    ls -1t "$WAVS_DIR"/*.wav 2>/dev/null | head -5 | while read file; do
                        filename=$(basename "$file")
                        size=$(stat -c%s "$file" 2>/dev/null || echo "0")
                        echo "   $filename (${size} bytes)"
                    done
                fi
            else
                echo "📁 Recordings directory: ❌ Not found"
                echo "💡 Will be created when you start recording"
            fi
            
            echo ""
            echo "🎯 Target: 50 Korean phrases for TTS training"
            echo "📍 Location: $WAVS_DIR"
            echo ""
            ;;
        4)
            echo ""
            echo "🌐 Getting ngrok tunnel information..."
            
            # Check if ngrok is running
            if pgrep -f "ngrok.*8206" > /dev/null; then
                echo "✅ Ngrok tunnel is active"
                
                # Try to get the public URL
                ngrok_url=$(curl -s http://localhost:4040/api/tunnels 2>/dev/null | grep -o 'https://[^"]*\.ngrok\.io' | head -1)
                
                if [ -n "$ngrok_url" ]; then
                    echo "🔗 Public URL: $ngrok_url"
                    echo "🎤 Voice interface: $ngrok_url/voice"
                    echo ""
                    echo "💡 You can access your voice interface from any device!"
                    echo "📱 Share this URL for remote recording"
                else
                    echo "⚠️  Could not retrieve ngrok URL"
                    echo "🔍 Check ngrok dashboard at: http://localhost:4040"
                fi
            else
                echo "❌ Ngrok tunnel not running"
                echo "💡 Your voice interface is only available locally at:"
                echo "   http://localhost:8206/voice"
            fi
            echo ""
            ;;
        5)
            echo "👋 Goodbye!"
            exit 0
            ;;
        *)
            echo "Invalid choice. Please enter 1, 2, 3, 4, or 5."
            ;;
    esac
done
