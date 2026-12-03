# Setup

1. get number of rows and cols in the grid
2. create a grid of booleans of this size. this is so that later, you can just check very easily whether a cell has a tree in it by doing `grid[y * cols + x]`, having a 1d grid like this for a 2d grid problem is very common
3. create an array of tuples, which is supposed to represent the positions of the trees, this is still required since i need to iterate through pairs of them later
4. go through the entire grid, and for each '#', set it to true in the grid, and push its position to the trees array

for example:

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

5. iterate over the trees in O(n^2). now, you might be asking why `j := i + 1`? well becauase

- you dont need to check any tree against itself
- you dont need to check the same pair of trees twice in reverse order

# Part 1

1. now, for p1, it is basically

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

basically, assume you have 2 trees:

```rs
A . . .
. . . .
. . . .
. . . B
```

with their coords:

```rs
A = (r1, c1)
B = (r2, c2)
```

this `r2 > r1 && c2 > c1` condition basically says "the second tree must be below and to the right of the first tree", and then this lets you treat each tree as the opposite corners of a square 2. check the horizontal and vertical distances between the trees. for a square, those should be equal, since:

```rs
A . . .
| . . .
| . . .
| - - B
```

ok its hard to see in the diagram but i hope this makes sense 3. now, if they are equal, then you could potentially have a square here. you just have to check, whether there exists a tree at the other 2 corners, i.e

```rs
A . . H
. . . .
. . . .
H . . B
```

the H marks where you need to check. if yes, then you have a square! and you just count all of these to get your p1 answer

# Part 2

this one is a bit (a lot) more complicated.
for p2, i basically do:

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

1. this `dr, dc := $(r2 - r1, c2 - c1);` line does the same as what `h, w` did in p1, it counts the horizontal and vertical displacement between the 2 trees.

2. for the rest of this to be understandable, you need to know how rotating a vector works. if you rotate a vector 90 degrees clockwise, (dr, dc) becomes (-dc, dr). rotating 90 degrees anticlockwise gives you (dc, -dr). now, why does this matter for a problem about rotated squares? well because a 90 degree rotation preserves the length of the vector while making it perpendicular to the original

3. for the first check:

```rs
if (has_tree(grid, cols, r1 - dc, c1 + dr)
    && has_tree(grid, cols, r2 - dc, c2 + dr))
{
    total[1] += 1;
}
```

you are basically doing:

```rs
A = (r1, c1)
B = (r2, c2)

New C = (r1 - dc, c1 + dr)
New D = (r2 - dc, c2 + dr)
```

this is a clockwise rotation. if a tree exists at new C and new D, then youve found a square!

4. for the second check:

```rs
if has_tree(grid, cols, r1 + dc, c1 - dr)
    && has_tree(grid, cols, r2 + dc, c2 - dr)
{
    total[1] += 1;
}
```

you are basically doing:

```rs
A = (r1, c1)
B = (r2, c2)

New C = (r1 + dc, c1 - dr)
New D = (r2 + dc, c2 - dr)
```

this is an anticlockwise rotation. now, you may be wondering (or not idk) "why check both directions rosie?" and that is because the square could be on either side of the pair of trees.

take this for example:

```rs
A . . .
. . . .
. . . B
```

a square could be above/right or below/left of the pair i.e:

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

5. finally, divide the answer for p2 by 4. why divide by 4? well!!! im glad you asked. this is because, the same square can be discovered 4 different times by 4 different pairs of adjacent trees. this is because you could have:
   • A and B (top side)
   • B and C (right side)
   • C and D (bottom side)
   • A and C (left side)
   each pair of trees can generate the same tree using one of the 2 90-degree rotations, therefore the same square gets counted 4 times. as should be clear then, this 4 actually comes from the number of sides in the square. and there you are!

this runs in `O(n^2)` time and `O(r*c)` space, unrelated but i like to include that.
