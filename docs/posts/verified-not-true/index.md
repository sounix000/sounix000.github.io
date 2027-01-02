# Verified, not true

Author: Souvik Sarkar  
Date: 2026-07-17  
Topic: Software  
URL: https://cuimri.com/posts/verified-not-true/

> On the widening gap between a system that checks out and one that's actually right, now that proof itself is getting cheap.

A proof used to be expensive. You'd spend an afternoon, a week, sometimes a
career, and at the end you had a small number of sentences you could stand
behind completely. That scarcity carried information in itself: if someone had
bothered to prove something, it probably mattered enough to justify the cost.
Machines are removing that signal. A language model can now produce a working
implementation, a full test suite, and increasingly a machine-checked proof of
correctness, in roughly the time it takes to read this sentence. Proof is
becoming ambient, and ambient proof turns out to answer a narrower question
than most of us have been giving it credit for. If you've spent the last few
years telling yourself that judgment is the safe part of the job and the grunt
work is what's disappearing, ask how much of that comfort was ever earned.




## Two questions we used to answer with one word

Barry Boehm gave software engineering its cleanest vocabulary for this back in
1979, and it's aged better than almost anything else from that decade
[1]: **verification** asks *are we building the product right?*
**Validation** asks *are we building the right product?* For most of software's
history these lived in the same head. A programmer validated implicitly while
verifying, because both processes were slow enough that one person could hold
the whole loop, from spec to output, in mind at the same time. That's no
longer true. Verification is cheap and mechanical now and ships instantly.
Validation still needs a mind that can hold the artifact next to the world and
notice when the two have drifted apart. The argument of this piece:
verification is being automated faster than almost anything else in the
history of software, and validation isn't keeping pace, for reasons more
interesting than "not yet."




## Where the checking stops

Start with the obvious rebuttal: build a verifier for the verifiers. Prove the
spec satisfies a meta-spec, prove the meta-spec satisfies a meta-meta-spec,
and keep recursing until it's AI checking AI checking AI, no person needed
anywhere in the loop. This works about as well as writing an interpreter in
the language it interprets, which is an old and useful trick, but one that
always needs some host system underneath willing to just run without being
asked to justify itself. Push the recursion as far as you like; you still land
on something taken as given rather than derived. An axiom. A root spec. Some
foundational choice about what "correct" even means here that nobody inside
the system gets to question.

The limit is not only practical. It resembles something Gödel proved in 1931:
a sufficiently expressive formal system can't establish its own consistency
using only its own resources [2].[^1] I don't want to lean on
that analogy too hard. A spec isn't an axiomatic system, and "was this the
right thing to build" isn't the same question as "is this system consistent."
Even so, the shape carries over well enough to be worth noticing. Nothing
inside a verification stack, however many layers deep, can certify that its
own foundation was the right one to pick. Something outside the stack, a
person or otherwise, has to decide the axiom is good, and the only court that
ever actually rules on that is how the world responds afterward. That hasn't
happened yet. It can't be checked in advance, by anyone, human or machine.




## The uselessness that wasn't

In 1940, G. H. Hardy wrote an entire book in praise of mathematics that would
never be useful, and he named number theory, his own field, as the cleanest
case of it. His actual line: "No one has yet discovered any warlike purpose to
be served by the theory of numbers or relativity, and it seems very unlikely
that anyone will do so for many years" [3]. Thirty-eight years
later, RSA was built out of the very number theory he'd been pointing at,
modular exponentiation and the difficulty of factoring, resting on a pattern
Fermat noted in a 1640 letter and Euler generalized in 1763[^2]
[4]. It's still, in one form or another, why your browser trusts
your bank. Hardy wasn't wrong about war. He just hadn't thought of banking,
and the lag turned out to be longer than his own career. George Boole worked
out a two-valued algebra for logic in 1854 with no application in mind
whatsoever. It sat there until Claude Shannon's 1937 master's thesis showed it
could design a switching circuit, a thesis that's arguably the founding
document of every digital computer built since [5].
Non-Euclidean geometry spent the better part of a century as an elegant
curiosity before Einstein needed its machinery to write down general
relativity.

