# An opinionated approach to software documentation

Author: Souvik Sarkar  
Date: 2023-02-10  
Topic: Documentation  
URL: https://cuimri.com/posts/fixing-software-documentation/

> Why documentation fails when stakeholders never align, and a framework to fix it.

## The problem

Product documentation is often written after development is complete, as a
chore. When it does not work for users, companies buy better tools and run
more surveys. In my experience the cause is usually elsewhere: the people who
build the product understand it differently, and the documentation inherits
the gaps between their understandings.


## Three groups, three mental models

Every software product involves three groups of stakeholders:

-   **Visionaries:** product managers, CTOs, marketers who see the big picture and
    market positioning
-   **Builders:** designers, software engineers, product architects who understand
    the technical implementation
-   **Users:** testers/QA, solution architects, support engineers, technical
    writers who experience the product from the end-user perspective

When these groups work in silos, each holds part of the picture, and the
documentation reflects only the part its writer could see.


## A systematic solution framework

For any feature that needs documentation, ask the product manager, an
engineer, a tester and the technical writer to answer the following questions
separately.


### Context + problem

-   What problem does this feature solve?
-   Why did this problem occur?
-   What happens if it remains unsolved?
-   What benefits emerge when it's solved?


### Solution + deployment

-   How do use cases differ across target personas?
-   How is the feature similar to or different from offerings by competitors?
-   What are the feature's use cases?
-   What workflows does the feature enable?
-   What outcomes should users expect?
-   What are the UI/UX implications?
-   What dependencies exist?
-   What are the performance and security implications?
-   How does it integrate with other features and industry-standard products?


### Pitfalls + troubleshooting

-   When should this feature NOT be used?
-   What happens with inappropriate usage?
-   What precautions are necessary?
-   How and when to disable/re-enable the feature?
-   What does this feature break? What breaks this feature?
-   What rollback options exist for production systems?


## What the answers show

The answers will disagree, and the disagreements are the point. The product
manager may stress a business outcome the engineer has not considered. The
tester may know edge cases the product manager did not expect. The writer may
see a gap in a workflow that nobody else has walked through.

Reconciling the answers gives the team one shared account of the feature. The
documentation is then written from that account, and it is easier to write
well because the writer is no longer guessing.


## Putting it into practice

Keep a file in each feature branch with these questions, answered by whoever
can answer them. At a sprint review, or when the team revisits the design, the
file gives a dated record of what the feature was meant to do and why, which
is easier to read than a commit history.

To try it, pick one feature in your next release and run the exercise on it.
