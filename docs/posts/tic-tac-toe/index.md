# How to not lose in tic-tac-toe

Author: Souvik Sarkar  
Date: 2020-11-16  
Topic: Mathematics  
URL: https://cuimri.com/posts/tic-tac-toe/

> Simple strategies to never lose a game of tic-tac-toe.

## Overview

Tic-tac-toe is a simple and fun game that you can play anywhere. To play, you
need a 3x3 grid and an opponent. You can also practice against yourself or a
computer and surprise your friends with your unbeatable skills.

![An empty grid](https://cuimri.com/posts/tic-tac-toe/images/tic1.png)


## Rules

The rules of the game are as follows:

-   You and your opponent choose either X or O as your symbol. If you choose O,
    your opponent will get X.

-   On your turn, place your symbol in any vacant cell in the 3x3 grid. The
    first player can place their symbol in any of the nine cells.
    
    ![X opens in the center, and O replies in a corner.](https://cuimri.com/posts/tic-tac-toe/images/tic2.png)

-   The goal is to mark three consecutive cells in a straight line. This can be
    horizontal, vertical, or diagonal. *The first player to mark three
    consecutive cells wins the game.*
    
    ![X wins on a diagonal.](https://cuimri.com/posts/tic-tac-toe/images/tic3.png)

-   *If neither player marks three consecutive cells before the grid is full,
    the game ends in a draw.*
    
    ![The grid is full and nobody has a line, so the game is a draw.](https://cuimri.com/posts/tic-tac-toe/images/tic4.png)


## How do you avoid losing?

Tic-tac-toe is a solved game: *if both players make the best possible moves,
the game always ends in a draw*. Computer opponents are usually programmed to
play perfectly, so playing against one is good practice for not losing.

The real fun is playing against human opponents because they are prone to
making mistakes. *You can win or force a draw if you follow these strategies*:

-   On your first move, always place your symbol in the center (the middlemost
    cell). This gives you the most opportunities to create a straight-line
    arrangement in all four directions (horizontal, vertical, and two
    diagonals).
    
    ![From the center, a line can run in four directions.](https://cuimri.com/posts/tic-tac-toe/images/tic5.png)

-   If your opponent starts by placing their symbol in the center, place your
    symbol in one of the four corners. This gives you the chance to extend your
    line in both horizontal and vertical directions.
    
    ![X holds the center, so O takes a corner.](https://cuimri.com/posts/tic-tac-toe/images/tic6.png)
    
    **Tip.** You can use this tactic at any move, provided your opponent is two or
    more steps away from winning.

-   If your opponent has already marked two consecutive cells, block the third
    cell in that line. Remember, once your opponent marks three consecutive
    cells, the game is over.
    
    ![O blocks the row that X was about to complete.](https://cuimri.com/posts/tic-tac-toe/images/tic7.png)

-   If your opponent has multiple ways to complete a line, blocking one path may
    not be enough. In this case, you will lose regardless of which path you
    block.
    
    ![X threatens the left column and the diagonal. O can block only one.](https://cuimri.com/posts/tic-tac-toe/images/tic8.png)

-   If you are blocked, explore other open directions to maximize your chances.
    It is also important to use the cells you have already marked strategically.
    
    ![The row is blocked, but X can still build lines through the corners.](https://cuimri.com/posts/tic-tac-toe/images/tic9.png)


## Example

The figure shows a sample game. Your opponent's $i$-th move is
marked $X_i$, and yours is marked $O_i$. The opponent opens in the
center, you answer in a corner, and after that you block each line as it
appears. The grid fills up with no line for either player, so the game is a
draw.

![A sample game that ends in a draw](https://cuimri.com/posts/tic-tac-toe/images/tic10.png)

If a 3x3 grid is too simple for you, try a 4x4 or 5x5 grid. But always stay
alert and *anticipate your opponent's next two moves*. Most importantly, have
fun playing tic-tac-toe!
