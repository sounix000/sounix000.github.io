# Count the triangles in a five-sided star

Author: Souvik Sarkar  
Date: 2026-02-09  
Topic: Mathematics  
URL: https://cuimri.com/posts/count-triangles-pentagon-star/

> Counting all 35 triangles hidden inside a pentagon and its inscribed pentagram.

## Problem

Draw a regular pentagon and all five of its diagonals. The diagonals form a
five-pointed star. How many triangles does the figure contain?

![](https://cuimri.com/posts/count-triangles-pentagon-star/images/figure-1.svg)


## Setup

The figure has ten points where lines meet:

-   the five *outer vertices* of the pentagon;
-   the five *inner points* where the diagonals cross, which form a smaller
    pentagon in the middle.

It has ten lines: five sides and five diagonals. Each side contains two outer
vertices. Each diagonal contains four points: two outer vertices at its ends
and two inner points between them. Each inner point lies on exactly two
diagonals.

Call two points *joined* if some line of the figure contains both. A triangle
in the figure is then a set of three points that are pairwise joined and not
all on one line. Sort the triangles by how many of their corners are outer
vertices.


## Counting

**Three outer vertices.** Any two outer vertices are joined, by a side or a
diagonal, and no three lie on one line. Every choice of three works:

$$\binom{5}{3} = 10.$$

**Two outer vertices, one inner point.** Fix an inner point $P$. It lies on
two diagonals, whose four ends are distinct, so $P$ is joined to exactly
four outer vertices. Any two of these four are joined to each other,
giving $\binom{4}{2} = 6$ pairs. Two of the pairs are the ends of a diagonal
through $P$, and those three points lie on one line. That
leaves $6 - 2 = 4$ triangles for each inner point:

$$5 \times 4 = 20.$$

**One outer vertex, two inner points.** Two inner points are joined only if they
lie on the same diagonal, and each diagonal holds exactly two inner points, so
there are five joined pairs: the sides of the small pentagon. Take one such
pair, on diagonal $d$. The ends of $d$ are joined to both points but lie
on $d$ with them. The only other outer vertex joined to both is the tip of
the star point standing on that side of the small pentagon. One triangle per
pair:

$$5 \times 1 = 5.$$

**Three inner points.** Three inner points would have to be pairwise joined,
that is, pairwise adjacent on the small pentagon. No three vertices of a
pentagon are pairwise adjacent, so there are none.


## Answer

$$10 + 20 + 5 + 0 = 35.$$

The figure contains 35 triangles. A brute-force check by computer, over
all $\binom{10}{3} = 120$ triples of points, gives the same counts in each
class.
