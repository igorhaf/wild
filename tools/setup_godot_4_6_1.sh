#!/usr/bin/env bash
set -euo pipefail

readonly GODOT_VERSION="4.6.1"
readonly RELEASE_TAG="${GODOT_VERSION}-stable"
readonly RELEASE_BASE="https://github.com/godotengine/godot-builds/releases/download/${RELEASE_TAG}"
readonly GODOT_ARCHIVE="Godot_v${GODOT_VERSION}-stable_linux.x86_64.zip"
readonly TEMPLATE_ARCHIVE="Godot_v${GODOT_VERSION}-stable_export_templates.tpz"
readonly GODOT_BIN="${GODOT_INSTALL_BIN:-${HOME}/.local/bin/godot}"
readonly TEMPLATE_DIR="${GODOT_TEMPLATE_DIR:-${HOME}/.local/share/godot/export_templates/${GODOT_VERSION}.stable}"

temporary_dir="$(mktemp -d)"
trap 'rm -rf "${temporary_dir}"' EXIT

mkdir -p "$(dirname "${GODOT_BIN}")" "${TEMPLATE_DIR}"

if [[ ! -x "${GODOT_BIN}" ]] || ! "${GODOT_BIN}" --version 2>/dev/null | grep -q "^${GODOT_VERSION}\.stable"; then
	printf 'Downloading Godot %s stable editor...\n' "${GODOT_VERSION}"
	curl --fail --location --retry 3 --output "${temporary_dir}/${GODOT_ARCHIVE}" "${RELEASE_BASE}/${GODOT_ARCHIVE}"
	unzip -q -o "${temporary_dir}/${GODOT_ARCHIVE}" -d "${temporary_dir}/godot"
	install -m 0755 "${temporary_dir}/godot/Godot_v${GODOT_VERSION}-stable_linux.x86_64" "${GODOT_BIN}"
fi

if [[ ! -s "${TEMPLATE_DIR}/linux_debug.x86_64" ]]; then
	printf 'Downloading Godot %s Linux export template...\n' "${GODOT_VERSION}"
	curl --fail --location --retry 3 --output "${temporary_dir}/${TEMPLATE_ARCHIVE}" "${RELEASE_BASE}/${TEMPLATE_ARCHIVE}"
	unzip -q -o "${temporary_dir}/${TEMPLATE_ARCHIVE}" \
		"templates/linux_debug.x86_64" \
		"templates/version.txt" \
		-d "${temporary_dir}/templates"
	install -m 0644 "${temporary_dir}/templates/templates/linux_debug.x86_64" "${TEMPLATE_DIR}/linux_debug.x86_64"
	install -m 0644 "${temporary_dir}/templates/templates/version.txt" "${TEMPLATE_DIR}/version.txt"
fi

actual_version="$("${GODOT_BIN}" --version)"
if [[ "${actual_version}" != "${GODOT_VERSION}.stable"* ]]; then
	printf 'Expected Godot %s stable, got %s\n' "${GODOT_VERSION}" "${actual_version}" >&2
	exit 1
fi

printf 'Godot %s stable and Linux/X11 x86_64 debug export template are ready.\n' "${GODOT_VERSION}"
printf 'Executable: %s\n' "${GODOT_BIN}"
printf 'Template: %s/linux_debug.x86_64\n' "${TEMPLATE_DIR}"
