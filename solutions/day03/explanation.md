# Setup

1. Get number of rows and cols in the grid
2. Create a grid of booleans of this size. this is so that later, you can just check very easily whether a cell has a tree in it by doing `grid[y * cols + x]`.
3. Create an array of tuples, which is supposed to represent the positions of the trees, this is still required since I need to iterate through pairs of them later
4. Go through the entire grid, and for each '#', set it to true in the grid, and push its position to the trees array

For example:

```
#..
.#.
..#
```

would produce:

```rs
[solution.le:22:5] bool[] grid = &[
    true,
    false,
    false,
    false,
    true,
    false,
    false,
    false,
    true
]
[solution.le:22:5] (u64, u64)[] trees = &[(0, 0), (1, 1), (2, 2)]
```

5. Iterate over the trees in O(n^2). Now, you might be asking why `j := i + 1`? Well, because:

- You don't need to check any tree against itself
- You don't need to check the same pair of trees twice in reverse order

# Part 1

1. Now, for part 1, it is basically

```rs
if r2 > r1 && c2 > c1 {
    h, w := $(r2 - r1, c2 - c1);

    if h == w
        && has_tree(grid, cols, r1, c2)
        && has_tree(grid, cols, r2, c1)
    {
        total[0] += 1;
    }
}
```

Basically, assume you have 2 trees:

```rs
A . . .
. . . .
. . . .
. . . B
```

with their coordinates:

```rs
A = (r1, c1)
B = (r2, c2)
```

This `r2 > r1 && c2 > c1` condition basically says "the second tree must be below and to the right of the first tree", and then this lets you treat each tree as the opposite corners of a square

2. Check the horizontal and vertical distances between the trees. For a square, those should be equal.

3. Now, if they are equal, then you could potentially have a square here. You just have to check whether there exists a tree at the other 2 corners, i.e:

```rs
A . . H
. . . .
. . . .
H . . B
```

The H marks where you need to check. If yes, then you have a square! And you just count all of these to get your part 1 answer.

# Part 2

This one is a bit (a lot) more complicated. For part 2, i basically do:

```rs
dr, dc := $(r2 - r1, c2 - c1);

if (has_tree(grid, cols, r1 - dc, c1 + dr)
    && has_tree(grid, cols, r2 - dc, c2 + dr))
{
    total[1] += 1;
}

if has_tree(grid, cols, r1 + dc, c1 - dr)
    && has_tree(grid, cols, r2 + dc, c2 - dr)
{
    total[1] += 1;
}
```

1. This `dr, dc := $(r2 - r1, c2 - c1);` line does the same as what `h, w` did in part 1: it counts the horizontal and vertical displacement between the 2 trees.

2. For the rest of this to be understandable, you need to know how rotating a vector works. If you rotate a vector 90-degrees clockwise, `(dr, dc)` becomes `(-dc, dr)`. Rotating 90-degrees anti-clockwise gives you `(dc, -dr)`. Now, why does this matter for a problem about rotated squares? Well, because a 90-degree rotation preserves the length of the vector while making it perpendicular to the original.

3. For the first check:

```rs
if (has_tree(grid, cols, r1 - dc, c1 + dr)
    && has_tree(grid, cols, r2 - dc, c2 + dr))
{
    total[1] += 1;
}
```

You are basically doing:

```rs
A = (r1, c1)
B = (r2, c2)

New C = (r1 - dc, c1 + dr)
New D = (r2 - dc, c2 + dr)
```

This is a clockwise rotation. If a tree exists at new C and new D, then you've found a square!

4. For the second check:

```rs
if has_tree(grid, cols, r1 + dc, c1 - dr)
    && has_tree(grid, cols, r2 + dc, c2 - dr)
{
    total[1] += 1;
}
```

You are basically doing:

```rs
A = (r1, c1)
B = (r2, c2)

New C = (r1 + dc, c1 - dr)
New D = (r2 + dc, c2 - dr)
```

This is an anticlockwise rotation. Now, you may be wondering (or not idk) "why check both directions rosie?" and that is because the square could be on either side of the pair of trees.

Take this for example:

```rs
A . . .
. . . .
. . . B
```

A square could be above/right or below/left of the pair i.e:

```rs
. . . C . . . .
. . . . . . . .
A . . . . . D .
. . . . . . . .
. . . B . . . .
```

OR

```rs
. . . A . . . .
. . . . . . . .
C . . . . . B .
. . . . . . . .
. . . D . . . .
```

And this allows us to check either side for a square.

The reason why this works for _all_ angles the square could be, not just when its rotated 45 degrees, is because the _displacement_ is rotated.

Since no matter what angle the square is at, the internal angles in the square will still be 90 degrees, if i have a displacement between 2 trees:

```rs
. . . A * * * .
. . . . . . * .
C . . . . . B .
. . . . . . . .
. . . D . . . .
```

then rotating that _displacement_ by 90 degrees clockwise and anticlockwise gives me:

```rs
. . . A . . . .
. . . . . . . .
C . . . . . B .
. . . . . . * .
. . . D * * * .
```

and

```rs
* * * A . . . .
* . . . . . . .
C . . . . . B .
. . . . . . . .
. . . D . . . .
```

pointing me to the other trees in the square.

5.  Finally, divide the answer for part 2 by 4. Why divide by 4? Well!!! I'm glad you asked. This is because the same square can be discovered 4 different times by 4 different pairs of adjacent trees. This is because you could have:

- A and B (top side)
- B and C (right side)
- C and D (bottom side)
- A and C (left side)

Each pair of trees can generate the same tree using one of the 2 90-degree rotations, therefore the same square gets counted 4 times. As should be clear then, this "4" actually comes from the number of sides in the square. and there you are!

This runs in `O(n^2)` time and `O(r*c)` space, unrelated but I like to include that.
