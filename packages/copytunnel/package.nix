{ writeShellApplication
, copyparty
, cloudflared
, coreutils
, gnugrep
}:

writeShellApplication {
  name = "copytunnel"; # Updated name here

  runtimeInputs = [ copyparty cloudflared coreutils gnugrep ];

  text = ''
    PORT="''${PORT:-3923}"
    TARGET_DIR="''${1:-.}"
    LOGFILE=$(mktemp)

    echo "Starting copyparty on port $PORT for directory: $(realpath "$TARGET_DIR")"

    copyparty -q -p "$PORT" -v "$TARGET_DIR::r" &
    COPYPARTY_PID=$!

    echo "Requesting Cloudflare Quick Tunnel..."
    cloudflared tunnel --url "http://localhost:$PORT" > /dev/null 2> "$LOGFILE" &
    CLOUDFLARED_PID=$!

    cleanup() {
        echo -e "\nShutting down tunnel and file server..."
        kill $COPYPARTY_PID 2>/dev/null || true
        kill $CLOUDFLARED_PID 2>/dev/null || true
        rm -f "$LOGFILE"
        exit 0
    }
    trap cleanup SIGINT SIGTERM EXIT

    echo "Waiting for URL allocation..."
    while true; do
        if grep -q "trycloudflare.com" "$LOGFILE"; then
            URL=$(grep -o 'https://[a-zA-Z0-9-]*\.trycloudflare\.com' "$LOGFILE" | head -n 1)
            echo -e "\n========================================================"
            echo -e "🚀 Temporary Share URL: $URL"
            echo -e "========================================================\n"
            break
        fi
        sleep 0.5
    done

    echo "Press Ctrl+C to stop sharing."
    wait $COPYPARTY_PID $CLOUDFLARED_PID
  '';
}
