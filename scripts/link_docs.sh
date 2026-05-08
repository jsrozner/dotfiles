# execute this with the active shell, e.g. `bash...`

target_dir="$HOME/docs_all"
[[ -d "$target_dir" ]] || (echo "making dir $target_dir"; mkdir "$target_dir")

# two valid google drive locations
# [[ -d "$HOME/Google Drive" ]] \
#  && gdrive_base="$HOME/Google Drive" \
#  || gdrive_base="$HOME/google_drive"
gdrive_base="$HOME/google_drive"

[[ -d "$gdrive_base" ]] || (echo 'no valid google drive dir'; exit 1)
echo "Will link dirs from $gdrive_base"

# we will link from here
declare -a folders_to_link=("$HOME/docs_local" 
                            "$gdrive_base/_jsrozner_docs")

ct_exists=0                            

# link local and link google drive (2 folders)                            
for i in "${folders_to_link[@]}"
do
  if [[ ! -d "$i" ]]; then
    echo "WARN: $i does not exist skipping"
    continue
  fi

  echo "linking folders in $i"
  for subfolder in "$i"/*
  do
    base=`basename "$subfolder"`
    # if prefixed with _ then we remove the underscore and link subdirs
    # only do one level deep
    if [[ $base == _* ]]; then
      echo "linking subfolders"
      mkdir -p "$target_dir"/${base#_}/
      for f in "$subfolder"/*
      do
        tgt="$target_dir"/${base#_}/`basename "$f"`
        if [[ -e "$tgt" ]]; then
          ((ct_exists++))
          continue
        fi
        echo "   linking" "$f" to "$tgt" 
        ln -s "$f" "$tgt"
      done
    
    # otherwise just link the folder
    else
        tgt="$target_dir/$base"
        if [[ -e "$tgt" ]]; then
          ((ct_exists++))
          continue
        fi
      echo "linking will link $subfolder to $tgt"
      ln -s "$subfolder" "$tgt"
    fi
  done
done

echo "pre-existing, not relinked: $ct_exists"
