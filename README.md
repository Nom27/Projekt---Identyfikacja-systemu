# Identyfikacja systemu (SISO) — metody nieparametryczne i parametryczna (RIV)

Projekt z identyfikacji systemów dynamicznych. Punktem wyjścia są dane pomiarowe (sygnał wejściowy `u` i wyjściowy `y`) zarejestrowane na rzeczywistej maszynie (obiekt SISO), na podstawie których trzeba było wyznaczyć model tego obiektu i sprawdzić, jak dobrze on ją opisuje.

Zadanie zrealizowałem w kilku etapach: najpierw dwie metody **nieparametryczne** (korelacyjna i widmowa), które pozwalają "z góry" zobaczyć charakterystykę obiektu bez zakładania jego struktury, a na końcu identyfikację **parametryczną metodą RIV** (Recursive Instrumental Variable) w Simulink System Identification Toolbox, wraz z walidacją otrzymanego modelu.

## Struktura repozytorium

| Folder / plik | Zawartość |
|---|---|
| `identyfikacja nieparametryczna korelacyjna/` | Estymacja odpowiedzi impulsowej/skokowej metodą korelacyjną (`zad2_1_ciagly.m`) |
| `ident. niepar. widmowa/` | Estymacja transmitancji metodą ETFE i widmową z oknem Hanninga (`zad3_1.m`, `poprawiony_kod.m`) |
| `test/` | Walidacja modelu parametrycznego (RIV) na danych testowych — wskaźnik `J_FIT` (`J_FIT_func.m`, `Test.m`) |
| `wykresy/` | Wygenerowane wykresy w formacie PDF (odpowiedzi czasowe, charakterystyki Bodego, dopasowanie modelu) |
| `IdS.pdf` | Protokół/sprawozdanie z całego projektu identyfikacji |

## 1. Identyfikacja nieparametryczna — korelacyjna (`zad2_1_ciagly.m`)

Metoda oparta na korelacji sygnałów wejście–wyjście, przy założeniu, że `u` jest w przybliżeniu białym szumem (PRBS):

1. Liczona jest korelacja wzajemna `r_yu` oraz autokorelacja wejścia `r_uu`.
2. Z autokorelacji `r_uu` budowana jest macierz Toeplitza `R_uu`.
3. Odpowiedź impulsowa `g` estymowana jest z rozwiązania równania Wienera-Hopfa: `g = (1/Tp) · R_uu⁻¹ · r_yu` (dodatkowo, dla porównania, uproszczony wzór `g ≈ r_yu / r_uu(0)` przy założeniu idealnie białego szumu).
4. Całkowanie `g` daje odpowiedź skokową `h`, którą porównuję z odpowiedzią skokową znanej transmitancji referencyjnej (`step(sys)`, `impulse(sys)`).

## 2. Identyfikacja nieparametryczna — widmowa (`zad3_1.m`, `poprawiony_kod.m`)

Dwa podejścia do wyznaczenia charakterystyki częstotliwościowej (amplituda i faza, wykres Bodego) bezpośrednio z danych, bez zakładania struktury modelu:

- **ETFE** (Empirical Transfer Function Estimate) — bezpośredni iloraz transformat Fouriera wyjścia i wejścia: `G_etfe = Y(jω) / U(jω)`.
- **Estymator widmowy (skorelowany)** — transformaty Fouriera okienkowanych (oknem Hanninga o szerokości `Mw`) funkcji korelacji `r_yu` i `r_uu`, dający gładszą, mniej zaszumioną charakterystykę: `G = Ψ_yu / Ψ_uu`.

Obie charakterystyki (amplituda i faza) są nakładane na wykres razem z charakterystyką Bodego prawdziwej/referencyjnej transmitancji (`G0`) — `poprawiony_kod.m` to poprawiona, uporządkowana wersja `zad3_1.m` z drobnymi korektami w indeksowaniu okna i skalowaniu osi częstotliwości.

## 3. Identyfikacja parametryczna — RIV (Simulink System Identification Toolbox)

Właściwy model parametryczny (transmitancja ciągła 2. rzędu w postaci `G(s) = (b1·s + b2) / (s² + a1·s + a2)`) wyznaczyłem metodą **RIV (Recursive Instrumental Variable)** w Simulinku, korzystając z System Identification Toolbox. Poniżej schemat użyty do identyfikacji:

<img width="1017" height="565" alt="Zrzut ekranu 2026-07-09 212848" src="https://github.com/user-attachments/assets/d016432f-4da8-4ed9-9a17-a50d7ec005fc" />

Uzyskane w ten sposób parametry (`b1, b2, a1, a2`) różnią się nieznacznie między poszczególnymi plikami — to kolejne iteracje/warianty identyfikacji (na innych zestawach danych lub innej ilości próbek), np. `Test.m` porównuje wersję dopasowaną na wszystkich danych z wersją dopasowaną na 2/3 danych.

## 4. Walidacja modelu (`J_FIT_func.m`, `Test.m`)

Model wyznaczony metodą RIV testowany jest na **niezależnym zbiorze danych** (innym niż ten użyty do identyfikacji — np. `IdentDataC.mat`, `IdentDataB.mat`), żeby sprawdzić, czy dobrze generalizuje, a nie tylko dopasowuje się do danych treningowych:

1. Sygnał wejściowy z danych testowych podawany jest na wejście modelu (`lsim`), a wyjście modelu (`ym_hat`) porównywane z rzeczywistym wyjściem `y`.
2. Jakość dopasowania liczona jest wskaźnikiem **J_FIT**:

   ```
   J_FIT = (1 − ||y − ŷ_model|| / ||y − mean(y)||) × 100%
   ```

   czyli procentowe dopasowanie względem naiwnego modelu "stała = średnia wartość sygnału". Im bliżej 100%, tym lepszy model.
3. Wyniki (przebiegi czasowe `u`, `y` vs. `y_model`) są rysowane na wykresach, zapisanych w folderze `wykresy/`.

## Dane wejściowe

Pliki `.mat` (`IdentDataA.mat`, `IdentDataB.mat`, `IdentDataC.mat`) zawierają zarejestrowane na maszynie sygnały `t` (czas), `u` (wejście) i `y` (wyjście), próbkowane z krokiem `Tp = 0.01 s`. Różne litery (A/B/C) to różne zestawy danych — jeden do identyfikacji, pozostałe do walidacji krzyżowej modelu.

## Wymagania

MATLAB z **Control System Toolbox** (funkcje `tf`, `bode`, `lsim`, `step`, `impulse`) oraz **System Identification Toolbox** (do identyfikacji RIV w Simulinku). Funkcja pomocnicza `Covar` (korelacja/autokorelacja z przesunięciem `tau`) jest używana w skryptach korelacyjnych i widmowych — powinna znajdować się w ścieżce MATLAB-a.
