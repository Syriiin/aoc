# aoc

Advent of code 🎄

## One-line journal

### 2023

Let's try learning functional programming with Elixir.

#### Day 1

Pattern matching, recursion, pipes!

#### Day 2

Reduce is pretty useful.

#### Day 3

Time to use some more data structures.

#### Day 4

Can't decide if `&get_card_copy_count/1` is elegant or insane...

#### Day 5

Let's try using structs today and OH MY GOD PART 2 OUT OF NOWHERE!

#### Day 6

Oh no part 2 is going to make me do a binary search to find the upper and lowe-... oh nevermind that only took a couple seconds to bruteforce.

#### Day 7

In general I reckon there were more elegant ways to do this but it's alright I guess...

#### Day 8

Spent way too long trying to remember how to calculate LCM by hand before looking it up.

#### Day 9

That's it...?

#### Day 10

That was definitely the ugliest and least optimal code I've written so far... but atleast the output is pretty!

### 2024

Let's try learning vim motions.

#### Day 1

I need more than hjkl. I keep reverting to arrow keys in insert mode...

#### Day 2

I spent WAY too damn long trying to write a non-bruteforce solution.

#### Day 3

I need to learn to use visual mode and yank better. I keep trying to copy paste!

#### Day 4

Okay today was slightly better at avoiding arrow keys, and getting used to relative jumps. I've definitely forgotten most of the elixir knowledge I gained last year though.

#### Day 5

Oh man part 2 had me stumped for a while, and then all of a sudden the lightbulb moment hit. I'm pretty sure that's one of the cleanest part 2 solutions I've had so far. Oh and vim felt a little less frustrating today.

#### Day 6

That part 2 had me stuck for so long... the example just worked so easily, but not the real thing... I don't want to talk about it pacman, I don't want to talk about it...

### 2026

Too busy to try something new time year. But maybe we'll try zig for one or two.

#### Day 1

A nice easy intro for elixir, but the zig learning curve was steep, though in the end, it's pretty much the same LOC!

#### Day 2

I think recursion would have been more elegant, but this works.

#### Day 3

Definitely could be optimised, but an elegant solution in theory I reckon.

#### Day 4

I get the feeling part 2 was supposed to be a bruteforce breaker, but I'm not totally sure how...

### Day 5

I had a feeling my part 1 solution wasn't going to be suitable for part 2 and boy was I right... I wanted to build a tree or digraph for part 2, but couldn't figure out how to elegantly keep the full tree in scope of the function to easily search for duplicates. Searching only ancestors was far too slow with a tree going thousands deep.

### Day 6

That was a doosie. Conceptually and geometrically quite simple, but translating that to elixir was a journey. Did part 1 easily by just "peeling back the grid" without actually resolving it, but part 2 required actually assembling it.

### Day 7

I loved this puzzle, and then really didn't... Made it harder for myself than I needed to with my data structure choice and not wanting to refactor after committing. Seeing that people were using equation solvers to resolve the puzzle was disheartening too, even though there's reasonable algorithmic solutions for the given input, without implementing an equation solver like gauss jordan, there _aren't_ reasonable generic solutions (afaik), so you need to build the solution according to the specific puzzle input rather than the puzzle brief generically. There are infinite other arrangements of rules (most obviously a rigid triangle formed with 3 tri-symmetric between rules with known end points, which can be scaled up to a square, pentagon, etc...). Long one line, but oh well.
