#!/bin/bash
set -euo pipefail

# System settings. Each one changes only if it does not have the wanted value.

# Lets the current user open psql and create databases without the postgres user
create_postgres_user() {
  local user exists
  user="$(id -un)"

  if ! exists="$(cd / && sudo -u postgres psql -tAc "SELECT 1 FROM pg_roles WHERE rolname = '$user'")"; then
    echo "⚠️ PostgreSQL is not running, so its user was not checked"
    return
  fi

  if [ "$exists" != "1" ]; then
    (cd / && sudo -u postgres createuser --superuser "$user")
    echo "Created the PostgreSQL user $user"
  fi
}

# Uses Caps Lock as Ctrl and keeps any other keyboard option
set_caps_lock_as_ctrl() {
  local schema="org.gnome.desktop.input-sources" options
  options="$(gsettings get "$schema" xkb-options)"

  case "$options" in
    *"'ctrl:nocaps'"*) return ;;
    "@as []" | "[]") options="['ctrl:nocaps']" ;;
    *) options="${options%]}, 'ctrl:nocaps']" ;;
  esac

  gsettings set "$schema" xkb-options "$options"
  echo "Caps Lock now works as Ctrl"
}

# Keeps the machine reachable over SSH when nobody is using it
disable_automatic_suspend() {
  local schema="org.gnome.settings-daemon.plugins.power" key="sleep-inactive-ac-type"

  if [ "$(gsettings get "$schema" "$key")" != "'nothing'" ]; then
    gsettings set "$schema" "$key" nothing
    echo "Disabled automatic suspend while plugged in"
  fi
}

create_postgres_user

# These settings belong to the desktop session, so they cannot change over SSH
if [ -n "${XDG_CURRENT_DESKTOP:-}" ]; then
  set_caps_lock_as_ctrl
  disable_automatic_suspend
else
  echo "⚠️ No desktop session. Run settings.sh from the desktop to change the keyboard and suspend settings"
fi
