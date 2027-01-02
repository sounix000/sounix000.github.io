# A necessary condition for Mersenne primes

Author: Souvik Sarkar  
Date: 2026-05-07  
Topic: Mathematics  
URL: https://cuimri.com/posts/mersenne-prime-sieve/

> A clean proof that composite exponents can never yield a Mersenne prime.

## What are Mersenne primes?

A Mersenne prime is a prime of the form $2^n - 1$. They are named after
Marin Mersenne (1588&#x2013;1648), a French friar who listed exponents $n$ for
which he believed $2^n - 1$ to be prime. They matter because of perfect
numbers: Euclid showed that if $2^p - 1$ is prime then $2^{p-1}(2^p - 1)$
is perfect, and Euler showed that every even perfect number has this form.

As of October 2024, $52$ Mersenne primes are known. The largest,

$$2^{136279841} - 1,$$

was found by the Great Internet Mersenne Prime Search (GIMPS).

Which $n$ make $2^n - 1$ prime? Nobody knows a full answer, or even
whether there are infinitely many such $n$. One condition is easy to
prove: $n$ itself must be prime.


## Theorem

**Theorem.** Let $n > 1$ be an integer. If $n$ is not prime,
then $2^n - 1$ is not prime.

Equivalently, if $2^n - 1$ is prime then $n$ is prime. The converse is
false: $11$ is prime, but $2^{11} - 1 = 2047 = 23 \cdot 89$.


## Proof

Assume $n$ is composite. Then there exist integers $a, b$ such that

$$n = ab, \qquad 1 < a < n, \qquad 1 < b < n.$$

We show $2^n - 1$ is composite by expressing it as a non-trivial product.


### Factorization identity

Since $n = ab$,

$$2^n - 1 = 2^{ab} - 1 = (2^b)^a - 1.$$

Using the standard
factorization $x^a - 1 = (x-1)(x^{a-1} + x^{a-2} + \cdots + x + 1)$
with $x = 2^b$:

$$2^n - 1 = (2^b - 1)\left(2^{b(a-1)} + 2^{b(a-2)} + \cdots + 2^b + 1\right).$$


### Defining the factors

Let

$$x = 2^b - 1, \qquad y = \sum_{k=0}^{a-1} 2^{bk} = 1 + 2^b + 2^{2b} + \cdots + 2^{b(a-1)},$$

so that $2^n - 1 = x \cdot y$.


### Non-triviality of the factors

Since $b \geq 2$, $x = 2^b - 1 \geq 3$.
Since $b < n$, $x = 2^b - 1 < 2^n - 1$. So

$$1 < x < 2^n - 1.$$

Because $x \cdot y = 2^n - 1$, the same bounds hold for $y$:
from $x < 2^n - 1$ we get $y > 1$, and from $x > 1$ we
get $y < 2^n - 1$. So $2^n - 1 = x \cdot y$ is a product of two integers
greater than $1$, and it is composite. $\blacksquare$

For example, $n = 6 = 3 \cdot 2$
gives $x = 2^2 - 1 = 3$, $y = 1 + 4 + 16 = 21$, and
indeed $2^6 - 1 = 63 = 3 \cdot 21$.


## Conclusion

**Corollary.** Every Mersenne prime is $2^p - 1$ for some prime $p$.

So a search for Mersenne primes only needs to test prime exponents. Among
those, which $p$ give a prime is still open.
