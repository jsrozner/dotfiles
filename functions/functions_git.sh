git_mv_local_and_remote() {
    if [ "$#" -ne 2 ]; then
      echo "Error: The function expects 2 arguments: <old-name> <new-name>"
      return 1
    fi

    # todo: use trap; this will not unset if we return early
    set -x

    git branch --move "$1" "$2" || return 1
    git checkout "$2" || return 1
    git push origin -u "$2" || return 1 # set upstream
    git push origin --delete "$1"  || return 1

    set +x
}

git_checkpoint() {
  # Argument 1: Temporary checkpointing branch name
  TEMP_BRANCH=$1
  # Argument 2: Commit message
  COMMIT_MSG=$2

  echo "Checkpointing to ${TEMP_BRANCH}"

  # Save the name of the original branch for later use
  ORIGINAL_BRANCH=$(git symbolic-ref --short HEAD)
  echo "Original branch ${ORIGINAL_BRANCH}"

  # Step 0: Stash current changes
  git stash

  # Step 1: Check if the branch exists and checkout
  git rev-parse --verify $TEMP_BRANCH 2>/dev/null
  if [ $? == 0 ]; then
    echo "Branch exists, checking out"
    git checkout $TEMP_BRANCH
  else
    echo "Branch did not exist, creating"
    git checkout -b $TEMP_BRANCH
  fi

  # Step 2: Stash apply and commit changes to temporary branch
  git stash apply
  git add -u
  git commit -m "$COMMIT_MSG"

  # Step 3: Return to the original branch
  git checkout $ORIGINAL_BRANCH

  # Step 4: Stash pop to re-apply the stashed changes to the original branch
  git stash pop

  echo "Checkpointing completed successfully."
}
