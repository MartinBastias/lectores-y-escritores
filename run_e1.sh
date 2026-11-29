#!/bin/bash
# Ejecuta E1: cada caso 5 veces. Uso: ./run_e1.sh [ejecutable]  (por defecto ./rw)
# Guarda la salida completa en e1_resultados.txt, un CSV en e1_resumen.csv y las tablas legibles en e1_tablas.md
RW=${1:-./rw}
REPS=5
CONFIGS=("1 1 20 500 500" "6 2 100 200 500" "2 6 100 500 200" "8 8 100 0 0" "8 1 200 1000 100")
CASOS=("cond lectores" "cond escritores" "cond fifo" "atomic escritores")
 
: > e1_resultados.txt
echo "modo,politica,L,E,K,dur_lec,dur_esc,rep,correcto,politica_ok,evidencia,max_lectoras,pared_ms,cpu_ms,recurso_ocupado,escritoras_esperando,cas_fallido" > e1_resumen.csv
 
for caso in "${CASOS[@]}"; do
  for cfg in "${CONFIGS[@]}"; do
    for r in $(seq 1 $REPS); do
      echo "### $caso $cfg (rep $r)" >> e1_resultados.txt
      salida=$($RW $caso $cfg 2>&1)
      echo "$salida" >> e1_resultados.txt
      correcto=$(echo "$salida" | sed -n 's/^correcto=//p')
      pok=$(echo "$salida" | sed -n 's/^politica_ok=//p')
      evid=$(echo "$salida" | sed -n 's/^evidencia=\([0-9]*\).*/\1/p')
      maxl=$(echo "$salida" | grep "Max. lectoras simultaneas" | awk '{print $NF}')
      pared=$(echo "$salida" | grep "Pared" | awk '{print $(NF-1)}')
      cpu=$(echo "$salida" | grep "CPU del proceso" | awk '{print $(NF-1)}')
      ro=$(echo "$salida" | grep "Recurso ocupado" | awk '{print $NF}')
      ee=$(echo "$salida" | grep "Escritoras esperando" | awk '{print $NF}')
      cf=$(echo "$salida" | grep "CAS fallido" | awk '{print $NF}')
      echo "${caso// /,},${cfg// /,},$r,$correcto,$pok,$evid,$maxl,$pared,$cpu,$ro,$ee,$cf" >> e1_resumen.csv
    done
  done
done

# ---- Tablas legibles (Markdown) a partir del CSV ----
{
echo "## E1: corrección y prioridades (promedio de las repeticiones por caso)"
echo
echo "| Modo | Política | L | E | K | dur_lec (us) | dur_esc (us) | Corridas | Correctas | politica_ok | Evidencia (prom.) | Máx. lectoras (prom.) | Pared (ms) | CPU (ms) |"
echo "|---|---|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|---:|---:|"
awk -F, 'NR>1 {
  k=$1","$2","$3","$4","$5","$6","$7
  if(!(k in n)){ orden[++c]=k }
  n[k]++
  if($9=="SI") ok[k]++
  if($10=="SI") pok[k]++
  if($10!="") tienepok[k]=1
  ev[k]+=$11; ml[k]+=$12; pa[k]+=$13; cp[k]+=$14
}
END{
  for(j=1;j<=c;j++){
    k=orden[j]; split(k,f,",")
    po = tienepok[k] ? (pok[k]==n[k] ? "SI (" pok[k] "/" n[k] ")" : "NO (" pok[k] "/" n[k] ")") : "-"
    evs = tienepok[k] ? sprintf("%.1f", ev[k]/n[k]) : "-"
    printf "| %s | %s | %s | %s | %s | %s | %s | %d | %d/%d | %s | %s | %.1f | %.2f | %.2f |\n", f[1],f[2],f[3],f[4],f[5],f[6],f[7], n[k], ok[k], n[k], po, evs, ml[k]/n[k], pa[k]/n[k], cp[k]/n[k]
  }
}' e1_resumen.csv

echo
echo "## E1 (modo atomic): intentos de admisión fallidos por causa (promedio por caso)"
echo
echo "| L | E | K | dur_lec (us) | dur_esc (us) | Recurso ocupado | Escritoras esperando | CAS fallido |"
echo "|---:|---:|---:|---:|---:|---:|---:|---:|"
awk -F, 'NR>1 && $1=="atomic" {
  k=$3","$4","$5","$6","$7
  if(!(k in n)){ orden[++c]=k }
  n[k]++; ro[k]+=$15; ee[k]+=$16; cf[k]+=$17
}
END{
  for(j=1;j<=c;j++){ k=orden[j]; split(k,f,",")
    printf "| %s | %s | %s | %s | %s | %.0f | %.0f | %.1f |\n", f[1],f[2],f[3],f[4],f[5], ro[k]/n[k], ee[k]/n[k], cf[k]/n[k]
  }
}' e1_resumen.csv
} > e1_tablas.md

cat e1_tablas.md
echo
echo "Listo: e1_resultados.txt, e1_resumen.csv y e1_tablas.md (en VS Code: Ctrl+Shift+V para verlo como tabla)"
