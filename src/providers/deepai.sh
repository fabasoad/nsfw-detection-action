#!/usr/bin/env sh

SCRIPT_PATH=$(realpath "$0")
PROVIDERS_DIR_PATH=$(dirname "$SCRIPT_PATH")
SRC_DIR_PATH=$(dirname "$PROVIDERS_DIR_PATH")
LIB_DIR_PATH="${SRC_DIR_PATH}/lib"

. "${SRC_DIR_PATH}/compare-with-threshold.sh"
. "${LIB_DIR_PATH}/logging.sh"

main() {
  url="https://api.deepai.org/api/nsfw-detector"
  files="${1}"
  type="${2}"
  api_key="${3}"
  threshold="${4}"

  for file_path in ${files}; do
    log_debug "Classifying ${type} ${file_path}..."
    response=$(curl -s \
      -X POST "${url}" \
      --header "api-key: ${api_key}" \
      -F "image=@${file_path}")
    score=$(echo "${response}" | jq -r '.output.nsfw_score // empty' \
      2>/dev/null)
    if [ -n "${score}" ]; then
      compare_with_threshold "${score}" "${threshold}" "${file_path}"
    else
      msg="There was a problem during ${file_path} file classification."
      reason=$(echo "${response}" | jq -r '.err // .error // empty' \
        2>/dev/null)
      if [ -n "${reason}" ]; then
        msg="${msg} Reason: ${reason}"
      fi
      log_warning "${msg}"
    fi
  done
}

main "$@"
