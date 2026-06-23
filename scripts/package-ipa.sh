#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 path/to/App.app path/to/App.ipa" >&2
  exit 64
fi

app_path="$1"
ipa_path="$2"
root_dir="$(pwd)"

if [ ! -d "$app_path" ]; then
  echo "App bundle not found: $app_path" >&2
  exit 66
fi

case "$app_path" in
  *iphonesimulator*)
    echo "Refusing to package simulator build: $app_path" >&2
    exit 65
    ;;
esac

if [ ! -f "$app_path/Info.plist" ]; then
  echo "Info.plist not found inside app bundle: $app_path" >&2
  exit 65
fi

app_name="$(basename "$app_path")"
case "$ipa_path" in
  /*) ipa_abs_path="$ipa_path" ;;
  *) ipa_abs_path="$root_dir/$ipa_path" ;;
esac

work_dir="$(mktemp -d "${TMPDIR:-/tmp}/altstore-ipa.XXXXXX")"
cleanup() {
  rm -rf "$work_dir"
}
trap cleanup EXIT

mkdir -p "$work_dir/Payload"
cp -R "$app_path" "$work_dir/Payload/$app_name"
mkdir -p "$(dirname "$ipa_abs_path")"
rm -f "$ipa_abs_path"

(
  cd "$work_dir"
  COPYFILE_DISABLE=1 zip -qry "$ipa_abs_path" Payload
)

if [ ! -s "$ipa_abs_path" ]; then
  echo "IPA was not created or is empty: $ipa_abs_path" >&2
  exit 70
fi

archive_listing="$(unzip -Z1 "$ipa_abs_path")"
case "$archive_listing" in
  *"Payload/$app_name/Info.plist"*) ;;
  *)
    echo "IPA verification failed: missing Payload/$app_name/Info.plist" >&2
    exit 70
    ;;
esac

echo "Created IPA: $ipa_abs_path"
