# First to call 50: winning strategy using backward induction

Author: Souvik Sarkar  
Date: 2026-04-13  
Topic: Mathematics  
URL: https://cuimri.com/posts/first-to-call-fifty/

> Solving a number-calling game with backward induction and modular arithmetic.

## Problem statement

Two players take turns calling out integers. The first person to call
out $50$ wins.

Rules:

-   The first player must call an integer between $1$ and $10$ (inclusive).
-   Each subsequent number must be strictly greater than the previous number by
    at least $1$ and at most $10$.
-   The player who first calls exactly $50$ wins immediately.

**Question:** should you go first, and what is the optimal strategy?


## Setting up

Let the calls be $C_1, C_2, \ldots, C_w$, where $C_1$ is the first call
and $C_w = 50$ is the winning call. The rules say

$$1 \leq C_1 \leq 10, \qquad 1 \leq C_i - C_{i-1} \leq 10 \text{ for } i \geq 2.$$

Call a number *safe* if the player who calls it can force a win, whatever the
opponent does afterwards. $50$ is safe: calling it ends the game. We find
the other safe numbers by working backward from $50$.


## Backward induction

You can call $50$ exactly when the opponent's last call lies
in $[40, 49]$. So you want to make the opponent call something in that
range.

If you call $39$, the opponent's only legal calls are $40$ to $49$, and
you answer with $50$. So $39$ is safe.

The same step repeats. Calling $28$ leaves the opponent a call
between $29$ and $38$, and from any of those you can reach $39$. In the
same way $17$ and $6$ are safe. The safe numbers are

$$6, 17, 28, 39, 50,$$

spaced $11$ apart: exactly the numbers in the range that are congruent
to $6 \pmod{11}$.


## Proof

**Claim.** A number $n \leq 50$ is safe if and only
if $n \equiv 6 \pmod{11}$.

**Proof.** Suppose you call $n \equiv 6 \pmod{11}$ with $n < 50$. The
opponent must answer with some $m$ in $[n+1, n+10]$. Then $m = n + r$
with $1 \leq r \leq 10$, so $m \not\equiv 6 \pmod{11}$: the opponent
cannot call a safe number, and in particular cannot call $50$. You answer
with $n + 11$, which is legal because

$$1 \leq (n + 11) - m = 11 - r \leq 10.$$

Now you have called the next number congruent to $6 \pmod{11}$. Repeating
this, after at most four rounds you call $50$.

Conversely, suppose you call $n \not\equiv 6 \pmod{11}$, $n < 50$. The
next number above $n$ that is congruent to $6 \pmod{11}$ lies
in $[n+1, n+10]$, so the opponent can call it, and from then on the opponent
plays the strategy above. So $n$ is not safe.


## Strategy

Go first and call $6$. After each call $m$ by your opponent, call the
smallest number congruent to $6 \pmod{11}$ that is greater
than $m$: $17$, then $28$, then $39$, then $50$.

Going first matters: by the claim, any first call other than $6$ lets the
opponent take over the sequence.

| Turn | Player | My call | Opponent's possible responses | Notes |
|---|---|---|---|---|
| $1$ | Me | $6$ | — | start at a $6 \pmod{11}$ position |
| $2$ | Opponent | — | $[7, 16]$ | any call in this interval |
| $3$ | Me | $17$ | — | move to next $6 \pmod{11}$ number |
| $4$ | Opponent | — | $[18, 27]$ |  |
| $5$ | Me | $28$ | — |  |
| $6$ | Opponent | — | $[29, 38]$ |  |
| $7$ | Me | $39$ | — |  |
| $8$ | Opponent | — | $[40, 49]$ |  |
| $9$ | Me | $50$ | — | win |


## Other targets and steps

The same argument works for any target $T$ when each call may exceed the
previous one by $1$ to $M$, and the first call is between $1$ and $M$.
The safe numbers are those congruent to $T \pmod{M+1}$. Let $r$ be the
remainder of $T$ on division by $M+1$, so $0 \leq r \leq M$.

-   If $r \geq 1$, the first player wins by calling $r$ and then always
    moving to the next number congruent to $r \pmod{M+1}$.
-   If $r = 0$, the safe numbers are the multiples of $M+1$. The first
    player cannot call one, since the first call is at most $M$, so the second
    player wins: whatever the first call $c$, answer with $M+1$.

For $T = 50$ and $M = 10$, $r = 6$, which gives the strategy above.
For $T = 55$ and $M = 10$, $r = 0$, and you should let the other player
go first.
