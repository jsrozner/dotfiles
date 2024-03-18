temp_dir="$HOME/.temp"

# This will wrap a command with a confirmation dialog
# args:
# - cmd=$1  # the actual cmd to run
# - cmd_warning=$2  # the warning prompt
# - expiry=$3 # time in seconds before reprompt
_wrap_cmd_with_time_expiry() {
  if [ $# -lt 3 ]; then
    echo "Error: Three args required (and pass additional) to wrap_cmd_with_time_expiry"
    return 1
  fi

  # parse args
  cmd=$1  # the actual cmd to run
  cmd_warning=$2  # the warning prompt
  expiry=$3 # time in seconds before reprompt

  shift 3

  if [[ ! -d "$temp_dir" ]]; then
    echo "$temp_dir did not exist; creating"
    mkdir "$temp_dir"
  fi

  temp_file="$temp_dir/${cmd}_expiry.tmp"

  # Check if temp file exists and is not older than 5 minutes
  if [[ ! -f "$temp_file" ]] || [[ $(date +%s) -gt $(($(cat "$temp_file") + expiry)) ]]; then
      echo -n "$cmd_warning (yes/no): "
      read response
      if [[ $response =~ ^[Yy](es)?$ ]]; then
          date +%s > "$temp_file" # Update the temp file timestamp
      else
          return 1
      fi
  fi

  # env better than which since it just gets the command and then executes it (torun="$(which "$cmd")")
  # todo: compare command
  env "$cmd" "$@"
}