#!/usr/bin/env bash
vers=()

if [ -f shared/automated-updates.sh ]; then
  source shared/automated-updates.sh
else
  echo "Check if submodule was loaded; automated-updates.sh is missing"
  exit 1
fi

CURRENT_MAJOR=26
LTS_MAJOR=26

buildParameter () {
  local newVersionString=$1
  case $newVersionString in
    "${CURRENT_MAJOR}".*)
      export builtParam="=current"
      ;;
    "${LTS_MAJOR}".*)
      export builtParam="=lts"
      ;;
    *)
      export builtParam=""
      ;;
  esac
}

# When the current and LTS release lines share a major version, buildParameter
# can only tag a version as current, so this adds a matching lts entry after each
# one. Without it the lts alias, and the cimg/node:lts tag, stop moving forward.
addLtsAliases () {
  local version
  local withLts=()
  for version in "${vers[@]}"; do
    withLts+=( "$version" )
    if [[ $version == "${LTS_MAJOR}".*=current ]]; then
      withLts+=( "${version%=current}=lts" )
    fi
  done
  vers=( "${withLts[@]}" )
}

getNodeVersions() {
  RSS_URL="https://github.com/nodejs/node/tags.atom"
  VERSIONS=$(curl --silent "$RSS_URL" | grep -E '(title)' | tail -n +2 | sed -e 's/^[ \t]*//' | sed -e 's/<title>//' -e 's/<\/title>//')

  for version in $VERSIONS; do
    if [[ $version =~ ^[0-9]+(\.[0-9]+)*$ ]]; then
      generateVersions "$(cut -d "v" -f2 <<< "${version}")"
      # shellcheck disable=SC2154
      # majorMinor is passed down as a variable from generateVersions
      generateSearchTerms "NODE_VERSION" "$majorMinor"/Dockerfile
      # shellcheck disable=SC2154
      # newVersion is passed down as a variable from generateVersions
      buildParameter "$newVersion"
      directoryCheck "$majorMinor" "$SEARCH_TERM" "$builtParam"
      if [[ $(eval echo $?) == 0 ]]; then
        generateVersionString "$newVersion" "$builtParam"
      fi
    fi
  done
}

getNodeVersions
addLtsAliases

if [ -n "${vers[*]}" ]; then
  echo "Included version updates: ${vers[*]}"
  echo "Running release script"
  ./shared/release.sh "${vers[@]}"
else
  echo "No new version updates"
  exit 0
fi
