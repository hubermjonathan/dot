link .gitconfig ~/.gitconfig
link .gitignore ~/.gitignore
formula git gh
provision gh-auth 'gh auth status >/dev/null 2>&1 || gh auth login --git-protocol ssh --web' 'gh auth status'
provision github-host-keys 'ssh-keygen -F github.com >/dev/null || gh api meta --jq ".ssh_keys[] | \"github.com \" + ." >> ~/.ssh/known_hosts' 'ssh-keygen -F github.com >/dev/null'
