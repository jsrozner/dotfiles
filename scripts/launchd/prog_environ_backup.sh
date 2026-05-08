#!/bin/bash

backup_dir_base="/Users/jsrozner/.dotfiles/autobackup/"

# todo: we should just load as if we were running an actual shell
#omz=""

# brew
brew="/opt/homebrew/bin/brew"
$brew update
$brew upgrade
$brew cleanup
$brew bundle dump --force --describe --file="${backup_dir_base}/brewfiles/brewfile.txt"

# todo
# omz
#omz update

#### conda ---------
# Loop through each conda environment
conda="/opt/homebrew/Caskroom/miniconda/base/bin/conda"
for env in $($conda env list | awk '{print $1}' | grep -v '#')
do
    echo "Exporting $env"
    $conda env export -n "$env" > "${backup_dir_base}/conda_envs/${env}.yml"
done
#### ---- end conda

# app list
# todo: note that this will find only only *.app and no other file types
# /Applications also includes the apps in /System/Applications. see https://eclecticlight.co/2019/10/11/macos-catalina-boot-volume-layout-revised-for-10-15-release/
app_dirs=(
  "/Applications"
  "/System/Applications"
  "/Users/jsrozner/Applications"
)
find "${app_dirs[@]}" -type d -name "*.app" -prune |sort --ignore-case > "${backup_dir_base}/applist/applist.txt"
