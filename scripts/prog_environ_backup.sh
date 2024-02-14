#!/bin/bash


backup_dir_base="/Users/jsrozner/.dotfiles/autobackup/"

# todo: we should just load as if we were running an actual shell
brew="/opt/homebrew/bin/brew"
#omz=""
conda="/opt/homebrew/Caskroom/miniconda/base/bin/conda"

# brew
$brew update
$brew upgrade
$brew cleanup
$brew bundle dump --force --describe --file="${backup_dir_base}/brewfile.txt"

# todo
# omz
#omz update

#### conda ---------
# Loop through each conda environment
for env in $(conda env list | awk '{print $1}' | grep -v '#')
do
#    echo "Exporting $env"
    conda env export -n "$env" > "${backup_dir_base}/conda_envs/${env}.yml"
done
#### ---- end conda