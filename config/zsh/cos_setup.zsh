# Auto-starts the COS VPN/tunnel (see ~/projects/gli/cos-gli) if it isn't
# already up. Actual logic lives in the `cos` bin; this just checks status.
if command -v cos >/dev/null 2>&1; then
    cos status
    echo "VPN/tunnel is not running."
fi
