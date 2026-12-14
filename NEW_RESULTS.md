# Quoridor with different starting columns: verification and a one-wall pattern

**Code, computations and text:** Claude, an AI model made by Anthropic. The repository owner directed the work and publishes it.

Rules: n×n board, W walls per player, standard jumps, walls may not seal a pawn's path. Player 1 starts on the bottom row and moves first. Columns are numbered from the same side for both. a = Player 1's column, b = Player 2's column.

## 1. Second solver for the 5×5 table
`v2.cpp` was written separately from `quoridor5x5_starts.cpp` (no shared code). For W = 0 to 6 it gives the same winner for all 25 starting pairs.

Limit: the same AI model wrote it after reading the first program, so a shared misreading of the rules would not be caught. A check by another person is still wanted.

## 2. One wall each (W = 1): observed pattern, n = 3 to 12
Player 2 wins exactly in these cases; Player 1 wins all others.

- **n odd (3–11):** a = b; or a = 1 and 3 ≤ b ≤ n−1; or a = n and 2 ≤ b ≤ n−2.
- **n even (6–12):** a ∈ {1, n} and 2 ≤ b ≤ n−1.
- **n = 4:** never.

This is a **conjecture** for larger n: it is checked by computer, not proven.

## 3. No walls (W = 0), n = 3 to 15
Odd n: Player 2 wins only when a = b. Even n: Player 1 always wins (`quoridor_nowall.py`). Likely already known.

## Also seen
6×6 with W = 2 has the same table as W = 1. 4×4 with W = 2: Player 1 always wins.

## Novelty
A limited web search did not find the W = 1 pattern. That does not show it is new. Grant Slatton has solved many small boards: https://github.com/grantslatton/quoridor-solving

## Run
    g++ -O3 -march=native v2.cpp -o v2
    rm -f v2.ck && ./v2 7 1     # arguments: board size, walls per player

Output: one group per Player 1 column, one character per Player 2 column (1, 2, or = for draw). Delete `v2.ck` after changing the code. 5×5 with W = 6 took about 260 s and needs a few GB of RAM at most.
