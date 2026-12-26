#!/usr/bin/env bash

# <xbar.title>OrbStack</xbar.title>
# <xbar.version>v1.0</xbar.version>
# <xbar.desc>Show OrbStack status and start/stop the container runtime</xbar.desc>
# <xbar.dependencies>bash,orbctl,docker</xbar.dependencies>
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>

# Nix installs docker under /run/current-system/sw/bin and Homebrew links orbctl
# into /opt/homebrew/bin; the GUI-launched plugin gets neither on PATH by default.
PATH=/run/current-system/sw/bin:/opt/homebrew/bin:/usr/local/bin:$HOME/.orbstack/bin:$PATH

ORBCTL=$(command -v orbctl)
DOCKER=$(command -v docker)

if [[ -z $ORBCTL ]]; then
  echo "🐳⚠️"
  echo "---"
  echo "orbctl not found on PATH"
  exit 0
fi

status=$("$ORBCTL" status 2>&1)

if [[ $status =~ "Running" ]]; then
  running=1
  if [[ -n $DOCKER ]]; then
    running_count=$("$DOCKER" ps -q 2>/dev/null | wc -l | tr -d ' ')
    echo "🐳 $running_count"
  else
    echo "🐳"
  fi
else
  running=0
  echo "🐳⏸"
fi

echo "---"

if (( running )); then
  echo "OrbStack is running | color=green"

  if [[ -n $DOCKER ]]; then
    echo "$running_count containers running"
    echo "Containers"

    # List every container (running + stopped) with per-container actions.
    # Format: state<TAB>name  (state is "running", "exited", etc.)
    running_names=()
    while IFS=$'\t' read -r state name; do
      [[ -z $name ]] && continue
      if [[ $state == running ]]; then
        running_names+=("$name")
        echo "--🟢 $name | color=green"
        echo "----Stop | shell=\"$DOCKER\" param1=stop param2=\"$name\" terminal=false refresh=true"
        echo "----Restart | shell=\"$DOCKER\" param1=restart param2=\"$name\" terminal=false refresh=true"
        echo "----Logs | shell=\"$DOCKER\" param1=logs param2=--tail param3=100 param4=\"$name\" terminal=true"
      else
        echo "--⚪ $name | color=gray"
        echo "----Start | shell=\"$DOCKER\" param1=start param2=\"$name\" terminal=false refresh=true"
        echo "----Remove | shell=\"$DOCKER\" param1=rm param2=\"$name\" terminal=false refresh=true"
      fi
    done < <("$DOCKER" ps -a --format '{{.State}}'$'\t''{{.Names}}' 2>/dev/null)

    if (( ${#running_names[@]} > 0 )); then
      quoted_names=""
      for name in "${running_names[@]}"; do
        printf -v q '%q' "$name"
        quoted_names+=" $q"
      done

      stop_all_script="/tmp/swiftbar-orbstack-stop-all.sh"
      cat >"$stop_all_script" <<EOF
#!/bin/bash
button=\$(/usr/bin/osascript -e 'button returned of (display dialog "Stop all ${#running_names[@]} running containers?" with title "OrbStack" buttons {"Cancel", "Stop All"} default button "Cancel" cancel button "Cancel")' 2>/dev/null)
if [[ "\$button" == "Stop All" ]]; then
  "$DOCKER" stop$quoted_names
fi
EOF
      chmod +x "$stop_all_script"

      echo "---"
      echo "Stop All Containers | shell=\"$stop_all_script\" terminal=false refresh=true color=red"
    fi
  fi

  echo "---"
  echo "Stop OrbStack | shell=\"$ORBCTL\" param1=stop terminal=false refresh=true"
  # `orbctl restart` only restarts named machines, so stop and start the service.
  echo "Restart OrbStack | shell=/bin/bash param1=-c param2=\"'$ORBCTL' stop && '$ORBCTL' start\" terminal=false refresh=true"
else
  echo "OrbStack is stopped | color=gray"
  echo "---"
  echo "Start OrbStack | shell=\"$ORBCTL\" param1=start terminal=false refresh=true"
fi

echo "---"
echo "$("$ORBCTL" version 2>/dev/null | head -1) | size=11 color=gray"
echo "Refresh | refresh=true"
