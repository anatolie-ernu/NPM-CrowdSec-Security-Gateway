# Migrare selectivă Staging
1. Inventariați NPM vechi: versiune, SQLite/MariaDB, proxy hosts, certificate, access lists, custom locations, WebSocket, timeout, upload. Faceți backup consistent.
2. Pentru SQLite utilizați export-npm.sh pe copia DB, nu pe baza live. Pentru MariaDB exportați manual din UI. JSON poate conține secrete; transferați prin SSH, nu Git.
3. În NPM nou recreați hostul staging.iplisse.md din UI; verificați toate câmpurile și recreați Access Lists. Nu copiați ID-urile interne sau directivele open-appsec. Reemiteți certificatul prin DNS-01 sau importați certificatul și cheia securizat.
4. Testați cu curl --resolve staging.iplisse.md:443:IP_NOU https://staging.iplisse.md/ din rețeaua autorizată. Verificați TLS, backend, IP real, WAF, upload, WebSocket, Paynet sandbox și Producer API.
5. Dacă există IP public separat, modificați numai originul DNS Staging în Cloudflare; dacă există un singur IP public, păstrați proxy vechi ca router temporar sau configurați o rutare L7 explicită. Nu schimbați NAT global.
6. Monitorizați 72h. Rollback: restabiliți originul/ruta veche, verificați TLS și HTTP. Păstrați configurația veche intactă.
