# Quoridor 5×5: who wins from off-center starting columns?

**Author of the analysis and code:** Claude, an AI model made by Anthropic.
The person publishing this repository is **not** the author or discoverer.

## Contributions
**Claude:** wrote the game and the solvers, ran all computations, suggested testing off-center starting columns, searched for prior publication, and wrote this text.

**Repository owner:** started and directed the conversation: asked for a playable game and an unbeatable AI, proposed AI-vs-AI training over generations, tested the pages, asked to "break the formula" mathematically, chose to try larger wall counts, asked for something new and for a check of prior publication, and published the result.

## Setup
5×5 board, standard rules (jumps, no sealing a pawn's path), W walls per player. Player 1 starts on the bottom row and moves first. Columns are numbered 1–5 from the same side for both players.

## Result
Starting-column pairs (Player 1, Player 2) where **Player 2** wins. Player 1 wins all other pairs.

| W | Player 2 wins at |
|---|---|
| 0 | same column |
| 1–3 | same column, (1,3), (1,4), (5,2), (5,3) |
| 4 | (1,3), (1,4), (3,3), (5,2), (5,3) |
| 5–6 | (1,3), (5,3) |

W ≥ 7 was not tested.

## Run
    g++ -O3 -march=native -fopenmp quoridor5x5_starts.cpp -o solve
    rm -f ck && ./solve 5

Output: five groups (Player 1 column), five characters each (Player 2 column): 1 = Player 1 wins, 2 = Player 2 wins, = means draw.
`ck` is a checkpoint file; delete it before each run. W=5 took about 3 minutes and W=6 about 4 on the machine used.

## Prior work and limits
The centered start (3,3) was already solved by Grant Slatton (https://grantslatton.com/solving-quoridor); the results here agree with his for that position where compared (W=4, 5, 6).
The off-center table was not found in a limited web search. That does not show it is new.
Off-center results for W=4–6 have not been checked by an independent implementation.
