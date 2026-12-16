#!/usr/bin/env bash
# build-fsh.sh — compile the FSH fixtures into a snapshot-bearing StructureDefinition
#
# SUSHI expands the snapshot itself (--snapshot), so this needs neither the HL7
# IG Publisher nor an IG template, whose scripts would run on the build machine.
#
# Copies the fluent-patient profile to test/fsh/generated-sd.json and prints
# MEDPLUM_TEST_PROFILE_SD=<path>. If GITHUB_ENV is set the variable is also
# appended there for subsequent steps.
#
# Usage: ./scripts/build-fsh.sh   (needs Node.js and jq)
set -euo pipefail

SUSHI_VERSION="fsh-sushi@3.16.3"
FSH_DIR="test/fsh"
GENERATED_SD_DEST="${FSH_DIR}/generated-sd.json"
SD_PATH="${FSH_DIR}/fsh-generated/resources/StructureDefinition-fluent-patient.json"

log() { echo "[build-fsh] $*"; }
die() { echo "[build-fsh] ERROR: $*" >&2; exit 1; }

log "Running ${SUSHI_VERSION} on ${FSH_DIR}/ ..."
npx --yes "${SUSHI_VERSION}" build "${FSH_DIR}" --snapshot

[[ -f "${SD_PATH}" ]] || die "SUSHI did not write ${SD_PATH}"
element_count=$(jq '.snapshot.element | length' "${SD_PATH}")
[[ "${element_count}" -gt 0 ]] || die "${SD_PATH} has no snapshot.element"

cp "${SD_PATH}" "${GENERATED_SD_DEST}"
log "Copied SD (${element_count} snapshot elements) to: ${GENERATED_SD_DEST}"

EXPORT_VAL="MEDPLUM_TEST_PROFILE_SD=${PWD}/${GENERATED_SD_DEST}"
echo "${EXPORT_VAL}"
if [[ -n "${GITHUB_ENV:-}" ]]; then
  echo "${EXPORT_VAL}" >> "${GITHUB_ENV}"
  log "Exported to GITHUB_ENV"
fi