Abraham Flexner made the argument explicit in 1939: research aimed at
application is usually worse at producing application than research aimed at
nothing but the truth of the matter [6]. Utility isn't really
a target you can aim at directly. It behaves more like a shadow that some
structures cast later, unpredictably, and rarely onto the person who built
them. So confident claims that a given line of thought "will never matter" are
exactly the wrong kind of claim to be confident about. We can't know, and
betting heavily against such work has a bad track record.

![Insight and application, several centuries apart. Dates are approximate; the gaps are real.](https://cuimri.com/posts/verified-not-true/images/timeline.png)




## When the badge is cheap, faking the badge is cheaper

Cheap verification creates a second problem that has nothing to do with logic.
When a trust signal is expensive to produce, it's usually honest, because
faking it costs about as much as earning it. Once it becomes cheap, faking it
gets cheaper than earning it. George Akerlof gave this exact collapse a name
in 1970, "the market for lemons": once buyers can't tell a good product from a
bad one, and sellers know it, the market fills up with bad ones and the good
ones leave [7]. Mortgage-backed securities carried AAA ratings
right up until 2008, because the agencies rating them were paid by the people
issuing them, and somewhere along the way the rating had stopped tracking the
risk it claimed to measure.[^3]

"Formally verified" is well on its way to becoming that kind of badge, for
software, for AI-generated specs, eventually for hardware. A verification
chain is only as honest as every party who fed something into it. An actor
with an interest in a backdoor, or a vendor with an interest in shipping fast,
doesn't even need to break the proof. All they need is for the proof to be
checking the wrong artifact, with nobody's incentive lined up to notice. The
historical versions of this failure, ratings agencies, audited books that
weren't, safety certifications issued without the safety, tend to get fixed
the same way. More verification rarely does it. What actually fixes it is
someone whose job is to distrust the verification and go check by hand. That
job doesn't shrink as verification gets cheaper. If anything it gets scarcer
and more necessary, precisely because fewer people bother training for it once
the badge starts looking sufficient on its own.

![A verification chain is solid at every mechanical link. The weak link is the one nothing inside the chain can check.](https://cuimri.com/posts/verified-not-true/images/trust-chain.png)




## The mind that used to be safe

Distrusting the badge and checking by hand is itself a judgment call, which
raises the obvious next question. Is that kind of judgment actually safe from
all this, or just safe so far? For decades the safest job in an automating
economy was tacit judgment, precisely because it resisted being written down.
Michael Polanyi named this in 1966, "we can know more than we can tell," and
that fact protected an entire tier of skilled and professional work. If you
couldn't articulate the rule, a machine couldn't be handed the rule, so the
work stayed safe by default [8]. Hans Moravec noticed the
mirror-image fact from the robotics side. The reasoning that looks hard to us,
chess, arithmetic, formal proof, turns out to be cheap for a machine, while
the sensorimotor competence a toddler gets for free, grasping an odd-shaped
object, walking on gravel, is punishingly difficult to engineer
[9]. Between those two observations sat a comfortable
assumption: cognition-heavy judgment is safe because it's tacit, physical work
is safe because it's embodied, and machines would only ever eat the codified
middle.

Large language models are the technology that has disturbed that assumption
most, and most broadly, because they turn out to be unusually good at the
tacit, pattern-soaked reasoning Polanyi's paradox was supposed to protect. It
isn't even the first dent. Recognizing a face was Polanyi's own textbook
example of something we know without being able to say how, and convolutional
networks got good at that a full decade before anyone had heard of a
transformer. What's different now is the range: not one narrow perceptual
skill this time, but judgment itself, at the width of ordinary language.
Whether the same thing happens to Moravec's other flank, physical competence,
is a live and separate question. Serious people are betting the model side of
that gap closes soon; the recent push toward world models trained on video and
self-supervised prediction, the kind of program researchers like Yann LeCun
have argued is necessary beyond language alone, is aimed at exactly that. But
understanding physics inside a model and operating reliably in someone's
actual kitchen are different problems, and historically the distance between
them has been paid for in capital, certification, and years rather than
cleverness.[^4] A mind can get the physics right and still need a decade to
get the body cheap, certified, and trusted.




## Bifurcation, and its limits

The standard economic story about automation is bifurcation rather than
elimination. David Autor's account of labor-market polarization is the clean
version of it: automation hollows out routine work in the middle of the skill
distribution while increasing demand at both ends, low-skill work that resists
codification, and high-skill work built around exception-handling and
accountability [10, 11]. ATMs didn't remove
bank employees. They removed routine transactions and pushed the remaining
humans toward advisory work. Autopilot didn't remove pilots. It removed
routine flying and left them as the accountable party for the moments
autopilot can't parse. If that pattern holds here, the base layer of writing
and checking software commoditizes hard, and a smaller, better-paid tier
persists around *auditing the auditors* and holding liability when a
"verified" system fails anyway.

There's a companion mechanism that pushes the scarce tier's price up even as
its size shrinks: William Baumol's cost disease, first diagnosed in the
performing arts back in 1966 [12]. Sectors that resist
productivity gains get relatively more expensive over time. They do not
improve; everything around them gets cheaper. If judgment resists automation
while implementation gets nearly free, judgment's relative price should climb,
and a small number of people doing it very well could end up paid handsomely
for a service that took a village a generation ago.[^5]

But cost disease isn't a friendly force, and it runs the other way through the
very sectors a displaced worker actually needs. Housing is constrained by land
and zoning, not labor. Healthcare is constrained by licensing and physical
presence. Both resist the price collapse AI brings to everything automatable,
and Baumol's logic says they get relatively more expensive just as automatable
prices fall around them. The worse version of this forecast is nominal wages
falling across a wide swath of newly automatable work while rent, healthcare,
and food hold their price or climb higher still, and nothing in cost disease
makes those necessities affordable.

![Two stylized shapes, not measured data: task demand hollowing out the middle of the skill distribution, and the necessities that resist automation pulling away in price from everything that doesn't.](https://cuimri.com/posts/verified-not-true/images/polarization-baumol.png)




## The spiral, and whether it's inescapable

John Maynard Keynes coined "technological unemployment" in 1930 and called it
a temporary phase of maladjustment, workers displaced faster than new work
could be invented for them, but only for a while [13]. The
standard rebuttal to automation panic has leaned on that word, *temporary*,
ever since. Every past wave destroyed narrow, specific tasks and left people a
comparative advantage at whatever job hadn't been invented yet, because that
job still needed general human cognition a machine didn't have. Daniel
Susskind's case for why this time may not rhyme deserves to be taken seriously
rather than waved off as alarmism [14]. If the automation is
general rather than narrow, it can fill new job categories nearly as fast as
they're invented, which removes the very lag that made every prior transition
survivable. Agriculture to manufacturing to services each took the better part
of a century, long enough for a generation to retrain, relocate, and adjust
its expectations. Compress that into a handful of years and the mechanisms
that absorbed the shock before don't get the time they need to operate,
whether or not they'd eventually have worked in principle.[^6]

Mass displacement from cognitively automatable work pushing into physical
labor, bidding those wages down too, cutting purchasing power and therefore
demand: that's a coherent mechanism, not a fringe worry, and the Baumol point
above makes it sharper rather than softer, since the squeeze concentrates on
necessities instead of spreading evenly. What keeps it from being a certainty
is that it isn't purely a law of economics. It's contingent on two things
nobody can currently measure with any confidence. One is the actual speed at
which general capability closes the remaining gaps, cognitive and physical
both. The other is whether the institutional machinery built for exactly this
kind of shock, unemployment insurance, progressive taxation, the scale of
discretionary intervention used in 2008 and 2020, gets deployed fast and large
enough. That's a question about political will under polarization. The tools
already exist.

One narrower mechanism is more durable. Liability doesn't dissolve just
because verification got cheap. Someone still has to be the named, accountable
party when an AI-verified system fails in the world, a licensed engineer, a
signing officer, an insurer pricing the risk, and that role gets compensated
for bearing the accountability almost independent of how much of the
underlying thinking a machine actually did. It is a thinner floor than a
skilled profession used to stand on, but of everything in this piece it is the
part I would bet on holding.




## What's actually worth training

None of this resolves neatly into "learn to code" or "learn to verify,"
because both of those are the layer being eaten. What's left is narrower and
harder to market: the capacity to hold a formal artifact, a spec, a proof, a
model, a badge, next to the reality it claims to represent, and notice the
exact moment the two have come apart. This was never going to be rewarded
automatically the way a licensed profession was rewarded across the twentieth
century, whether or not you loved the work. It ran, always, on a small number
of people who would have trained themselves anyway, for the plain pleasure of
getting the model right, market or no market underneath them. That has not
changed. What has changed is how much depends on whether anyone still does it.




## References

[1] Barry W. Boehm. *Guidelines for Verifying and Validating Software Requirements and Design Specifications*. Proceedings of Euro IFIP 79, 711–719. North-Holland. 1979.

[2] Kurt Gödel. *Über formal unentscheidbare Sätze der Principia Mathematica und verwandter Systeme I*. Monatshefte für Mathematik und Physik 38, 173–198. 1931.

[3] G. H. Hardy. *A Mathematician's Apology*. Cambridge University Press. 1940.

[4] R. L. Rivest, A. Shamir, L. Adleman. *A Method for Obtaining Digital Signatures and Public-Key Cryptosystems*. Communications of the ACM 21(2), 120–126. 1978.

[5] Claude E. Shannon. *A Symbolic Analysis of Relay and Switching Circuits*. Transactions of the American Institute of Electrical Engineers 57(12), 713–723. 1938.

[6] Abraham Flexner. *The Usefulness of Useless Knowledge*. Harper's Magazine. 1939.

[7] George A. Akerlof. *The Market for "Lemons": Quality Uncertainty and the Market Mechanism*. Quarterly Journal of Economics 84(3), 488–500. 1970.

[8] Michael Polanyi. *The Tacit Dimension*. University of Chicago Press. 1966.

[9] Hans Moravec. *Mind Children: The Future of Robot and Human Intelligence*. Harvard University Press. 1988.

[10] David H. Autor. *Why Are There Still So Many Jobs? The History and Future of Workplace Automation*. Journal of Economic Perspectives 29(3), 3–30. 2015.

[11] David H. Autor, Frank Levy, Richard J. Murnane. *The Skill Content of Recent Technological Change: An Empirical Exploration*. Quarterly Journal of Economics 118(4), 1279–1333. 2003.

[12] William J. Baumol, William G. Bowen. *Performing Arts: The Economic Dilemma*. Twentieth Century Fund. 1966.

[13] John Maynard Keynes. *Economic Possibilities for our Grandchildren*. Essays in Persuasion. 1930.

[14] Daniel Susskind. *A World Without Work: Technology, Automation, and How We Should Respond*. Metropolitan Books. 2020.

[^1]: Strictly, this is Gödel's *second* incompleteness theorem; the first,
    related but distinct, establishes that any such system contains true
    statements it cannot prove.

[^2]: Fermat stated the underlying observation in a 1640 letter without a
    general proof; Euler supplied the generalization in 1763 that RSA's
    correctness argument actually leans on. The seed insight is still
    Fermat's.

[^3]: The investors who saw the 2008 collapse coming and profited from it,
    Michael Burry the best known among them, did so by not trusting the AAA
    badge and reading the underlying loan data themselves.

[^4]: Self-driving demonstrations go back to the 1980s, to Ernst Dickmanns's
    vans in Germany and Carnegie Mellon's Navlab; as of this writing,
    commercial robotaxi service is still geographically limited and closely
    regulated rather than available on ordinary roads everywhere. The lag
    has run through insurance law and long-tail edge cases, not through the
    driving-policy models.

[^5]: A string quartet takes the same number of musician-hours to perform
    today as it did in Mozart's time, while a recording of it costs almost
    nothing to copy. The quartet's relative cost rises only because the
    things around it get cheaper.

[^6]: The same essay predicted a 15-hour work week by about now, on the logic
    that productivity gains this large would be taken as leisure
    [13]. Productivity has grown about as he expected;
    working hours have not fallen anywhere near that far.
