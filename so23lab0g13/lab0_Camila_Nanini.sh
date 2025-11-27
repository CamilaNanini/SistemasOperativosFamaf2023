#Ejercicio 1
cat /proc/cpuinfo | grep -m 1 "model name"
#Ejercicio 2
cat /proc/cpuinfo | grep "cpu cores" | wc -l && printf "Son las unidades de ejecución porque contamos con:\n" && cat /proc/cpuinfo | grep -m 1 "cpu cores" 
#Ejercicio 3
wget https://www.gutenberg.org/files/11/11-0.txt && sed -i 's/Alice/Camila/g' 11-0.txt && mv 11-0.txt Camila_en_el_pais_de_las_maravillas.txt
#Ejercicio 4
#Toma el archivo original y crea uno nuevo ordenado de mayor a menor según la temperatura MAXIMA
#luego al ya estar ordenado solo debo tomar el primer día (el máximo) y el último día (el mínimo) e imprimirlos por pantalla.
#Para este proceso crea un archivo "auxiliar" donde están los valores solo de las fechas ya ordenados pero al final del proceso lo borra.
sort -k5 -r -n weather_cordoba.in | cut -d' ' -f 1-3 -s > weather_sort.out 
printf "Temperatura maxima :\n" && head -n 1 weather_sort.out && printf "Temperatura minima :\n" && tail -n 1 weather_sort.out && rm weather_sort.out
#Ejercicio 5
#Toma el archivo original y lo ordena de mayor a menor según su posición en el ranking
#quedando ordenado de mayor posición(menor valor) a menor posición(mayor valor) y mostrandose por la terminal.
sort -k3 -n  atpplayers.in | cat atpplayers.in
#Ejercicio 6
awk '{diff = $7 - $8; print $0, diff}' superliga.in | sort -k2 -n -r -k9 -n -r > superligasort.out && cat superligasort.out
#Ejercicio 7
#Este comando busca una MAC que es un identificador que permite reconocer de manera única un dispositivo en una red local,está formado por 6 pares #de caracteres hexadecimales (0-9, A-F), separados por dos puntos. Entonces al hacer ip address obtredremos un montón de informacíon y varios #valores similares a lo pedido, pero se debe de ver la parte que habla de wlp2s0.
ip address | egrep "[0-9a-fA-F]+\:[0-9a-fA-F]+\:[0-9a-fA-F]+\:[0-9a-fA-F]+\:[0-9a-fA-F]+\:[0-9a-fA-F]+"| grep -m 2 "link/ether"|tail -1 | awk '{print $1,$2}'
#Ejercicio 8
#a
mkdir "serie_legal" && cd "serie_legal" && for i in 1 2 3 4 5 6 7 8 9 10; do  mkdir "fma_S01E$i.srt_es"; done 
#b Suponiendo que nos encontramos ya en la carpeta donde estan los archivos.
for i in 1 2 3 4 5 6 7 8 9 10; do  mv "fma_S01E$i.srt_es" "fma_S01E$i.srt"; done
