# Arhitectură
Cloudflare -> NPM/OpenResty -> Staging/Production. CrowdSec analizează logurile NPM și expune LAPI/AppSec intern. NGINX bouncer aplică deciziile pe IP real; firewall bouncer protejează conexiunile directe. Ambele sunt obligatorii pentru release. Monitorizarea este privată. Proxy vechi rămâne disponibil pentru rollback.
