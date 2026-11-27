# SQE CI/CD Lab: Jenkins + SonarQube in GitHub Codespaces

Infrastructure for the SQE final project. Opening this repo in a Codespace starts:

| Service | Port | Inside Docker network |
|---------|------|-----------------------|
| Jenkins | 8080 | `http://jenkins:8080` |
| SonarQube Community Build | 9000 | `http://sonarqube:9000` |
| Deployed app DEV / TEST / ACC / PROD | 8081 / 8082 / 8083 / 8084 | started by the CD job |

The application itself lives in the separate `grade-calculator` repo.

## Start

1. Code > Codespaces > **...** > New with options > Machine type **4-core** > Create.
2. `scripts/start.sh` runs automatically on every start. Watch the terminal for
   `jenkins is up` and `sonarqube is up`.
3. Open the **Ports** tab and open 8080 (Jenkins) and 9000 (SonarQube) in the browser.

Run it again by hand any time: `bash scripts/start.sh`.

## Stop (saves free hours)

Codespaces stops after 30 idle minutes. To stop right away: Command Palette >
**Codespaces: Stop Current Codespace**. Data in the Docker volumes survives stops
and restarts; it is lost only if the Codespace is deleted.

## Useful commands

```bash
docker compose ps                      # container status
docker compose logs -f jenkins         # Jenkins log
docker compose logs -f sonarqube       # SonarQube log
docker ps --filter name=grade-calculator   # deployed app containers
```
