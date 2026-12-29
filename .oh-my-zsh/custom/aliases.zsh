alias aws='snap run aws-cli.aws'
alias commit='git commit --message'
alias gemini='agy'
alias grep='grep --color=auto --ignore-case'
alias gsl='git stash list --format="%h %gd: %gs"'
alias nn='sudo netstat -antupe'
alias rg='rg --smart-case'
alias uu='sudo ufw status numbered'
alias vimrc='vim ~/.vimrc'
alias zshrc='vim ~/.zshrc'

alias pdfmerge='gs -dSAFER -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dPDFSETTINGS=/default -sOutputFile=out.pdf "$@"'
pdfsplit() {
    input=$1
    shift
    pageList=$@
    gs -dSAFER -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dPDFSETTINGS=/default -sOutputFile=out.pdf -sPageList="${pageList}" "${input}"
}

length() {
    local str="${1}"
    echo "${#str}"
}
