#!/usr/bin/env bash
# Runs every time the Codespace starts (postStartCommand).
# Starts Jenkins + SonarQube and reports whether each one actually answers.
set -u
cd "$(dirname "$0")/.."

echo "Waiting for the Docker engine..."
for i in $(seq 1 60); do
  docker info >/dev/null 2>&1 && break
  sleep 2
done
if ! docker info >/dev/null 2>&1; then
  echo "Docker engine is not running after 2 minutes. Rebuild the Codespace and try again."
  exit 1
fi

# Raise the Elasticsearch memory-map limit if the Codespace allows it (fine if it does not)
sudo sysctl -w vm.max_map_count=524288 >/dev/null 2>&1 || true

docker compose up -d --build

# Jenkins answers 503 while starting, then 200/403 once it is ready
wait_jenkins() {
  for i in $(seq 1 90); do
    code=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/login)
    if [ "$code" = "200" ] || [ "$code" = "403" ]; then
      echo "jenkins is up: http://localhost:8080 (HTTP $code)"
      return 0
    fi
    sleep 4
  done
  echo "jenkins did not answer after 6 minutes (last HTTP $code) - check: docker compose logs jenkins"
  return 1
}

# SonarQube reports "status":"UP" only when fully started
wait_sonarqube() {
  for i in $(seq 1 90); do
    if curl -s http://localhost:9000/api/system/status | grep -q '"status":"UP"'; then
      echo "sonarqube is up: http://localhost:9000"
      return 0
    fi
    sleep 4
  done
  echo "sonarqube did not reach UP after 6 minutes - check: docker compose logs sonarqube"
  return 1
}

wait_jenkins
wait_sonarqube

if docker compose exec -T jenkins test -f /var/jenkins_home/secrets/initialAdminPassword 2>/dev/null; then
  echo "Jenkins first-time unlock password:"
  docker compose exec -T jenkins cat /var/jenkins_home/secrets/initialAdminPassword
fi
