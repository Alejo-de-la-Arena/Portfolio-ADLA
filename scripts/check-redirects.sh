#!/usr/bin/env bash
# Checks every row of the redirect table (docs/etapa-9-plan.md in Portfolio_ADLA, stage 9.1):
# each old URL must answer 301 with the expected Location. Usage: scripts/check-redirects.sh [base-url]
# Reuse it the day the custom domain arrives: change NEW below and run it against production.
set -u
BASE="${1:-https://portfolio-adla.vercel.app}"; BASE="${BASE%/}"
NEW="https://adla-portfolio.vercel.app"
rows=(
  "/|$NEW/"
  "/experiencia/solution|$NEW/es/work/solution"
  "/experiencia/solution/|$NEW/es/work/solution"
  "/experiencia/don-teofilo-amoblamientos|$NEW/es/work/don-teofilo-amoblamientos"
  "/experiencia/format|$NEW/es/work/format"
  "/experiencia/kyriazis|$NEW/es/work"
  "/experiencia/renova-tu-cocina|$NEW/es/work"
  "/experiencia/espacio-boa|$NEW/es/work"
  "/experiencia/fefe-bakes|$NEW/es/work"
  "/experiencia/mdvproyectos|$NEW/es/work"
  "/experiencia/zetenta|$NEW/es/work"
  "/experiencia/freelance|$NEW/es/work"
  "/images/whatever.png|$NEW/"
  "/cualquier/otra/ruta|$NEW/"
)
fail=0
for row in "${rows[@]}"; do
  path="${row%%|*}"; want="${row#*|}"
  read -r code location < <(curl -s -o /dev/null -w '%{http_code} %{redirect_url}\n' "$BASE$path")
  if [ "$code" = "301" ] && [ "$location" = "$want" ]; then echo "ok   $path -> $location"
  else echo "FAIL $path: $code $location (want 301 $want)"; fail=1; fi
done
exit $fail
