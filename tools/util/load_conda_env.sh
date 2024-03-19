#!/usr/bin/env bash

_load_conda_env () {
  if [ $# -ne 1 ]; then
    echo "Error: pass one argument" >&2
    return 1
  fi

  source /opt/homebrew/Caskroom/miniconda/base/bin/activate "$1" || echo "conda $1 env not found" >&2
}

_unload_conda_env () {
  # throw away "use conda deactivate" note
  source /opt/homebrew/Caskroom/miniconda/base/bin/deactivate  > /dev/null 2>&1
}
