# Any new folders or files added need to also be added here, unless they are
# post-fixed with .sym

# todo: (during zsh migration) when running this; removed #!/bin/bash; instead run with "bash"...why?

create_and_verify_symlink() {
    # Check if two arguments are provided
    if [ "$#" -ne 2 ]; then
        echo "Usage: create_and_verify_symlink source target"
        return 1
    fi

    # Create a symbolic link
    ln -s "$1" "$2"

    # Verify the symlink
    local link_info=$(ls -l "$2")
    if ! echo "$link_info" | grep -q -- "-> $1"; then
        echo "SYM LINK FAILED: '$2' does not point to '$1'"
    fi
}

echo $1

cmd="ln -s"
if [[ $1 == "force" ]]; then
  cmd="ln -s -f"
fi

echo Linking files to home directory
echo running with cmd "$cmd (i.e. use force to overwrite links)"
echo

for file in *.sym; do
  if [[ -f $file ]]; then
    $cmd "$(pwd)"/$file ~/.${file%.sym} && echo linked $file
  # avoid copying twice (e.g. tmux.sym/tmux.sym)
  elif [[ -d $file && ! -d ~/.${file%.sym} ]]; then   
    $cmd "$(pwd)"/$file ~/.${file%.sym} && echo linked dir $file
  fi
done


if [[ `whoami` == "jsrozner" ]]; then
  echo
  echo "linking mac specific files"
  # copy other config files
  echo Copying specific config files ...
  echo ...

  echo Symlinking Karabiner dir
  # copy karabiner directory, since single file doesn't work for profile switching
  mkdir ~/.config/    # in case doesn't exist yet
  $cmd `pwd`/other_config/karabiner/ ~/.config

  echo symlinking ssh config
  $cmd `pwd`/other_config/ssh_config ~/.ssh/config

#  if [ -d /Users/jsrozner/google_drive/_jsrozner_docs/local_sync/obsidian ];
#  then
#    echo composing obsidian vim synthetic
#    . `pwd`/vim.obsidian/make_obsidian_vimrc.sh
# todo: we need a config file (in this case, where is obsidian vault dir)
    echo "symlinking vim rc to obsidian (verify, since before we had to copy seemed not to work sometimes)"
    create_and_verify_symlink `pwd`/vimrc.sym /Users/jsrozner/data/app_data_with_sync/obsidian/.vimrc
    create_and_verify_symlink `pwd`/vimrc_obsidian.sym /Users/jsrozner/data/app_data_with_sync/obsidian/.obsidian.vimrc
    create_and_verify_symlink `pwd`/vim_obsidian_js_helpers.js /Users/jsrozner/data/app_data_with_sync/obsidian/.vim_js_helpers.js

    # dev vault for development
    create_and_verify_symlink `pwd`/vimrc.sym /Users/jsrozner/docs_local/_programming/2024\ obsidian/_dev_vault/.vimrc
    create_and_verify_symlink `pwd`/vimrc_obsidian.sym /Users/jsrozner/docs_local/_programming/2024\ obsidian/_dev_vault/.obsidian.vimrc
    create_and_verify_symlink `pwd`/vim_obsidian_js_helpers.js /Users/jsrozner/docs_local/_programming/2024\ obsidian/_dev_vault/.vim_js_helpers.js
#  else
#    echo "no obsidian vault found. will not link vimrc"
#  fi
else
  echo "skipped some links because not on mac"
fi

echo -e "\n\n"
echo If links failed, run with \"force\"
echo
# todo: print this if the docs are not yet linked / verify it somehow
echo Consider also linking docs by running
echo "   bash `pwd`/scripts/link_docs.sh"

echo Done!

# removed
# <removed 6/2017> cp `pwd`/other_config/private.xml ~/Library/Application\ Support/Karabiner/private.xml 

