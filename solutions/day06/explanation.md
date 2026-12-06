# Setup

- Today was hard. Let me try and explain my reasoning for why my solution works. The main idea here is mostly just smart BFS applications.

I represent the lighting system as an undirected graph, where:

- each light is a node
- each wire is an edge
- each node stores its neighbors

That's done like this:

```rs
graph := DefaultMap::new<u64>(fn: HashSet::new<u64>());

for node, neighbors in lines.map(fn: it.split("-")) {
    node := u64::parse(node);

    for neighbor in neighbors.split(",").iter().map(u64::parse) {
        graph[node].add(neighbor);
        graph[neighbor].add(node);
    }
}
```

I also then have a BFS function which is used throughout the code for both parts.

# Part 1

#### 1. Find the corners in the grid.

Every light in the grid has a certain number of neighbors depending on its placement within it.

- Corner: 2 neighbors
- Edge: 3 neighbors
- Interior: 4 neighbors

Therefore, a node with exactly 2 neighbors _must_ be a corner.

#### 2. After finding all of the corners in the grid, run BFS on each corner to get the array of distances. This is not necessarily the shortest path, but rather the shortest _paths_ to each other node.

This gives you _four distance arrays_, one for each corner. Something notable here is that the middle of a square grid is equidistant from all four corners.

That means that, for a grid such as this one with a side length `N`:

- The middle is at `(k, k)`
- Each corner is at a manhattan distance `2k` from the center
- Note: `k = (N - 1) / 2`

This means that you can find the middle without knowing the actual grid coords!

Now, for something relatively smart (I know):

Since the grid just so happens to be a square:

- `N = sqrt(number of lights)`
- The distance from any corner to the center is defined by `D = N - 1`

Then:

```rs
dists.iter().all_with(
    fn: it[x1.x] == x1.y,
    (start, D)
)
```

In other words: `forall c in corners, dist(c, start) = N - 1`, so if this is true, then you are at the center.

To summarize, at the center node, the manhattan distance (obtained via BFS) from the node to all corners is the same, where each corner is a node which has exactly 2 edges.

# Part 2

Alright, so this one actually just so happened to be correct for my input, and there is a mistake that I will address, but the bulk of my solution is still valid so I will explain it.

Basically, you are told the coordinates of 3 lights:

- `1` => `(47, 30)`
- `2` => `(29, 59)`
- `3` => `(56, 35)`

And are tasked to find out the coordinates of light 2026.

The most important thing to note, and the main thing used to solve the problem, is the fact that this is a grid where the BFS distance is the same as the Manhattan distance.

For two points: `d((x1, y1), (x2, y2)) = |x1 - x2| + |y1 - y2|`.

You can use this to work backwards and find the answer for the 2026th light.

The way I implemented this is as follows:

```rs
(p1, p2, p3) := ((47, 30), (29, 59), (56, 35));
(a, b, c) := (1..=3).map_with(fn: day06::bfs(x1, it)[2026], graph).collect();
```

Now, you know the distance from each light id `(1..=3)` to `2026`, but not the coordinates.

This gives you 3 equations to solve, with 2 unknowns, `x` and `y`:

- `|x - 47| + |y - 30| = a`
- `|x - 29| + |y - 59| = b`
- `|x - 56| + |y - 35| = c`

## Wrong solution

In theory, the problem space is so small here that you can brute force and this was my initial solution:

```rs
res := (0u64, 0u64);

for ((done, x) := (false, 0); !done && x < 60 ; x += 1) {
    for y := 0; y < 60; y += 1 {
        if [p1, p2, p3].iter().zip([a, b, c])
            .all_with(fn: x1.manhattan(it.x) == it.y, (x, y))
        {
            res = (x + 1, y + 1);
            done = true;
        }
    }
}
```

You can simply try every point within a `60x60` grid and check whether the manhattan distance is equal to the BFS distance for all 3 points/lights. If so, then you've found your coordinates. You're done!

## Correct solution

Carrying on from the wrong solution, you're not quite done. I originally got a wrong answer doing this, and assumed it could be an off-by-one error and so added `1` to both `x` and `y`, and this happened to work for my input, but does not work for any arbitrary input.

This is because, geometrically, the solution lies within `(29, 49)` and `(39, 59)`, all points which contain the same manhattan distance as the solution. This is because 3 manhattan distance points do not necessarily determine a point uniquely, but the grid is rigid, so the three points _do_ uniquely determine one exact transform.

So, therefore I do it this way instead:

