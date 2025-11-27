# Informe lab 3 <a name="informelab3"></a>
- Leiva, Ariel
- Nanini, Camilia
- Nieto, Cristian 
- Pereyra, Emilio 

## Ubicación del trabajo:
-En la rama `"mlfq"` se encuentra el cambio de planificador de RR a MLFQ (o sea el desarrollo de las secciones 3 y 4 del laboratorio) y el informe general

-En la rama `"master"` se encuentran solo los cambios que se necesitaron para hacer las primeras dos secciones de este laboratorio y también el informe general.

# Contenido <a name="contenido"></a>

- [Informe lab 3](#informelab3)
- [Contenido](#contenido)
- [Primera parte: Estudiando el planificador de xv6-riscv y respondiendo preguntas](#tituloprimeraparte)
    - [¿Qué política de planificación utiliza xv6-riscv?](#pregunta1)
    - [¿Cuánto dura un *quantum* en xv6-riscv?](#pregunta2)
    - [¿Cuánto dura un cambio de contexto en xv6-riscv?](#pregunta3)
    - [¿El cambio de contexto consume tiempo de un *quantum*?](#pregunta4)
    - [¿Hay alguna forma de que a un proceso se le asigne menos tiempo?](#pregunta5)
    - [¿Cúales son los estados en los que un proceso pueden permanecer en xv6-riscv y que los hace cambiar de estado?](#pregunta6)
        - [Ejemplos de procedimientos/syscalls que procovan cambios de estados](#pregunta6ejemplos)
- [Segunda Parte: Contabilizar las veces que es elegido un proceso por el planificador y analizar cómo el planificador afecta a los procesos](#titulo2)
    - [Como se realizaron las mediciones?](#comoserealizaronlasmediciones)
    - [Sección 1 RR](#seccion1)
    - [Sección 2 RR](#seccion2)
    - [Análisis RR](#analisisrr)
- [Tercera Parte: Rastreando la prioridad de los procesos](#titulo3)
- [Cuarta Parte: Implementando MLFQ](#titulo4)
    - [Implementación de primeras reglas](#reglasmlfq)
    - [Sección 1 MLFQ](#seccion1mlfq)
    - [Sección 2 MLFQ](#secion2mlfq)
    - [Análisis MLFQ](#analisismlfq)
    - [¿Se puede producir starvation?](#starvation)
    - [Comparando MLFQ y RR](#comparacion)


# Primera parte: Estudiando el planificador de xv6-riscv y respondiendo preguntas <a name="tituloprimeraparte"></a>

#### **¿Qué política de planificación utiliza xv6-riscv?** <a name="pregunta1"></a>

El sistema operativo `xv6` usa originalmente la política de Round-Robin, basicamente recorre todos los procesos que pueden ejecutarse (Marcados por el estado *RUNNABLE*) y les da acceso al CPU a cada uno de ellos, uno por vez durante un tiempo determinado denominado *quantum*. 

#### **¿Cuánto dura un *quantum* en xv6-riscv?** <a name="pregunta2"></a>

El *quantum* se encuentra definido en el archivo start.c bajo el nombre de la variable
interval. Originalmente esta se inicializa en 1000000.

```c
int interval = 1000000; // cycles; about 1/10th second in qemu.
```

#### **¿Cuánto dura un cambio de contexto en xv6-riscv?** <a name="pregunta3"></a>

##### Sobre el método que utilizamos:
El método que usamos consiste en bajar el Quantum del sistema operativo usando la politica "RR" que viene implementanda en xv6, hasta el punto en que el sistema operativo no sea capaz de bootear.
Esto se fundamenta entendiendo que al disminuir el Quantum, resultando que no puede bootear evidencia que el proceso *init* se ve constantemente afectado por las interrupciones, viendose obligado a entrar al manejo de interrupciones y cayendo en el cambio de contexto por timer interrupt (*usertrap()*) de forma constante, cada vez que se resume la ejecucion.
Por lo que: sabiendo que el cambio de contexto consume Quantum (como se contesta en la pregunta siguiente) y que cada vez que se intenta resumir la ejecucion del proceso *init* se inicia otro cambio de contexto, podemos afirmar que el cambio de contexto ocupa exactamente _(o con menos de una instruccion de diferencia)_ el tiempo completo de Quantum.
Dado que la métrica tomada en distintos equipos coincide mucho, y que puede haber pequeñas fluctuaciones dado que EMULAMOS, consideramos nuestras mediciones como buenas aproximaciones.
##### La medición:
->**_La medición es en promedio 638 clocks, tomando como referencia las 4 medidas tomadas con el método ya mencionado._**

#### **¿El cambio de contexto consume tiempo de un *quantum*?** <a name="pregunta4"></a>

El cambio de contexto si consume tiempo de *quantum*, porque ante un cambio de contexto, si bien el sistema operativo debe detener la ejecución del proceso actual y seleccionar otro proceso para ejecutarlo, en este momento en el que guarda los registros, y se pone a seleccionar el proximo proceso a ejecutar, se continuan computando las interrupciones y sumandole a la variable *ticks* que tiene la cantidad de Quantums ocurridos.
En otras palabras durante un cambio de contexto, no se deja de computar los _clocks_, por lo que mientras se cambia de contexto se puede perder tiempo del quantum, que no va a poder aprovechar por el procesos que se pusiera ejecutar despues.

### **¿Hay alguna forma de que a un proceso se le asigne menos tiempo?** <a name="pregunta5"></a>
No se le puede asignar menos tiempo de quantum a un procesos de forma "voluntaria" e independiente en *xv6*, pero puede suceder como se menciona arriba que un proceso sea puesto a ejecutar, no en el inicio de un quantum, si no en algun lugar en el medio, de esta forma se pierde el tiempo de quantum anterior al momento de arrancar a computar.

### **¿Cúales son los estados en los que un proceso pueden permanecer en xv6-riscv y que los hace cambiar de estado?** <a name="pregunta6"></a>

Los estados en los que puede encontrarse un 
proceso son todos aquellos definidos en la estructura enum procstate en el archivo proc.h.

```c
enum procstate {UNUSED,USED,SLEEPING,RUNNABLE,RUNNING,ZOMBIE};
```
### **Ejemplos de procedimientos/syscalls que procovan cambios de estados:** <a name="pregunta6ejemplos"></a>

* sleep(): Al llamar a sleep(), un proceso se pone en modo SLEEP para no ser encolado hasta que desde otro lado se llame wakeup() que lo restaura a RUNNABLE.
* yield(): Un proceso al llamar yield() abandona el resto de su quantum para dejar el procesador a otro proceso, pasando de RUNNING a RUNNABLE.
* scheduler(): Su tarea es revisar los procesos en RUNNABLE, y decidir cual poner en RUNNING
* exit(): Al llamar exit() sobre un proceso, se lo pone en estado ZOMBIE hasta que el proceso padre (si lo hubiera) finaliza.
* procinit(): Al bootear, se inicializa la proc table con todos en UNUSED.
* allocproc(): Al crear un proceso, se le asocia un lugar en la tabla,que pasa de UNUSED a USED.

# Segunda Parte: Contabilizar las veces que es elegido un proceso por el planificador y analizar cómo el planificador afecta a los procesos <a name="titulo2"></a>

## Como se realizaron las mediciones? <a name="comoserealizaronlasmediciones"></a>

**Las mediciones se hicieron tomando los promedios de los datos obtenidos por medio de los programas iobench y cpubench, y cada caso se ejeutó uno después del otro.Ante cualquier duda de los resultados obtenidos se adjunta un archivo llamado "notaciones.md" que contiene las mismas con las que se elaboraron las tablas y gráficos** 

### Sección 1 RR<a name="seccion1"></a>
##### (Con un *quantum* normal)

* Caso 1: 

Al ser un solo proceso no se puede observar mucho, pero se ve que tanto las operaciones de escritura como la de lectura tienen los mismos valores.Por otra parte la cantidad de veces que fue elegido el programa es mayor a las operaciones, esto tiene sentido pues como cualquier proceso iobound necesita esperar a la respuesta del disco, por lo que podria pasar que se le de un quantum pero esta aun esperando la respuesta que hizo en el quantum anterior.

![Caso1.1](./Tablas/1io_rr_qn.png)

* Caso 2:
En este caso al ser simplemente un proceso CPU bound que tiene el core todo para el, realiza todas las operaciones que puede en el tiempo de Quantum que se le da. Por otro lado es destacable que se lo elije muchas menos veces que a un _iobench_ esto porque aprovecha *todo* el quantum para computar, a diferencia del segundo que lo libera practicamente cada vez que hace una operacion con el objetivo esperar las respuestas del disco.

![Caso2.1](./Tablas/1cpu_rr_qn.png)

* Caso 3:
Aunque iobench se ejecuta incluso más veces que cpubench, este primero realiza una baja cantidad de operaciones I/O porque el tiempo de quantum es demasiado grande respecto a la latencia de los dispositivos. El proceso "se despierta" antes de que termine cpubench y eso es tiempo desperdiciado.

![Caso3.1](./Tablas/1io_1cpu_rr_qn.png)

* Caso 4:

Se reparten de manera pareja las ejecuciones y el cómputo de ambos procesos, como era de esperar.

![Caso4.1](./Tablas/2cpu_rr_qn.png)

* Caso 5:

Comparando el caso 4 y 3, el promedio de los cpubound se mantiene similar que el caso 4 y se producen pocas operaciones del proceso iobench. Esto es un comportamiento esperado, ya que la posibilidad de planificar el iobench se reparte con los otros 2 procesos, y por la naturaleza del iobench, este último cede el control seguido utilizando poco tiempo de su *quantum*.

![Caso5.1](./Tablas/2cpu_1io_rr_qn.png)


### **Gráfico comparativos de estos casos** 

![Gráfico de todos los casos con quantum original](./Graficos/rr_con_Q_orig.png)

### Sección 2 RR<a name="seccion2"></a>
##### (Con un *quantum* 10 veces más chico)

* Caso 1:

A simple vista podemos observar que el número de operaciones de iobench disminuyó con respecto al *quantum* original. Esto se debe al aumento en interrupciones.

![Caso1.2](./Tablas/1io_rr_qc.png)

* Caso 2:

El cpubench mantiene un comportamiento similar al del *quantum* original. 

![Caso2.2](./Tablas/1cpu_rr_qc.png)

* Caso 3:

Con respecto al *quantum* original, se observa un equlibrio en el número de operaciones iobench y cpubench. iobench se ve favorecido en su número de operaciones, ya que "espera" menos quantum para volver a operar, aprovechándose así mejor el tiempo. 

![Caso3.2](./Tablas/1io_1cpu_rr_qc.png)

* Caso 4:

Se observa una ligera variación en la cantidad operaciones con respecto al *quantum* original, pero no hay ningún cambio significativo.


![Caso4.2](./Tablas/2cpu_rr_qc.png)

* Caso 5:

A diferencia de la situación con el *quantum* original, el proceso iobench (luego de ejecutar, ceder el control en espera de I/O y obtener la respuesta), espera menos tiempo a que sea nuevamente planificado, por lo que puede ejecutar más veces y realizar más operaciones.

![Caso5.2](./Tablas/2cpu_1io_rr_qc.png)

### **Gráfico comparativos de estos casos**

![Gráfico de todos los casos con quantum modificado](./Graficos/rr_con_Q_modificado.png)


## Análisis RR <a name="analisisrr"></a>


Hay diferencias significativas en las observaciones. Con el *quantum* modificado el número de operaciones de cpubench pueden verse un poco reducido con repecto a el *quamtum* original (por el aumento en la cantidad de interrupciones). Sin embargo, para el caso de iobench justamente este aumento sincroniza mejor las latencias de las operaciones I/O y las planificaciones con respecto al tiempo original.


# Tercera Parte: Rastreando la prioridad de los procesos <a name="titulo3"></a>

Se pedía agregar un campo a la estructura de los procesos en donde se guardara la prioridad de la misma. El valor máximo de prioridad posible es `NPRIO-1` mientras que el mínimo es `0`. Además los procesos se deben iniciar con la prioridad más alta, por ello se modificó la función `allocproc` del archivo `proc.c`.
Aquí para la regla 4 se tuvo que prestar especial atención a cuando se generaban los interrupts del kernel, para saber cuando se debía aumentar o disminuir la prioridad.



# Cuarta Parte: Implementando MLFQ <a name="titulo4"></a>

## Implementación de primeras reglas <a name="reglasmlfq"></a>

&emsp;Para la implementación de la regla 1 y 2, fue cierto desafío utilizar los locks de los procesos adecuadamente y tuvimos que releer muchas veces lo escrito para ver que se cubrieran todos caminos de ejecución posibles. Cualquier pequeño error, aunque al principio no se notara, resultaba en un comportamiento completamente erróneo.
<br>
&emsp;Las reglas 3 y 4 eran conceptualmente sencillas, pero requirieron de un entendimiento profundo, rastreo de planificaciones y búsqueda de lugares clave en los que insertar código para modificar la prioridad de los procesos durante la ejecución del sistema operativo.


## Repitiendo los casos con el planificador MLFQ

### Sección 1 <a name="seccion1mlfq"></a>
##### (Con un *quantum* normal)

* Caso 1:

Se comporta similar al Caso 1 de RR (*quantum* normal), solo que en este caso se redujo (no necesariamente por una cuestión del planificador) un poco el número de operaciones de iobench.

![Caso1.1](./Tablas/1io_mlfq_qn.png)

* Caso 2:

Se comporta similar al Caso 2 de RR (*quantum* normal). No se ve reducido de forma significativa el número de operaciones de cpubench.

![Caso2.1](./Tablas/1cpu_mlfq_qn.png)

* Caso 3:
Aunque iobench es elegido más veces que cpubench, este primero realiza una baja cantidad de operaciones I/O porque el tiempo de quantum es demasiado grande respecto a la latencia de los dispositivos, de igual forma que con la planificación RR. 


![Caso3.1](./Tablas/1io_1cpu_mlfq_qn.png)

* Caso 4:
En este escenario sucede que la prioridad afecta por igual a ambos procesos, resultando que se comporta similar a RR desde que ambos quedan en prioridad 0 y esto es debido a la regla 2 que se implementó.

![Caso4.1](./Tablas/2cpus_mlfq_qn.png)

* Caso 5:

Se puede hacer un análisis casi idéntico al caso 4 salvo que, como es de esperarse, la prioridad del proceso iobench es mayor y por lo tanto es elegido el doble de veces que los procesos cpubench. Notar que con el esquema de planificación MLFQ, el proceso iobench sufre menos problemas de espera, ya que siempre ejecuta luego de esperar un único *quantum* de un proceso cpubench.

![Caso5.1](./Tablas/2cpus_1io_mlfq_qn.png)

### **Gráfico comparativos de estos casos**
![Gráfico de todos los casos con quantum original](./Graficos/mlfq_con_Q_orig.png)

### Sección 2 <a name="seccion2mlfq"></a>
##### (Con un *quantum* 10 veces más chico)

* Caso 1:

Respecto a las mediciones con el quantum original, se observa un promedio en cantidad de escrituras y lecturas
mayor, lo que refleja una mejor adaptación de las interrupciones a las latencias de los dispositivos de I/O. Por supuesto, la cantidad de selecciones es aproximadamente diez veces mayor con el tiempo más corto (lo que también sucederá en el resto de casos).

![Caso1.2](./Tablas/1io_mlfq_qc.png)

* Caso 2:

Se observa una pequeña reducción en la cantidad cómputo respecto al quantum anterior, proveniente de la mayor cantidad de interrupciones que se producen.

![Caso2.2](./Tablas/1cpu_mlfq_qc.png)

* Caso 3:

El quantum más chico beneficia claramente la ejecución del proceso iobench, pudiendo este volver a ejecutar más seguido y complementando mejor con el proceso cpubench.

![Caso3.2](./Tablas/1io_1cpu_mlfq_qc.png)

* Caso 4:

No hay demasiada diferencia por el cambio de quantum, aunque se puede aplicar un análisis similar al se dio en el caso 2.

![Caso4.2](./Tablas/2cpus_mlfq_qc.png)

* Caso 5:

Hay una clara mejoría en el aprovechamiento del tiempo, pues el proceso iobench pudo ejecutar alrededor de 4 veces más operaciones que con el quantum original, aunque apenas se vieron afectados los procesos cpubench.

![Caso5.2](./Tablas/2cpus_1io_mlfq_qc.png)


### **Gráfico comparativos de estos casos**

![Gráfico de todos los casos con quantum modificado](./Graficos/mlfq_con_Q_modificado.png)

## Análisis MLFQ <a name="analisismlfq"></a>

&emsp;En general, el esquema de planificación MLFQ se comporta adecuadamente respecto al comportamiento de los procesos clasificados como *cpubound* y *iobound*, aumentando la prioridad de ejecución de los procesos que requieren menos cómputo, disminuyéndolo en caso contrario. 
<br>
&emsp;Poco menor es el hecho de que las interrupciones por tiempo, como están planteadas por defecto en xv6, provocan "injusticias" que desestabilizan el comportamiento del planificador. Por ejemplo, un proceso *iobound* puede bajar de prioridad porque comience su ejecución justo antes de que ocurra una interrupción (algo bastante probable al final de la ejecución de algún otro proceso).


## ¿Se puede producir starvation? <a name="starvation"></a>

&emsp;Sí se puede dar; debido a que no existe un boost de las prioridades, si uno o varios procesos tipo *iobound* se agregan a la tabla de procesos, estos harán que los procesos que tengan baja prioridad (o sea que sean más *cpubound*) nuca lleguen a ejecutarse pues por **regla 1** primero se ejecutan aquellos con alta prioridad. Cabe mancionar que los procesos más *cpubound* van a terminar teniendo esta baja prioridad por cómo se planteó el descenso y ascenso de las prioridades en la **regla 4**.

## Comparando MLFQ y RR <a name="comparacion"></a>

&emsp;A grandes rasgos, lo más notorio en el caso de MLFQ, es el aprovechamiento del I/O en quantums no tan pequeños. Esto se puede observar en los casos 5 con quantum originales. En un esquema RR, un proceso de alta prioridad tiene que esperar a que terminen su quantum los otros dos procesos de baja prioridad (por eso realiza únicamente 20 operaciones de escritura), mientras que con MLFQ, únicamente un quantum (y realiza el doble, 40 operaciones de escritura).
