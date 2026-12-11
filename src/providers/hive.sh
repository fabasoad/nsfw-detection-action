#!/usr/bin/env sh

SCRIPT_PATH=$(realpath "$0")
PROVIDERS_DIR_PATH=$(dirname "$SCRIPT_PATH")
SRC_DIR_PATH=$(dirname "$PROVIDERS_DIR_PATH")
LIB_DIR_PATH="${SRC_DIR_PATH}/lib"

. "${SRC_DIR_PATH}/compare-with-threshold.sh"
. "${LIB_DIR_PATH}/logging.sh"

main() {
  url="https://api.thehive.ai/api/v2/task/sync"
  files="${1}"
  type="${2}"
  api_key="${3}"
  threshold="${4}"

  for file_path in ${files}; do
    log_debug "Classifying ${type} ${file_path}..."
    response=$(curl -s \
      -X POST "${url}" \
      --header "Authorization: Token ${api_key}" \
      -F "media=@${file_path}")
    # The score is the maximum of the "general_nsfw" and
    # "general_suggestive" class scores of the NSFW head, the same way
    # other providers include their suggestive/erotica score.
    score=$(echo "${response}" | jq -r \
      '(.output[0].classes
        // .status[0].response.output[0].classes // empty) as $classes
       | [$classes[]
          | select(.class == "general_nsfw"
                   or .class == "general_suggestive")
          | .score]
       | if length == 0 then empty else max end' 2>/dev/null)
    if [ -n "${score}" ]; then
      compare_with_threshold "${score}" "${threshold}" "${file_path}"
    else
      msg="There was a problem during ${file_path} file classification."
      reason=$(echo "${response}" | jq -r \
        '.message // .error // empty' 2>/dev/null)
      if [ -n "${reason}" ]; then
        msg="${msg} Reason: ${reason}"
      fi
      log_warning "${msg}"
    fi
  done
}

main "$@"