#### 1. Let `n = sqrt(graph.size())`, since the lights form a large, square grid, and so if there are `N` lights in total, then the side length `n` is equal to `sqrt(N)`

- This is important because, in an `NxN` grid, the opposite corners are `2(n - 1)` apart, and two _adjacent_ corners are `n - 1` apart.

#### 2. Pick any corner `A`, then run BFS from it.

#### 3. Pick any corner `B` _adjacent_ to `A`, then run BFS on it. You can find it to be adjacent by checking whether the distance from `A` to it is equal to `n - 1`.

In my solution, steps 2 and 3 are done like:

```rs
corner_a := graph.keys()
    .find_with(fn: x1[it].size() == 2, graph)
    .map_with(fn: day06::bfs(x1, it), graph)!;

corner_b := graph.keys()
    .find_with(fn: x1.x[it].size() == 2 && x1.y[it] == x1.z - 1, (graph, corner_a, n))
    .map_with(fn: day06::bfs(x1, it), graph)!;
```

#### 4. Give every light local coordinates, where `A` is at `(0, 0)` and `B` is at `(n - 1, 0)`.

This is done by:

- For a light at `(x, y)`:
  - `dist_a = x + y`
  - `dist_b = ((n - 1) - x) + y`

Since the distance from `(0, 0)` to `a` is `x` columns across && `y` rows down, so the distance to a is `x + y`, and the same is true for `b`, which is at `((n - 1) - x) + y` instead.

Solve for `x` and `y`:

- `dist_a - dist_b = x - (n - 1 - x) = 2x - (n - 1)`
- => `dist_a - dist_b + (n - 1) = 2x`
- => `(dist_a - dist_b + n - 1) / 2 = x`

and then:

- `dist_a = x + y = (dist_a - dist_b + n - 1) / 2 + y`
- => `y = dist_a - x`

So:

- `x = (dist_a - dist_b + n - 1) / 2`
- `y = dist_a - x`

The `day06::local` function essentially retrieves the points in this way:

```rs
fn day06::local(u64 a, u64 b, u64 n) -> (u64, u64) {
    x := (a - b + n - 1) / 2;
    y := a - x;
    return (x, y);
}
```

This puts corner `A` at `(0, 0)` and `B` at `(n - 1, 0)`.

#### 5. Take the local coordinates of the lights 1, 2, and 3, and then take all 8 orientations.

- Each orientation is a variant of whether to swap (true, false), `+-x`, and `+-y`.

```rs
(local_a, local_b, local_c) := (1..=3)
    .map_with(fn: day06::local(x1.x[it], x1.y[it], x1.z), (corner_a, corner_b, n))
    .collect();
orient := fn(bool swap, (i32, i32) s, (u64, u64) p)
    (s.x * (swap ? p.x : p.y), s.y * (swap ? p.y : p.x));

for swap in (0..2).map(fn: #cast(bool, it)) {
    for sx := -1; sx <= 1; sx += 2 {
        for sy := -1; sy <= 1; sy += 2 {
            orient_a := orient(swap, (sx, sy), la);
            orient_b := orient(swap, (sx, sy), lb);
            orient_c := orient(swap, (sx, sy), lc);
            ...
        }
    }
}
```

#### 6. Then, for each orientation, set the translation to `target_a - orientation_a`

#### 7. If lights `b` and `c` also happen to land at the target coordinates, then this is the valid point.

In code:

```rs
(a, b, c) := ((47, 30), (29, 59), (56, 35));

for swap in (0..2).map(fn: #cast(bool, it)) {
    for sx := -1; sx <= 1; sx += 2 {
        for sy := -1; sy <= 1; sy += 2 {
            ...
            (tx, ty) := (a.x - orient_a.x, a.y - orient_a.y);

            if orient_b.x + tx == b.x && orient_b.y + ty == b.y
                && orient_c.x + tx == c.x && orient_c.y + ty == c.y
            {
                ... // This is the coordinate we're looking for!
            }
        }
    }
}
```

#### 8. For the valid coordinate, take the orientation, and translate by the known correct translation:

```rs
target := day06::local(corner_a[2026], corner_b[2026], n);
...
ot := orient(swap, (sx, sy), target);
return (part1, (ot.x + tx, ot.y + ty));
```

This is your correct answer!

# Runtime speed

On my machine, this solution runs in:

```sh
Day 6 ran in 6414.853305us (1000 attempts)
Day 6: Day::Hybrid((1555, (30, 50)))
```

for both parts.
