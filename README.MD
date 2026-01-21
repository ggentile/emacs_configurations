## My emacs configuration

In order to work it well, I need to also make the following steps:

`sudo apt update`

`sudo apt install emacs`

`sudo apt install build-essential git`

#Install language servers and tools
`sudo apt install ripgrep fd-find`

#Install Python tools
`sudo apt install python3-pip python3-venv`
`pip3 install --user python-lsp-server[all] black ruff`

#Install Node.js for JavaScript/TypeScript (use NodeSource for latest)
`curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
sudo apt install -y nodejs`

#Install TypeScript language server
`sudo npm install -g typescript typescript-language-server prettier`

#Install Go (if not already installed)
`sudo apt install golang-go`
`go install golang.org/x/tools/gopls@latest`

#Install clangd for C/C++
`sudo apt install clangd clang-format`

#Make sure Go binaries are in PATH
`echo 'export PATH=$PATH:$HOME/go/bin' >> ~/.bashrc`
`source ~/.bashrc`


## Emacs configutations

#Backup existing config (if any)
`mv ~/.emacs.d ~/.emacs.d.backup 2>/dev/null || true`
`mv ~/.emacs ~/.emacs.backup 2>/dev/null || true`

#Create Emacs directory
`mkdir -p ~/.emacs.d`

#Copy the init.el from the artifact to ~/.emacs.d/init.el
#(Use your preferred method: nano, vim, or copy-paste)
`nano ~/.emacs.d/init.el`
#Paste the configuration and save (Ctrl+O, Enter, Ctrl+X)
