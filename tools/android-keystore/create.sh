#!/usr/bin/env bash
# Create an Android release keystore and a base64 copy for use as a GitHub secret.
# See tools/android-keystore/README.md. Needs keytool (a JDK) and base64.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

read -rp "Keystore file name [release.keystore]: " KEYSTORE_NAME
KEYSTORE_NAME="${KEYSTORE_NAME:-release.keystore}"
KEYSTORE_FILE="${SCRIPT_DIR}/${KEYSTORE_NAME}"

# Only *.keystore files are in the git ignore file, so no other name is allowed.
if [[ "${KEYSTORE_NAME}" != *.keystore || "${KEYSTORE_NAME}" == */* ]]; then
  echo "Error: the file name must end in .keystore and have no folder, for example release.keystore."
  exit 1
fi

# A second key in an old file would be easy to miss, and losing the old file loses the app.
if [[ -e "${KEYSTORE_FILE}" ]]; then
  echo "Error: ${KEYSTORE_FILE} already exists. Choose another name or move it away first."
  exit 1
fi

read -rp "Key alias [release]: " KEY_ALIAS
KEY_ALIAS=${KEY_ALIAS:-release}

read -rp "Organization name: " ORG_NAME

if [[ -z "${ORG_NAME}" || "${ORG_NAME}" == *[,=+\"\\\<\>\;]* ]]; then
  echo "Error: the organization name cannot be empty or contain , = + \" \\ < > ;"
  exit 1
fi

echo
echo "Creating:"
echo "  File:  ${KEYSTORE_FILE}"
echo "  Alias: ${KEY_ALIAS}"
echo "  Org:   ${ORG_NAME}"
echo

read -rsp "Keystore password (at least 6 characters): " STORE_PASSWORD
echo

# The password goes to keytool through the environment, so it is not shown in the process list.
export STORE_PASSWORD
keytool \
  -genkeypair \
  -v \
  -keystore "${KEYSTORE_FILE}" \
  -alias "${KEY_ALIAS}" \
  -keyalg RSA \
  -keysize 4096 \
  -validity 10000 \
  -storepass:env STORE_PASSWORD \
  -keypass:env STORE_PASSWORD \
  -dname "CN=${ORG_NAME}"

echo
echo "Created ${KEYSTORE_FILE}"

BASE64_FILE="${KEYSTORE_FILE}.base64"
# "base64 -w 0" is not available on macOS, so remove the line breaks with tr.
base64 < "${KEYSTORE_FILE}" | tr -d '\n' > "${BASE64_FILE}"

echo
echo "Created base64 file:"
echo "  ${BASE64_FILE}"

echo
echo "Remember:"
echo "  - Do not commit ${KEYSTORE_FILE}"
echo "  - Do not commit ${BASE64_FILE}"
echo "  - Back up the keystore. Without it you cannot update an app you published with it."

echo
echo "GitHub environment secrets (Settings > Environments > release):"
echo "  ANDROID_KEYSTORE_BASE64=<contents of ${BASE64_FILE}>"
echo "  ANDROID_KEYSTORE_ALIAS=${KEY_ALIAS}"
echo "  ANDROID_KEYSTORE_PASSWORD=<your password>"
