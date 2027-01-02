# Counting unordered pairs: three perspectives on C(n,2)

Author: Souvik Sarkar  
Date: 2026-03-18  
Topic: Mathematics  
URL: https://cuimri.com/posts/counting-unordered-pairs/

> Three different proofs of C(n,2), from a checkerboard table to overcounting and dividing.

## Problem statement

**Motivating problem.** Five schools are sending their baseball teams to a
tournament. Each team must play every other team exactly once. How many games
are required in total?

**General form.** Given a set $S = \{s_1, s_2, \ldots, s_n\}$ of $n$
distinct elements, how many unordered pairs $\{s_i, s_j\}$
with $s_i \neq s_j$ can be formed?

Below are three ways to count them. Each gives

$$\frac{n(n-1)}{2} = \binom{n}{2}.$$


## Approach 1: the concrete case $n = 5$

Lay out a $5 \times 5$ table whose rows and columns are indexed by the
teams $T_1, \ldots, T_5$. A check mark in row $T_i$, column $T_j$
records the game between team $i$ and team $j$.

![](https://cuimri.com/posts/counting-unordered-pairs/images/figure-1.svg)

**Reading the table.**

-   Diagonal (red, ✗): a team cannot play itself.
-   Lower triangle (gray, ✗): the pair $(T_i, T_j)$ with $i > j$ records the
    *same* game as $(T_j, T_i)$, so we strike it out to avoid double-counting.
-   Upper triangle (green, ✓): exactly one entry per distinct unordered pair.

Counting the checks row by row gives $4 + 3 + 2 + 1 + 0 = 10$ games.


## Approach 2: row-by-row generalization

The same table works for any $n$. In row $T_k$, the cell in column $T_j$
is a check exactly when $j > k$: the diagonal cell is excluded, and the
cells with $j < k$ were already counted in earlier rows. So row $T_k$
contributes $n - k$ pairs. Summing over all rows:

\begin{align*}
\text{Total} &= \sum_{k=1}^{n} (n - k) = (n-1) + (n-2) + \cdots + 1 + 0 \\
  &= \sum_{k=1}^{n} n - \sum_{k=1}^{n} k = n \cdot n - \frac{n(n+1)}{2} \\
  &= \frac{2n^2 - n(n+1)}{2} = \frac{n(n-1)}{2}.
\end{align*}

For $n = 5$ this gives $\dfrac{5 \cdot 4}{2} = 10$, as in the table.


## Approach 3: count ordered pairs, then divide

Forget the table. Think of building a pair by filling two labeled slots in
sequence.

-   The first slot can be filled in $n$ ways (any element of $S$).
-   Once the first slot is fixed, the second slot can be filled in $n - 1$
    ways: any element except the one already chosen (since the pair must contain
    two different elements).

Therefore the number of ordered pairs of distinct elements is $n(n-1)$.

Each unordered pair $\{s_i, s_j\}$ corresponds to exactly two ordered
pairs, $(s_i, s_j)$ and $(s_j, s_i)$. So $n(n-1)$ counts every unordered
pair twice, and

$$\text{unordered pairs} = \frac{n(n-1)}{2}.$$

This is a special case of a general rule: *when every object is counted the
same number of times $m$, divide by $m$.*

For the baseball tournament, $\dbinom{5}{2} = \dfrac{5 \cdot 4}{2} = 10$
games.


## Related counts

The same number $\binom{n}{2}$ counts the edges of the complete
graph $K_n$, the handshakes when $n$ people each shake hands with everyone
else once, and the sum $1 + 2 + \cdots + (n-1)$, the $(n-1)$-th triangular
number.

The third approach extends to subsets of any size. The number of $r$-element
subsets of an $n$-set is

$$\binom{n}{r} = \frac{n(n-1)(n-2)\cdots(n-r+1)}{r!},$$

obtained by counting ordered $r$-tuples of distinct elements
($n(n-1)\cdots(n-r+1)$ of them) and dividing by the number of orderings of
each $r$-subset ($r!$). For $r = 2$ this recovers $\frac{n(n-1)}{2}$.
