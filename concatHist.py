import fcntl
import glob
import os
import typing
from datetime import datetime
from pathlib import Path
from typing import List

DEBUG=True
def debug_print(*args):
    if DEBUG:
        print(*args)


# Define the file path
root_dir: Path = Path("/Users/jsrozner/.bash_history.d")
# root_dir: Path = Path("/Users/jsrozner/.bash_history.d/debug")
fullHistFile: Path = Path.joinpath(root_dir, "all_history") # will be at top
individualHistFilePattern = f"{root_dir}/bash_history_*"
#infoFile: Path = Path.joinpath(root_dir, ".concatHistInfo")    # decided just to use the hist file

def main():
    # make sure we have the lock file
    # the lockfile is used to prevent multiple processes from accessing the allHistFile simultaneously
    if not os.path.exists(fullHistFile):
        # Create an empty file (touch it)
        open(fullHistFile, 'w').close()
        debug_print(f"File '{fullHistFile}' did not exist and has been created.")

    with open(fullHistFile, 'r') as histFile:
        try:
            # todo: what if it blocks?
            # locks for access to bash hist file
            fcntl.flock(histFile, fcntl.LOCK_EX)

            # concat history
            lastTimeStamp = get_last_timestamp_in_hist_file(histFile)
            debug_print(f"Last timestamp was f{int(lastTimeStamp.timestamp())}")
            new_hist_lines = get_sorted_new_hist_for_info_file(lastTimeStamp)
            debug_print(new_hist_lines)
            debug_print(f"{len(new_hist_lines)} new lines to consider")
            append_new_history_to_hist_file(new_hist_lines)   # will reopen histFile in append mode

        finally:
            # Release the lock when done
            fcntl.flock(histFile, fcntl.LOCK_UN)

# utils
def get_last_timestamp_in_hist_file(file: typing.TextIO) -> datetime:
    ret_val = None
    try:
        last_line = file.readlines()[-1].strip()
        timestamp_last_line = parse_time_stamp_from_bash_hist_file_line(last_line)
        ret_val = timestamp_last_line
    except Exception as e:
        debug_print("Unable to parse from all history file. Return jan 1 2000")

    if not ret_val:
        ret_val = datetime(2000,1,1)

    return ret_val

def parse_time_stamp_from_bash_hist_file_line(line: str) -> datetime:
    timestamp_str = line.split(';')[0].split(':')[1].strip()
    return datetime.fromtimestamp(int(timestamp_str))


def append_new_history_to_hist_file(newHist: List[str]):
    allLines: List[str] = []
    with open(fullHistFile, 'r', encoding="utf-8") as f:
        origLines = [line.strip('"\n') for line in f]

    # might be unnecessary, but remove any empty lines
    allLines.extend([line for line in origLines if line])
    allLines.extend([line for line in newHist if line])

    cmd_to_most_recent_timestamp: typing.Dict[str, str] = {}
    # parse the lines
    for l in allLines:
        # debug_print(l)
        split = l.split(";", 1)
        if len(split) != 2:
            # debug_print(f"invalid line: {l}")
            continue
        timestamp, cmd = split
        existing_timestamp = cmd_to_most_recent_timestamp.get(cmd)
        if not existing_timestamp:
            # insert if not existing
            cmd_to_most_recent_timestamp[cmd] = timestamp
        else:
            # insert if newer
            if timestamp > existing_timestamp:
                cmd_to_most_recent_timestamp[cmd] = timestamp

    # bring back together; sort by timestamp
    all_lines_deduped = sorted([";".join([v, k]) for k, v in cmd_to_most_recent_timestamp.items()], reverse=True)

    debug_print(f"will write {len(all_lines_deduped)} hist lines")
    with open(fullHistFile, 'w', encoding="utf-8") as f:
        for l in all_lines_deduped:
            f.write(l + "\n")
        # f.writelines(all_lines_deduped)
        # f.writelines(line for line in newHist if line.strip('"\n').strip())

def filter_files_list_to_those_modified_after(fileList: List[str], modified_after_timestamp: datetime) -> List[str]:
    filteredFiles = []
    for f in fileList:
        # Get the modification timestamp of the file
        modification_time = datetime.fromtimestamp(os.path.getmtime(f))

        # Compare the timestamp with the threshold
        if modification_time > modified_after_timestamp:
            filteredFiles.append(f)
    return filteredFiles

def get_sorted_new_hist_for_info_file(since_timestamp: datetime) -> List[str]:
    histFiles = glob.glob(individualHistFilePattern)
    debug_print(histFiles)
    recentlyModifiedHistFiles = filter_files_list_to_those_modified_after(histFiles, since_timestamp)
    debug_print(recentlyModifiedHistFiles)

    allNewLines : List[str] = []
    for f in recentlyModifiedHistFiles:
        newLines = binary_search_bash_history_file(f, since_timestamp)
        if newLines:
            allNewLines.extend(newLines)
        else:
            # todo: consider deleting if no longer in use - would need to keep a db...
            debug_print(f"{f} is empty file")
    return sorted(allNewLines, reverse=True)


def binary_search_bash_history_file(filename, target_timestamp: datetime):
    with open(filename, 'r') as file:
        lines = [line.strip('"\n').strip() for line in file]


    left = 0
    right = len(lines) - 1
    result = None

    while left <= right:
        mid = left + (right - left) // 2
        line = lines[mid].strip()

        # Extract the timestamp part of the line
        # of the form ": <timestamp>:0;<cmd>"
        try:
            timestamp = parse_time_stamp_from_bash_hist_file_line(line)
        except Exception as e:
            timestamp = None
        if not timestamp:
            debug_print(f"no valid timestamp found in {filename}")
            break

        if timestamp > target_timestamp:
            result = mid
            right = mid - 1
        else:
            left = mid + 1

    if result is not None:
        return lines[result:]
    else:
        return None

if __name__ == "__main__":
    main()
