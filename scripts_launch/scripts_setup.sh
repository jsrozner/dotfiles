# to add a new job
# - create a new plist file
# - add a new link to the executable in bin folder
# - actually run the script to make sure it works
# - verify that job is loaded - add to all_plist_jobs.txt
# verify
# - logs are put in /home/.rozner/.logs

function link_if_not_linked_and_make_executable {
  local src_file=$1
  local tgt_sym=$2
  ln -s -f "$src_file" "$tgt_sym"
  chmod +x "$src_file"
}

function is_job_loaded {
    local job_label=$1
    if ! launchctl list | grep -q "$job_label"; then
        echo "$job_label is not loaded; investigate"
        return 1
    fi
}

# verify logging dirs are present
mkdir -p /Users/jsrozner/.rozner/.logs
# todo: verify this is all that is needed
chmod u+x /Users/jsrozner/.rozner/.logs

# link any scripts
# todo: think about how to do this more programmatically
link_if_not_linked_and_make_executable /Users/jsrozner/docs_local/_programming/2024\ autobackup/run.sh /Users/jsrozner/.dotfiles/scripts_launch/bin/autobackup.sh
link_if_not_linked_and_make_executable /Users/jsrozner/.dotfiles/scripts/launchd/prog_environ_backup.sh /Users/jsrozner/.dotfiles/scripts_launch/bin/prog_environ_backup.sh

# load the plist files if not loaded
for f in /Users/jsrozner/.dotfiles/scripts_launch/plists/*.plist
do
  echo loading plist file "$f"
  plutil "$f" || echo "plist file invalid"
  # todo: we should abort here if invalid
  # unload and then reload
  echo "copying to launch agents"
  cp -f "$f" /Users/jsrozner/Library/LaunchAgents/
  pref_file="/Users/jsrozner/Library/LaunchAgents/$(basename "$f")"
  echo "unloading and then loading ${pref_file}"
  launchctl unload "$pref_file"   # could fail but we do not care
  launchctl load "$pref_file" || echo unable to load "$pref_file"
  echo ""
done

# check all jobs loaded
echo "checking all jobs are loaded"
while IFS= read -r line; do
    # Skip lines that start with #
    if [[ $line =~ ^# ]]; then
        continue
    fi
    is_job_loaded "$line"
done < "$(dirname "$0")/all_plist_jobs.txt"
