#!/usr/bin/env sh

SCRIPT_PATH=$(realpath "$0")
PROVIDERS_DIR_PATH=$(dirname "$SCRIPT_PATH")
SRC_DIR_PATH=$(dirname "$PROVIDERS_DIR_PATH")
LIB_DIR_PATH="${SRC_DIR_PATH}/lib"

. "${SRC_DIR_PATH}/compare-with-threshold.sh"
. "${LIB_DIR_PATH}/logging.sh"

# Classifies one file with the Imagga Adult Content Detection categorizer.
# Local files cannot be classified directly, so the file is uploaded first
# and then classified by its upload id. The score is the maximum of the
# "explicit" and "suggestive" category confidences converted from percent
# to the 0-1 range. Categories with confidence below 0.5% are omitted from
# the response, so a missing category means a score of 0.
# Parameters:
# 1. (Required) File path to classify.
# 2. (Required) Imagga API key.
# 3. (Required) Imagga API secret.
# Prints the score to stdout, or nothing if classification failed.
classify() {
  upload_response=$(curl -s \
    -u "${2}:${3}" \
    -F "image=@${1}" \
    "https://api.imagga.com/v2/uploads")
  upload_id=$(echo "${upload_response}" | jq -r \
    '.result.upload_id // empty' 2>/dev/null)
  if [ -z "${upload_id}" ]; then
    echo "${upload_response}" | jq -r '.status.text // empty' >&2 2>/dev/null
    return
  fi
  response=$(curl -s \
    -u "${2}:${3}" \
    "https://api.imagga.com/v2/categories/adult_content?image_upload_id=${upload_id}")
  score=$(echo "${response}" | jq -r \
    'if .status.type == "success"
       and (.result.categories | type == "array")
     then [.result.categories[]
           | select((.name.en // .name) as $name
                    | ["explicit", "suggestive"] | index($name))
           | .confidence]
          | if length == 0 then 0 else max / 100 end
     else empty end' 2>/dev/null)
  if [ -z "${score}" ]; then
    echo "${response}" | jq -r '.status.text // empty' >&2 2>/dev/null
    return
  fi
  echo "${score}"
}

main() {
  files="${1}"
  type="${2}"
  api_key="${3}"
  threshold="${4}"

  imagga_api_key=$(echo "${api_key}" | cut -d ',' -f 1)
  imagga_api_secret=$(echo "${api_key}" | cut -d ',' -f 2)

  for file_path in ${files}; do
    log_debug "Classifying ${type} ${file_path}..."
    reason_file=$(mktemp)
    score=$(classify "${file_path}" "${imagga_api_key}" \
      "${imagga_api_secret}" 2>"${reason_file}")
    if [ -n "${score}" ]; then
      compare_with_threshold "${score}" "${threshold}" "${file_path}"
    else
      msg="There was a problem during ${file_path} file classification."
      reason=$(cat "${reason_file}")
      if [ -n "${reason}" ]; then
        msg="${msg} Reason: ${reason}"
      fi
      log_warning "${msg}"
    fi
    rm -f "${reason_file}"
  done
}

main "$@"
