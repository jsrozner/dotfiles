# compose an obsidian vim from normal defaults + specifics for obsidian vim
obsidian_vim_file=`pwd`/vimrc.obsidian.synth

cat `pwd`/vimrc.sym > $obsidian_vim_file
cat `pwd`/vim.obsidian/obsidian_vim_cmds.txt >> $obsidian_vim_file

echo composed obsidian vim file
