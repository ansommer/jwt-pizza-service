#!/bin/bash

set -euo pipefail

if [ -z "${1:-}" ]; then
  echo "Usage: $0 <host>"
  echo "Example: $0 https://pizza-service.example.com"
  exit 1
fi

host=${1%/}
pid1=""
pid2=""
pid3=""

cleanup() {
  echo "Terminating traffic loops..."
  for pid in "$pid1" "$pid2" "$pid3"; do
    if [ -n "$pid" ]; then
      kill "$pid" 2>/dev/null || true
      wait "$pid" 2>/dev/null || true
    fi
  done
  exit 0
}
trap cleanup INT TERM

register() {
  local name="Traffic Diner"
  local email="traffic-$(date +%s%N)-$RANDOM@example.com"
  local password="Traffic-$RANDOM-$RANDOM"
  local body response

  body=$(jq -n --arg name "$name" --arg email "$email" --arg password "$password" \
    '{name: $name, email: $email, password: $password}')
  response=$(curl --fail --silent --show-error -X POST "$host/api/auth" \
    -H 'Content-Type: application/json' --data "$body")
  jq -e '.token | strings | length > 0' <<< "$response" >/dev/null
  printf '%s\n%s\n' "$email" "$password"
}

login() {
  local email="$1"
  local password="$2"
  local body response

  body=$(jq -n --arg email "$email" --arg password "$password" \
    '{email: $email, password: $password}')
  response=$(curl --fail --silent --show-error -X PUT "$host/api/auth" \
    -H 'Content-Type: application/json' --data "$body")
  jq -er '.token' <<< "$response"
}

logout() {
  curl --fail --silent --show-error -X DELETE "$host/api/auth" \
    -H "Authorization: Bearer $1" >/dev/null
}

echo "Registering a traffic user..."
registration=$(register)
email=$(sed -n '1p' <<< "$registration")
password=$(sed -n '2p' <<< "$registration")
echo "Registered traffic user."

menu=$(curl --fail --silent --show-error "$host/api/order/menu")
menu_item=$(jq -ce '.[0] | select(.id != null) | {menuId: .id, description, price}' <<< "$menu")

franchises=$(curl --fail --silent --show-error "$host/api/franchise?page=0&limit=10&name=*")
order_target=$(jq -ce 'first(.franchises[] | select((.stores | length) > 0) | {franchiseId: .id, storeId: .stores[0].id})' <<< "$franchises")
order_body=$(jq -cn --argjson target "$order_target" --argjson item "$menu_item" \
  '$target + {items: [$item]}')

# Simulate a user browsing the menu every 30 seconds.
while true; do
  curl --fail --silent --show-error "$host/api/order/menu" >/dev/null
  sleep 30
done &
pid1=$!

# Simulate a registered diner logging in, ordering one pizza, and logging out.
while true; do
  token=$(login "$email" "$password")
  curl --fail --silent --show-error -X POST "$host/api/order" \
    -H 'Content-Type: application/json' \
    -H "Authorization: Bearer $token" \
    --data "$order_body" >/dev/null
  logout "$token"
  sleep 50
done &
pid2=$!

# Emit a progress message every ten minutes instead of logging every request.
while true; do
  sleep 600
  echo "Traffic simulation is still running."
done &
pid3=$!

wait "$pid1" "$pid2" "$pid3"
