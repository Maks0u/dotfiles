if [[ -d "/opt/hurl" ]]; then
    export PATH=/opt/hurl/active/bin:$PATH
    source /opt/hurl/active/completions/_hurl
    source /opt/hurl/active/completions/_hurlfmt
fi
