go install github.com/catilac/plistwatch@latest

# run after reinstalling everything via brew
# installs cargo and rust
# but note that this might modify .profile, .bash_profile, .bashrc, .zshenv
rustup-init

# todo
# run scripts_setup for launchd

# todo
# check for any new files / dirs added to $HOME
# check for any new launch scripts that have been added

# todo?
#To install useful keybindings and fuzzy completion:                       │omz () {
  #/opt/homebrew/opt/fzf/install
  # todo: also see other brew post-install info

# todo -> for zsh font installation; see also readme
git clone https://github.com/powerline/fonts
cd fonts && ./install.sh
rm -rf fonts