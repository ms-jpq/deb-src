#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -o pipefail
shopt -s inherit_errexit

VAR="${0%/*}/../var"
BUCKET="s3://${S3_BUCKET:=""}"

S3HOST='s3.ca-west-1.amazonaws.com'
export -- AWS_REGION AWS_ACCESS_KEY AWS_SECRET_KEY
export -- AWS_SHARED_CREDENTIALS_FILE="$HOME/.config/aws/credentials"
S3=(
  "$(realpath -- "$VAR/venv/bin/s3cmd")"
  --no-guess-mime-type
  --no-mime-magic
  --delete-after
  --host "$S3HOST"
  --host-bucket "%(bucket).$S3HOST"
)

case "${1:-""}" in
'' | ls)
  "${S3[@]}" ls --recursive --human-readable-sizes -- "$BUCKET"
  ;;
push)
  env --chdir "$VAR/s3" -- "${S3[@]}" sync --delete-removed --no-preserve -- ./ "$BUCKET"
  ;;
*)
  set -x
  exit 2
  ;;
esac
