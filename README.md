# Projet Falco : Runtime Security conteneurs (IFRI L3 SI, Groupe 6)

Falco (eBPF `modern_ebpf`) vers Falcosidekick vers (Falcosidekick-UI, Mailpit, Prometheus/Alertmanager, Grafana).
Cibles supervisees : `web` (Nginx), `app` (Python), `db` (PostgreSQL).

## Prerequis
Linux (noyau >= 5.8, BTF active) ou WSL2 recent, Docker + Docker Compose v2.

## Deploiement en 3 commandes
```bash
./scripts/gen-env.sh        # genere .env (mots de passe aleatoires, jamais versionne)
docker compose up -d        # demarre toute la stack
./scenario.sh               # Epreuve du feu
```

## Acces (127.0.0.1 uniquement)
| Service | URL | Identifiants |
|---|---|---|
| Grafana (2 dashboards) | http://127.0.0.1:3001 | `.env` : GRAFANA_ADMIN_* |
| Falcosidekick-UI | http://127.0.0.1:2802 | `.env` : UI_* |
| Mailpit (e-mails d'alerte) | http://127.0.0.1:8027 | `.env` : MAILPIT_* |
| Prometheus / Alertmanager | :9091 / :9094 | - |
| Cible web (Nginx) | http://127.0.0.1:8081 | - |

## Contenu
- `falco/rules.d/lab_rules.yaml` : 4 regles personnalisees (shell, lecture fichier sensible, ecriture /usr/bin, execution /tmp)
- `prometheus/alerts.yml` : 5 alertes (2 infra, 3 securite), `alertmanager/alertmanager.yml` : routage Mailpit + inhibition
- `grafana/dashboards/` : Vue Direction et Vue Exploitation (provisionnees)
- `scenario.sh` : Epreuve du feu (`--cleanup` pour nettoyer)

## Verifications utiles
```bash
docker compose config -q                                   # validite du compose
docker run --rm -v "$PWD/falco/rules.d:/etc/falco/rules.d:ro" falcosecurity/falco:0.40.0 falco -V /etc/falco/rules.d/lab_rules.yaml
docker logs falco | head                                   # moteur modern_ebpf charge ?
```

## Durcissement
Aucun identifiant par defaut, secrets dans `.env` (ignore par Git), ports lies a 127.0.0.1, `no-new-privileges`,
reseaux separes (`monitoring` / `lab`), seul Falco est privilegie (necessaire a eBPF).

## Note de compatibilite
Falco est fixe a la version 0.40.0 : la version 0.39.2 echoue a l'initialisation de la sonde eBPF
(`scap_init`) sur les noyaux recents (teste sur 6.12). L'option `rule_matching=all` permet aux regles
personnalisees et aux regles par defaut de se declencher ensemble (defense en profondeur).
