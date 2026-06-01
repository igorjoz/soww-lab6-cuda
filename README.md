# Laboratory 6: CUDA twin prime counter

Program generuje tablice `unsigned long` za pomoca dostarczonego generatora i zlicza na GPU te elementy, ktore sa liczbami pierwszymi blizniaczymi. Element `n` jest liczony, gdy `n` jest pierwsze oraz `n - 2` albo `n + 2` tez jest pierwsze.

## Uruchomienie na Linuxie w laboratorium

1. Otworz terminal.

2. Przejdz do katalogu, w ktorym znajduje sie projekt. Przyklad:

   ```bash
   cd ~/soww-lab6-cuda
   ```

   Jezeli projekt jest w innym miejscu, wejdz do tego katalogu. W katalogu powinny byc pliki `cuda.cu`, `Makefile`, `utility.h`, `numgen.c` i `numgen.h`.

3. Sprawdz, czy kompilator CUDA jest dostepny:

   ```bash
   nvcc --version
   ```

   Jezeli pojawi sie informacja o wersji CUDA, mozna kompilowac program.

   Jezeli system wypisze `nvcc: command not found`, trzeba zaladowac CUDA zgodnie z konfiguracja laboratorium. Najczesciej bedzie to jedna z komend:

   ```bash
   module avail cuda
   module load cuda
   ```

   albo, gdy prowadzacy poda konkretna wersje:

   ```bash
   module load cuda/12.0
   ```

   Po zaladowaniu CUDA ponownie sprawdz:

   ```bash
   nvcc --version
   ```

4. Opcjonalnie wyczysc poprzedni wynik kompilacji:

   ```bash
   make clean
   ```

5. Skompiluj program:

   ```bash
   make
   ```

   Po poprawnej kompilacji w katalogu pojawi sie plik wykonywalny `cuda`.

6. Uruchom program zgodnie ze schematem z instrukcji:

   ```bash
   make run 100000 Lab6
   ```

   Pierwszy argument to rozmiar generowanej tablicy, a drugi to marker wypisywany przy czasie wykonania.

   Mozesz podstawic inny rozmiar tablicy, np.:

   ```bash
   make run 1000 Lab6
   make run 1000000 Lab6
   ```

7. Przykladowy wynik ma postac:

   ```text
   Twin prime numbers: 1234

   Lab6: Execution time = 56789 microseconds
   ```

8. Po zakonczeniu mozna usunac plik wykonywalny:

   ```bash
   make clean
   ```

## Uruchomienie lokalnie w WSL

Jezeli uruchamiasz projekt lokalnie w WSL, wejdz do katalogu projektu przez sciezke `/mnt/c`, np.:

```bash
cd /mnt/c/Users/igor/source/soww-lab6-cuda
make
make run 100000 Lab6
```

WSL musi miec dostepny `nvcc`. Bez zainstalowanego CUDA Toolkit kompilacja zatrzyma sie na bledzie `nvcc: No such file or directory`.

## Uwagi laboratoryjne

- Na komputerze laboratoryjnym musi byc dostepny GPU z CUDA oraz kompilator `nvcc`.
- Jezeli `module` nie dziala, zapytaj prowadzacego o sposob zaladowania CUDA na danej maszynie.
- Domyslnie `Makefile` nie wymusza konkretnej architektury GPU. Gdy prowadzacy wymaga konkretnej architektury, mozna ja podac przy kompilacji, np.:

  ```bash
  make CUDAFLAGS="-O3 -arch=sm_75"
  ```
