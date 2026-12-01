#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work=$(mktemp -d)
trap 'rm -r -- "$work"' EXIT
cd "$work"
mkdir bin bundle remote manifests
export PATH="$work/bin:$PATH" RUNNER_TEMP="$work" MOCK_REMOTE="$work/remote"
export RELEASE_VERSION=7.3.6 RELEASE_REVISION=1 GH_REPO=example/arch-sheng
export GITHUB_STEP_SUMMARY="$work/summary"
printf 'Release notes\n' > remote/notes
cat > bin/gh <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
case "$1 $2" in
  'release upload')
    shift 3
    cp -- "${@:1:$#-1}" "$MOCK_REMOTE" ;;
  'release view')
    case "$5" in
      databaseId) echo 42 ;;
      body) cat "$MOCK_REMOTE/notes" ;;
      assets) (cd "$MOCK_REMOTE" && printf '%s\n' SHA256SUMS flash-*) ;;
      *) exit 2 ;;
    esac ;;
  'api --paginate')
    (cd "$MOCK_REMOTE" && sha256sum -- SHA256SUMS flash-*) ;;
  'release edit')
    case "$4" in
      --notes-file) cp -- "$5" "$MOCK_REMOTE/notes" ;;
      --draft=false) echo published >> "$MOCK_REMOTE/published" ;;
      *) exit 2 ;;
    esac ;;
  *) exit 2 ;;
esac
MOCK
chmod +x bin/gh

for layout in userdata linux; do
  printf boot > "bundle/uboot-$layout.img"
  for profile in tty gnome kde plasma-mobile niri denial denial-mobile; do
    root="rootfs-$layout-$profile.img"
    head -c 32768 /dev/zero > "bundle/$root"
    (cd bundle && sha256sum -- "uboot-$layout.img" "$root" > SHA256SUMS)
    if [[ $profile == gnome ]]; then
      ZIP_SPLIT_THRESHOLD=1 ZIP_PART_SIZE=256 bash "$repo_root/scripts/ci-release-images" upload "$layout" "$profile"
      cat remote/flash-"$layout"-gnome.zip.part-* > rejoined.zip
      cmp "bundle/flash-$layout-gnome.zip" rejoined.zip
      unzip -tq rejoined.zip
    else
      bash "$repo_root/scripts/ci-release-images" upload "$layout" "$profile"
      unzip -tq "remote/flash-$layout-$profile.zip"
    fi
    directory="manifests/release-sums-flash-$layout-$profile"
    mkdir "$directory"
    cp release-sums/SHA256SUMS "$directory"
  done
done

bash "$repo_root/scripts/ci-release-images" publish manifests
grep -Fq '/flash-userdata-tty.zip)' remote/notes
grep -Fq '/flash-linux-gnome.zip.part-001)' remote/notes
grep -Fq '/SHA256SUMS)' remote/notes
bash "$repo_root/scripts/ci-release-downloads" sheng-7.3.6-r1
test "$(grep -Fc '<!-- flash-downloads:start -->' remote/notes)" -eq 1
printf changed >> remote/flash-linux-tty.zip
if bash "$repo_root/scripts/ci-release-images" publish manifests; then
  echo 'A mismatched asset digest should block publication.' >&2
  exit 1
fi
test "$(wc -l < remote/published)" -eq 1
