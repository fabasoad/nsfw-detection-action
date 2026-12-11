#!/usr/bin/env sh

SCRIPT_PATH=$(realpath "$0")
PROVIDERS_DIR_PATH=$(dirname "$SCRIPT_PATH")
SRC_DIR_PATH=$(dirname "$PROVIDERS_DIR_PATH")
LIB_DIR_PATH="${SRC_DIR_PATH}/lib"

. "${SRC_DIR_PATH}/compare-with-threshold.sh"
. "${LIB_DIR_PATH}/logging.sh"

main() {
  # Clarifai's public NSFW model. Since 2025-06-11 public models are
  # accessed with a Personal Access Token and the model owner's user/app
  # ids ("clarifai"/"main") in the URL.
  url="https://api.clarifai.com/v2/users/clarifai/apps/main"
  url="${url}/models/e9576d86d2004ed1a38ba0cf39ecb4b1/outputs"
  files="${1}"
  type="${2}"
  api_key="${3}"
  threshold="${4}"

  for file_path in ${files}; do
    log_debug "Classifying ${type} ${file_path}..."
    # The image is sent as a base64 encoded string in a JSON body.
    # The body is streamed to curl via stdin ("--data-binary @-") instead
    # of a command line argument, because a base64 encoded image can
    # exceed the maximum length of a single command line argument.
    response=$(
      {
        printf '%s' '{"inputs":[{"data":{"image":{"base64":"'
        base64 <"${file_path}" | tr -d '\n'
        printf '%s' '"}}}]}'
      } | curl -s \
        -X POST "${url}" \
        --header "Content-Type: application/json" \
        --header "Authorization: Key ${api_key}" \
        --data-binary @-
    )
    score=$(echo "${response}" | jq -r \
      '.outputs[0].data.concepts[]?
       | select(.name == "nsfw") | .value // empty' 2>/dev/null)
    if [ -n "${score}" ]; then
      compare_with_threshold "${score}" "${threshold}" "${file_path}"
    else
      msg="There was a problem during ${file_path} file classification."
      reason=$(echo "${response}" | jq -r \
        '.status.description // .status.details // empty' 2>/dev/null)
      if [ -n "${reason}" ]; then
        msg="${msg} Reason: ${reason}"
      fi
      log_warning "${msg}"
    fi
  done
}

main "$@"
