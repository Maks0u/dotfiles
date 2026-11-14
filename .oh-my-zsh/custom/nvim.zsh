if [[ -d "/opt/nvim" ]]; then
    export PATH=/opt/nvim/active/bin:$PATH
    alias svim='EDITOR=/opt/nvim/active/bin/nvim sudo -e'
    alias vimrc='nvim ~/.vimrc'
    alias zshrc='nvim ~/.zshrc'
fi
