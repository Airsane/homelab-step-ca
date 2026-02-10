## Lokální CA pomocí `smallstep/step-ca`

Tento projekt poskytuje jednoduchou privátní certifikační autoritu (CA) pro homelab pomocí Docker kontejneru `smallstep/step-ca`. Součástí je i skript pro snadné generování TLS certifikátů pro interní služby (např. `truenas.home.arpa`, `proxy.home.arpa` atd.).

### Co je uvnitř

- **`docker-compose.yml`** – spouští kontejner `step-ca` na portu `9000` a mountuje adresář `step` jako perzistentní úložiště CA.
- **`step/`** – data CA:
  - `step/certs/` – root CA, intermediate CA a vygenerované serverové certifikáty.
  - `step/config/` – konfigurace CA (`ca.json`, `defaults.json`).
  - `step/db/` – databáze `step-ca`.
  - `step/secrets/` – privátní klíče a hesla CA.
- **`generate.sh`** – skript pro generování certifikátu pro danou službu.
- **`certs/`** – výsledné certifikáty pro služby (kopie z kontejneru, připravené k použití v aplikacích):
  - `certs/<jmeno>/cert.crt` – serverový certifikát.
  - `certs/<jmeno>/cert.key` – privátní klíč.
  - `certs/<jmeno>/fullchain.crt` – serverový certifikát + intermediate CA (pro webservery).

### Předpoklady

- Nainstalovaný **Docker** a **Docker Compose**.
- Možnost spouštět **bash** skripty (Linux/macOS nebo WSL/Git Bash na Windows).

### Spuštění CA

1. V rootu projektu spusť:

   ```bash
   docker compose up -d
   ```

2. Kontejner `step-ca` poběží na adrese:
   - CA API: `https://localhost:9000`
   - Název CA: `Homelab CA`
   - Provisioner: `homelab`

Konfigurace (jméno CA, DNS jména, heslo provisioneru) je nastavena v `docker-compose.yml` pomocí proměnných `DOCKER_STEPCA_INIT_*`.

### Generování certifikátu pro službu

Skript `generate.sh` očekává jedno povinné jméno služby (bez domény). Doména je fixní `home.arpa`, takže pro vstup `truenas` se vygeneruje certifikát pro `truenas.home.arpa`.

#### Použití

```bash
./generate.sh truenas
```

Tento příkaz:

- Vykoná v kontejneru `step-ca` příkaz `step ca certificate` s cílovou identitou `truenas.home.arpa`.
- Vytvoří soubory v kontejneru:
  - `/home/step/certs/truenas.crt`
  - `/home/step/certs/truenas.key`
- Zkopíruje je na hosta do:
  - `certs/truenas/cert.crt`
  - `certs/truenas/cert.key`
  - `certs/truenas/fullchain.crt` (serverový cert + intermediate CA)

Stejným způsobem můžeš generovat certifikáty pro další služby, např.:

```bash
./generate.sh proxy
./generate.sh adguard
./generate.sh portainer
```

Výsledky najdeš v:

- `certs/proxy/`
- `certs/adguard/`
- `certs/portainer/`

### Použití certifikátů

- **Webservery / reverzní proxy** (nginx, Traefik, Caddy, Portainer, TrueNAS apod.):
  - jako **certifikát** použij `fullchain.crt`,
  - jako **privátní klíč** použij `cert.key`.
- **Důvěra v CA**:
  - Do klientských zařízení (prohlížeče, OS) naimportuj **root CA** z `step/certs/root_ca.crt` (případně zkopíruj z kontejneru).

### Bezpečnostní poznámky

- V `docker-compose.yml` je demo heslo `DOCKER_STEPCA_INIT_PASSWORD=supersecretpassword`. Pro reálné použití ho **změň na silné a tajné heslo**.
- Obsah adresáře `step/secrets` (privátní klíče) a `step/db` ber jako vysoce citlivý – zálohuj a chraň je před únikem.
- Adresář `certs/` obsahuje privátní klíče služeb – neměl by být verzován do veřejného repozitáře.

### Tipy pro Windows

Na Windows je nejpohodlnější skript `generate.sh` spouštět z:

- **WSL** (Ubuntu apod.), nebo
- **Git Bash**.

Příkaz vypadá stejně:

```bash
./generate.sh truenas
```

Jen se ujisti, že běží Docker Desktop a že `docker compose` funguje z tvého prostředí.

### Shrnutí

- Spusť CA: `docker compose up -d`.
- Vygeneruj cert pro službu: `./generate.sh <jmeno_sluzby>`.
- Najdi certifikáty v `certs/<jmeno_sluzby>/` a nakonfiguruj je v dané aplikaci.
